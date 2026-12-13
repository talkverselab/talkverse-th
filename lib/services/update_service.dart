import 'package:package_info_plus/package_info_plus.dart';
import '../core/l10n.dart';

/// 앱 버전 표시만 — 앱 안에서 APK 를 내려받아 설치하던 길은 뺐다(Play 정책·외부 리뷰 12-13).
/// 새 빌드는 스토어·Zealot(apps.talkverse.uk)으로만 받는다.
class UpdateService {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  int _currentBuild = 0;
  String _currentVersion = '';

  int get currentBuild => _currentBuild;
  String get currentVersion => _currentVersion;

  String get currentText => _currentVersion.isEmpty
      ? tr('확인 중')
      : trf('{0} · 빌드 {1}', [_currentVersion, _currentBuild]);

  Future<void> loadCurrent() async {
    final info = await PackageInfo.fromPlatform();
    _currentVersion = info.version;
    _currentBuild = int.tryParse(info.buildNumber) ?? 0;
  }
}
