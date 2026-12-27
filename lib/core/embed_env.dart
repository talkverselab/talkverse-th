
import 'lang.dart';
import 'dart:io';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// 통합 앱(Talkverse, com.talkverse.app) 안에 패키지로 들어갔는지 — `embedInit()` 이 정한다(2026-11-09, ~/talkverse/talkverse-app/EMBED_GUIDE.md).
/// 단독 앱에서는 false 이고 모든 동작이 예전과 같다.
bool embedded = false;

/// 이 언어의 저장 이름 접두(설정 키·기기 폴더·DB). 다른 언어 패키지와 겹치지 않게.
const storePrefix = Lang.storePrefix;

const packageName = Lang.packageName;

/// 에셋 경로 — 패키지로 들어가면 Flutter 가 `packages/<패키지>/` 아래에 둔다.
String assetPath(String p) => embedded && p.startsWith('assets/') ? 'packages/$packageName/$p' : p;

/// AssetManifest 의 키 → 앱 안 상대 경로(`assets/...`). 패키지 접두가 있으면 뗀다.
String stripAssetPrefix(String p) => p.startsWith('packages/$packageName/') ? p.substring('packages/$packageName/'.length) : p;

/// 글꼴 이름 — 패키지 글꼴은 `packages/<패키지>/<family>`.
String? fontFamilyOf(String? f) => f == null || !embedded ? f : 'packages/$packageName/$f';

/// 이 앱이 쓰는 에셋 번들 — `assets/...` 키에 패키지 접두를 붙여 rootBundle 로 넘긴다(단독 앱이면 그대로).
/// 화면·서비스는 rootBundle 대신 이것을 쓴다(파일마다 경로를 고치지 않으려고).
final AssetBundle tvBundle = _PrefixBundle(rootBundle);

class _PrefixBundle extends AssetBundle {
  _PrefixBundle(this._b);
  final AssetBundle _b;
  @override
  Future<ByteData> load(String key) => _b.load(assetPath(key));
  @override
  Future<ImmutableBuffer> loadBuffer(String key) => _b.loadBuffer(assetPath(key));
  @override
  Future<String> loadString(String key, {bool cache = true}) => _b.loadString(assetPath(key), cache: cache);
  @override
  Future<T> loadStructuredData<T>(String key, Future<T> Function(String value) parser) => _b.loadStructuredData(assetPath(key), parser);
  @override
  Future<T> loadStructuredBinaryData<T>(String key, FutureOr<T> Function(ByteData data) parser) => _b.loadStructuredBinaryData(assetPath(key), parser);
  @override
  void evict(String key) => _b.evict(assetPath(key));
  @override
  void clear() => _b.clear();
}

String? _dir;

/// 옛 저장 이름([oldName])을 이 언어 이름([newName])으로 한 번 옮기고 새 경로를 준다(파일·폴더 모두).
/// 단독 앱에서만 옮긴다 — 통합 앱의 옛 이름은 태국어 패키지 것일 수 있어 건드리지 않는다. 못 옮기면 새로 받는다.
String adoptLegacy(String root, String oldName, String newName) {
  final to = '$root/$newName', from = '$root/$oldName';
  if (embedded || FileSystemEntity.typeSync(to) != FileSystemEntityType.notFound) return to;
  try {
    switch (FileSystemEntity.typeSync(from)) {
      case FileSystemEntityType.directory:
        Directory(from).renameSync(to);
      case FileSystemEntityType.file:
        File(from).renameSync(to);
      default:
    }
  } catch (_) {}
  return to;
}

/// 이 언어 전용 기기 저장 폴더(Application Support/<언어 코드>) — 서버 원고는 단독 앱도 여기에 둔다. 라오어는 빌드 7 까지 `th` 였다.
Future<String> dataDir() async {
  if (_dir != null) return _dir!;
  final d = Directory(adoptLegacy((await getApplicationSupportDirectory()).path, Lang.legacyStore, Lang.code));
  if (!d.existsSync()) d.createSync(recursive: true);
  return _dir = d.path;
}

/// 기기 폴더 고르기: 통합 앱이면 Application Support/<언어 코드>/(name), 단독 앱이면 [legacy].
Future<String> storeDir(String name, Future<String> Function() legacy) async => embedded ? '${await dataDir()}/$name' : await legacy();

