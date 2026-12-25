import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show PurchaseStateWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account.dart';
import '../core/prefs.dart';

/// 판매 상품 하나(가격은 스토어가 정한다 — [krw] 는 스토어 가격을 못 받았을 때의 참고가).
/// 가격·상품 ID 규칙 = Talkverse 공통(2026-11-09 사용자 최종 확정, ~/talkverse/PRICING.md 앱 정가/할인가): 언어 1개 `lang_<코드>_1m`·`_3m`·`_1y`(자동 갱신 구독)·`_life`(비소모성),
/// 종합 패키지(모든 언어) `all_1y`·`all_life`. 앱 안에서는 사이트 가격을 안내·유도하지 않는다(스토어 규정).
class Plan {
  final String id;
  final int months; // 0 = 평생
  final bool bundle;
  final int krw; // 앱 할인가(스토어 판매가) — 스토어 가격을 못 받았을 때 표시
  final int listKrw; // 앱 정가(취소선 표기용, ~/talkverse/PRICING.md)
  final bool exam; // 프로+OPI(말하기 시험 메뉴 포함) 구독 — 언어 평생·종합도 시험 메뉴를 연다(~/talkverse/NOTICES.md 12-03)
  const Plan(this.id, this.months, this.krw, {this.listKrw = 0, this.bundle = false, this.exam = false});
  bool get lifetime => months == 0;
  bool get discounted => listKrw > krw;
  int get discountPct => discounted ? ((1 - krw / listKrw) * 100).round() : 0;
}

/// 앱 안 결제 — Talkverse 공용 클라이언트(한자앱 방식). 결제는 스토어(iOS StoreKit 2 · Android Play Billing),
/// 이용권 기록은 Talkverse ID(auth.talkverse.uk POST /me/purchases).
/// - 로그인 없이도 사고 복원할 수 있다(스토어가 기억 → 이 기기에 저장).
/// - 로그인돼 있으면 서버가 스토어에 확인해 계정 이용권으로 기록 → 다른 기기·다른 플랫폼에서도 열림. 로그인 전에 산 것은 로그인할 때 서버로 보낸다.
/// - 구독은 기기에 「구매 시각 + 기간 + 3일」까지만 열어 둔다(안드로이드는 스토어가 돌려줄 때마다 그때부터 적어도 3일). 자동 갱신되면 스토어가 새 거래를 보내 기한이 늘어난다(해지하면 그 기한에 닫힘).
///   기간의 최종 판단은 서버(계정 이용권)가 한다.
class Purchase {
  Purchase._();

  static String lang = 'th';
  static List<Plan> plans = const [];
  /// 상품 ID → 만료 시각(ms, 평생이면 0)
  static final owned = ValueNotifier<Map<String, int>>(const {});
  static final products = ValueNotifier<Map<String, ProductDetails>>(const {});
  /// 구매 진행 상태 알림(화면이 듣고 안내): null = 없음, 'pending' · 'error' · 'done' · 'restored' · 'nothing'
  static final status = ValueNotifier<String?>(null);
  static StreamSubscription<List<PurchaseDetails>>? _sub;
  static bool _restoring = false, _restoredAny = false;

  /// 통합 앱 연결(2026-11-09): false 면 이 패키지가 스토어 구매 스트림을 직접 듣지 않는다 —
  /// 통합 앱의 공용 결제가 스트림 하나를 듣고 [onPurchaseUpdates] 로 넘기며, completePurchase 도 통합 앱이 한다. 단독 앱은 true.
  static bool ownStream = true;
  /// 옛 평생 상품 ID(2026-11-02 첫 판) — 복원·영수증에 오면 `lang_<코드>_life` 로 친다.
  static const _legacy = {'com.talkverse.thaiUniverse.lifetime': 'lang_th_life', 'lang_th': 'lang_th_life'};

  static Plan? plan(String id) => plans.where((p) => p.id == id).firstOrNull;

  /// 이 언어를 열 수 있는가 — 언어 상품(lang_<코드>_*) 또는 종합(all_*) 중 기한이 남은 것이 있으면.
  static bool owns(String code) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return owned.value.entries.any((e) => (e.key.startsWith('lang_${code}_') || e.key.startsWith('all_')) && (e.value == 0 || e.value > now));
  }

  /// 말하기 시험(OPI·OPIc) 메뉴를 여는 상품이 있는가 — 프로+OPI(lang_<코드>_exam_*)·언어 평생·종합 중 기한이 남은 것. 프로만으로는 안 열린다.
  static bool ownsExam(String code) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return owned.value.entries.any((e) => (e.key.startsWith('lang_${code}_exam_') || e.key == 'lang_${code}_life' || e.key.startsWith('all_')) && (e.value == 0 || e.value > now));
  }

  static const entKey = 'entitlement_v1';
  static const allKey = 'all_entitlement_v1';

  static Future<void> configure(String code, List<Plan> list) async {
    lang = code;
    plans = list;
    final p = await Prefs.getInstance();
    final raw = p.getString('iap_owned2');
    final m = <String, int>{if (raw != null) ...(jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', (v as num).toInt()))};
    // PAYWALL_SPEC §4: 언어 이용권 <언어>_entitlement_v1(Prefs 가 th_ 를 붙임), 종합은 22개 언어 공통 all_entitlement_v1(접두 없음)
    for (final r in [p.getString(entKey), (await SharedPreferences.getInstance()).getString(allKey)]) {
      if (r == null) continue;
      try {
        (jsonDecode(r) as Map).forEach((k, v) => m['$k'] = (m['$k'] == 0 || v == 0) ? 0 : max(m['$k'] ?? 0, (v as num).toInt()));
      } catch (_) {}
    }
    if ((p.getStringList('iap_owned') ?? const []).contains(code)) m['lang_${code}_life'] = 0; // 옛 저장 방식(평생 하나)
    owned.value = m;
    Account.user.addListener(_onAccount);
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return;
    if (ownStream) _sub ??= InAppPurchase.instance.purchaseStream.listen(onPurchaseUpdates, onError: (_) => status.value = 'error');
    await reloadProducts();
    // 시작 때 조용히 복원 조회(PAYWALL_SPEC §4) — 안드로이드만. iOS 는 암호 창이 뜰 수 있어 미완료 거래 자동 수신 + 「구매 복원」 단추만(uk 11-23)
    if (ownStream && Platform.isAndroid) {
      try {
        if (await InAppPurchase.instance.isAvailable()) await InAppPurchase.instance.restorePurchases();
      } catch (_) {}
    }
  }

  /// 상품(가격) 다시 받기 — 결제 화면의 「다시 시도」. 받았으면 true.
  static Future<bool> reloadProducts() async {
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return false;
    try {
      if (!await InAppPurchase.instance.isAvailable()) return false;
      final r = await InAppPurchase.instance.queryProductDetails({for (final x in plans) x.id}).timeout(const Duration(seconds: 15));
      products.value = {for (final d in r.productDetails) d.id: d};
      return products.value.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// 스토어 표시 가격(예 ₩3,900). 상품을 못 받았으면 null.
  static String? price(String id) => products.value[id]?.price;

  /// 이 언어의 자동 갱신 구독인가(프로·프로+OPI 의 1m·3m·1y). 평생·종합·다른 언어는 아니다.
  static bool isLangSub(String id) => id.startsWith('lang_${lang}_') && !id.endsWith('_life');

  /// 안드로이드: [id] 를 살 때 Play 에 「이 구독을 바꾸는 것」이라고 넘길 지금 구독. 없으면 null(새로 사기).
  /// [active] = Play 가 지금 살아 있다고 알려 준 구매 — 구매 시각은 갱신돼도 처음 산 때 그대로라 기한을 셈하지 않는다.
  @visibleForTesting
  static GooglePlayPurchaseDetails? subToReplace(String id, List<GooglePlayPurchaseDetails> active) {
    if (!isLangSub(id)) return null;
    final subs = [
      for (final p in active)
        if (isLangSub(_legacy[p.productID] ?? p.productID) && p.productID != id && p.billingClientPurchase.purchaseState == PurchaseStateWrapper.purchased) p,
    ]..sort((a, b) => b.billingClientPurchase.purchaseTime.compareTo(a.billingClientPurchase.purchaseTime));
    return subs.firstOrNull;
  }

  /// 살 때 넘길 값. 안드로이드에서 이 언어의 다른 구독을 쓰는 중이면 그 구독을 바꾸는 것으로 산다 — 두 구독이 겹쳐 결제되지 않게.
  /// 지금 구독을 확인하지 못하면 예외를 던진다(모른 채 사면 겹칠 수 있으므로 사지 않고 'error').
  static Future<PurchaseParam> _param(String id, ProductDetails d) async {
    if (!Platform.isAndroid || !isLangSub(id)) return PurchaseParam(productDetails: d);
    final r = await InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases().timeout(const Duration(seconds: 10));
    if (r.error != null) throw r.error!;
    final old = subToReplace(id, r.pastPurchases);
    if (old == null) return PurchaseParam(productDetails: d);
    return GooglePlayPurchaseParam(productDetails: d, changeSubscriptionParam: ChangeSubscriptionParam(oldPurchaseDetails: old));
  }

  /// 새 구독 [id] 를 산 뒤 기기에 기억할 것 — 이 언어의 다른 구독은 바뀌어 끝났으므로 뺀다(남겨 두면 프로+OPI → 프로 뒤에도 시험이 열려 있다).
  @visibleForTesting
  static Map<String, int> afterBuy(String id, Map<String, int> have) =>
      isLangSub(id) ? {for (final e in have.entries) if (e.key == id || !isLangSub(e.key)) e.key: e.value} : have;

  static Future<bool> buy(String id) async {
    final d = products.value[id];
    if (d == null) {
      status.value = 'error';
      return false;
    }
    status.value = 'pending';
    // 자동 갱신 구독도 이 호출로 산다(in_app_purchase 는 구독·비소모성을 같은 경로로 처리).
    try {
      final ok = await InAppPurchase.instance.buyNonConsumable(purchaseParam: await _param(id, d));
      if (!ok) status.value = 'error';
      return ok;
    } catch (_) {
      status.value = 'error'; // 스토어 호출 예외 — 'pending' 에 멈추지 않게(외부 리뷰 12-13)
      return false;
    }
  }

  /// 구매 복원(스토어 심사 요구). 결과는 [status] 로: 'restored' 또는 'nothing'.
  static Future<void> restore() async {
    _restoring = true;
    _restoredAny = false;
    status.value = 'pending';
    try {
      await InAppPurchase.instance.restorePurchases().timeout(const Duration(seconds: 20));
    } catch (_) {
      _restoring = false;
      status.value = _restoredAny ? 'restored' : 'error'; // 예외·시간 초과 — 'pending' 에 멈추지 않게
      return;
    }
    // 복원할 것이 없으면 스트림에 아무것도 안 오는 플랫폼이 있다 — 잠시 뒤 결과를 정한다
    Future.delayed(const Duration(seconds: 4), () {
      if (_restoring) {
        _restoring = false;
        status.value = _restoredAny ? 'restored' : 'nothing';
      }
    });
  }

  static String? _known(String productId) {
    final id = _legacy[productId] ?? productId;
    return plan(id) != null || id.startsWith('lang_') || id.startsWith('all_') ? id : null;
  }

  /// 구매 갱신 처리. 단독 앱은 스토어 스트림이 직접 부르고, 통합 앱은 공용 결제가 이 언어 상품(lang_th_*·all_*)만 골라 부른다.
  static Future<void> onPurchaseUpdates(List<PurchaseDetails> list) async {
    for (final pd in list) {
      final id = _known(pd.productID);
      switch (pd.status) {
        case PurchaseStatus.pending:
          status.value = 'pending';
        case PurchaseStatus.error:
          status.value = 'error';
        case PurchaseStatus.canceled:
          status.value = null;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (id != null) {
            if (pd.status == PurchaseStatus.purchased && pd is GooglePlayPurchaseDetails) owned.value = afterBuy(id, owned.value);
            await _grant(id, pd);
            final exp = owned.value[id] ?? 0;
            if (pd.status == PurchaseStatus.restored && exp != 0 && exp <= DateTime.now().millisecondsSinceEpoch) {
              // 기한 지난 구독은 「복원됨」으로 세지 않는다
              if (ownStream && pd.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(pd);
              continue;
            }
            _restoredAny = true;
            status.value = pd.status == PurchaseStatus.restored ? 'restored' : 'done';
            if (_restoring) _restoring = false;
          }
      }
      if (ownStream && pd.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(pd);
    }
  }

  @visibleForTesting
  static int expiry(String id, PurchaseDetails pd, {DateTime? now}) {
    final months = plan(id)?.months ?? (id.endsWith('_1m') ? 1 : id.endsWith('_3m') ? 3 : id.endsWith('_1y') ? 12 : 0);
    if (months == 0) return 0;
    final t = DateTime.fromMillisecondsSinceEpoch(int.tryParse(pd.transactionDate ?? '') ?? DateTime.now().millisecondsSinceEpoch);
    final byTxn = DateTime(t.year, t.month + months, t.day + 3, t.hour, t.minute).millisecondsSinceEpoch;
    // 안드로이드: Play 는 살아 있는 구독만 돌려주고 구매 시각은 갱신돼도 처음 산 때 그대로다 → 돌려준 구독은 지금부터 적어도 3일은 연다
    if (pd is GooglePlayPurchaseDetails) return max(byTxn, (now ?? DateTime.now()).add(const Duration(days: 3)).millisecondsSinceEpoch);
    return byTxn;
  }

  static Future<void> _grant(String id, PurchaseDetails pd) async {
    final exp = expiry(id, pd);
    final cur = owned.value[id];
    final keep = cur != null && (cur == 0 || (exp != 0 && cur > exp)); // 더 긴 기한이 있으면 유지
    if (!keep) owned.value = {...owned.value, id: exp};
    final p = await Prefs.getInstance();
    await p.setString('iap_owned2', jsonEncode(owned.value));
    await p.setString(entKey, jsonEncode({for (final e in owned.value.entries) if (e.key.startsWith('lang_')) e.key: e.value}));
    final all = {for (final e in owned.value.entries) if (e.key.startsWith('all_')) e.key: e.value};
    if (all.isNotEmpty) {
      // 종합 이용권 칸은 모든 언어가 같이 쓴다 — 덮어쓰지 않고 합치며, 더 긴 기한을 남긴다(외부 리뷰 12-13)
      final sp = await SharedPreferences.getInstance();
      final merged = <String, dynamic>{};
      try {
        merged.addAll(jsonDecode(sp.getString(allKey) ?? '{}') as Map<String, dynamic>);
      } catch (_) {}
      for (final e in all.entries) {
        final old = merged[e.key];
        final keepOld = old is int && (old == 0 || (e.value != 0 && old > e.value));
        if (!keepOld) merged[e.key] = e.value;
      }
      await sp.setString(allKey, jsonEncode(merged));
    }
    // 서버로 보낼 영수증 — 로그인 전이면 쌓아 두었다가 로그인 때 보낸다
    final rec = {
      'platform': Platform.isIOS ? 'ios' : 'android',
      'product_id': pd.productID,
      if (Platform.isIOS) 'transaction_id': pd.purchaseID,
      if (Platform.isAndroid) 'purchase_token': pd.verificationData.serverVerificationData,
    };
    await p.setStringList('iap_pending', {...?p.getStringList('iap_pending'), jsonEncode(rec)}.toList());
    await _flush();
  }

  static void _onAccount() {
    if (Account.signedIn) _flush();
  }

  /// 쌓인 영수증을 계정에 붙인다. 실패한 것은 남겨 두고 다음에 다시.
  static Future<void> _flush() async {
    final at = Account.signedIn ? await Account.accessToken() : null;
    if (at == null) return;
    final p = await Prefs.getInstance();
    final left = <String>[];
    var sent = false;
    for (final s in [...?p.getStringList('iap_pending')]) {
      try {
        final r = await http.post(Uri.parse('${Account.base}/me/purchases'),
            headers: {'Authorization': 'Bearer $at', 'Content-Type': 'application/json'},
            body: jsonEncode({...jsonDecode(s) as Map<String, dynamic>, 'client_id': Account.clientId})).timeout(const Duration(seconds: 15));
        if (r.statusCode == 200) {
          sent = true;
        } else if (r.statusCode != 400) {
          left.add(s); // 401·403·404·409·429·5xx 등 → 남겨 두고 다시
        } // 400(잘못된 영수증)만 버린다
      } catch (_) {
        left.add(s);
      }
    }
    await p.setStringList('iap_pending', left);
    if (sent) await Account.refresh(); // 이용권 다시 받기
  }
}
