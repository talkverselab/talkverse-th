import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 태국어·라오어 공통 코드가 어긋나지 않았는가 — 어긋나면 `python3 tools/sync_lo.py`.
void main() {
  test('공통 코드가 라오어앱과 같다', () {
    final r = Process.runSync('python3', ['tools/sync_lo.py', '--check']);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
  }, skip: Directory('../lo/lib').existsSync() ? false : '라오어 폴더가 없는 곳(GitHub 빌드)');

  test('두 앱의 lang.dart 에 같은 이름이 있다', () {
    Set<String> names(String p) => {
          for (final m in RegExp(r'^  static (?:const |final |String get |List<String> get |String |int |Future<void> )(\w+)', multiLine: true).allMatches(File(p).readAsStringSync())) m[1]!,
        };
    expect(names('lib/core/lang.dart').length, greaterThan(30));
    expect(names('../lo/lib/core/lang.dart'), names('lib/core/lang.dart'));
  }, skip: Directory('../lo/lib').existsSync() ? false : '라오어 폴더가 없는 곳(GitHub 빌드)');
}
