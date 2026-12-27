import '../data/renamed_words.dart';
import '../services/thai_dict_service.dart';
import 'l10n.dart';

/// 이 앱이 가르치는 언어의 값 — 태국어앱과 라오어앱은 같은 코드를 쓰고 **이 파일만 다르다**(2026-12-27).
/// 공통 파일은 ~/talkverse/th 에서 고치고 `python3 tools/sync_lo.py` 로 라오어 폴더에 옮긴다. 이 파일은 옮기지 않는다 —
/// 이름을 더하거나 바꾸면 라오어의 `lib/core/lang.dart` 에도 같은 이름을 둔다.
class Lang {
  Lang._();

  // ── 이름·주소 ──
  static const code = 'th';
  static const packageName = 'thai_universe'; // 통합 앱이 부르는 패키지 이름
  static const storePrefix = 'th_'; // 설정 키·기기 폴더 접두
  static const legacyStore = 'th'; // 단독 앱의 옛 폴더 이름(라오어는 빌드 7 까지 'th' 였다)
  static const scheme = 'talkverse.th'; // 로그인에서 돌아오는 주소
  static const contentTagKey = 'th_i18n_content_etag_';
  static const legacyProducts = {'com.talkverse.thaiUniverse.lifetime': 'lang_th_life', 'lang_th': 'lang_th_life'}; // 옛 평생 상품
  static const privacy = 'https://talkverse.uk/talkverse/th/privacy/';
  static const tts = 'th-TH';

  // ── 메뉴·기능(자료가 없는 것은 끈다) ──
  static const hasReading = true; // 한글 독음
  static const hasGrammar = true;
  static const minLineHeight = 0.0; // 글자 줄 높이의 아래 한도

  // ── 화면 글 ──
  static String get appName => tr('태국어유니버스');
  static String get langName => tr('태국어');
  static String get inUse => tr('태국어 이용 중');
  static String get loginNote => tr('로그인은 선택입니다. 계정 하나로 태국어유니버스와 Talkverse 언어 앱·한자유니버스, talkverse.uk 를 함께 씁니다.');
  static String get sayIt => tr('이 말을 태국어로 해 보세요');
  static String get noVoice => tr('이 기기에는 태국어 음성이 없어 일부 소리가 나지 않아요. 글로 읽어 주세요.');
  static String get scriptHint => tr('예: 방콕 호텔에 늦게 도착해서 체크인');
  static List<String> get paidItems => [tr('회화 2단계 이상 전 편'), tr('문법 3단계부터 · 언어감각 6과부터')];
  static String get freeItems => tr('자주 쓰는 문장 전부, 회화 1단계 절반, 회화 2~4단계 다섯 편씩, 글자·발음·단어 기본, 문법 1~2단계, 언어감각 1~5과는 무료');

  // ── 글자 ──
  static const native = 'ไทย'; // 자막 단추
  static const startWord = 'ภาษาไทย'; // 켜자마자 보이는 화면
  static const studyWord = 'เรียน'; // 커리큘럼 표지
  static const laugh = 'ฮ่าๆ'; // 555
  static const names = ('อเล็กซ์', 'สเตลล่า'); // 이름을 안 넣은 학습자(남·여)
  static const places = {'country': 'เกาหลี', 'city': 'โซล', 'lang': 'ภาษาเกาหลี'};
  static final letters = RegExp(r'[\u0E00-\u0E7F]+');

  /// 녹음 글과 원고를 견줄 때 — 남녀 끝말(ครับ·ค่ะ)과 「나」(ผม·ฉัน)의 차이, 웃음(555)·ๆ·문장부호·띄어쓰기는 보지 않는다.
  static String audioNorm(String s) => s
      .replaceAll(RegExp(r'5{3,}|ฮ่า+ๆ*|ฮ่ะ'), '')
      .replaceAll(RegExp(r'ครับผม|ครับ|ค่ะ|คะ|คับ|ค้าบ|จ้ะ|จ๊ะ'), '')
      .replaceAll(RegExp(r'กระผม|ผม|ดิฉัน|ฉัน'), 'I')
      .replaceAll(RegExp(r'[^\u0E00-\u0E7FIa-z0-9]|ๆ'), '');

  // ── 낱말 ──
  /// 글 안에서 낱말이 시작하는 자리 — หมา 속의 มา 처럼 다른 낱말의 일부는 건너뛴다. 없으면 -1.
  static int wordIndex(String text, String word, [int from = 0]) => ThaiDictService.instance.wordIndex(text, word, from);
  static Future<void> loadWords() => ThaiDictService.instance.ensureLoaded();
  static const renamed = kRenamedWords; // 철자를 고친 낱말(옛 → 새)

  /// 절벽 기준(2026-11-07, 모든 언어앱 공통). 숫자는 태국 드라마 50편 대사(26만 토큰)에서 산출(docs/CONTENT_STATUS.md).
  /// 2026-12-03 사용자 「새 경계로 바꿈」: 12-02 확정 방식(L0 = 누적 60%, L1 = 남은 것의 55%, L2·L3 = 그 뒤 남은 것의 30%·60%, L4 = 70%)의 끝 순위.
  /// 순위는 회화와 같은 낱말 쪼개기로 다시 센 것(tools/cliff_analysis.py → build_cliff_words.py). L4 밖은 학습 범위 밖.
  static const wordCap = 1423;
  static const cliffs = [106, 419, 661, 1139];
  static const cliffPct = [59.9, 81.9, 87.3, 92.8];
  static const capPct = 94.6;

  // ── 내려받기 크기 어림(파일 하나의 KB) ── 서버 파일 150개씩 잰 평균(2026-12-25)
  static const kbCut = 39.5, kbCutLarge = 131.5, kbWord = 19.7, kbVoiceM = 26.4, kbVoiceF = 30.9;
}
