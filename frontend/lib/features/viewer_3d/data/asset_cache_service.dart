import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/providers/core_providers.dart';

class AssetCacheService {
  AssetCacheService({
    required Dio dio,
    this.maxBytes = 500 * 1024 * 1024, // 500 MB
    Future<Directory> Function()? directoryProvider,
  })  : _dio = dio,
        _directoryProvider = directoryProvider ?? getTemporaryDirectory;

  final Dio _dio;
  final int maxBytes;
  final Future<Directory> Function() _directoryProvider;

  Future<Directory> _cacheDir() async {
    final base = await _directoryProvider();
    final dir = Directory('${base.path}${Platform.pathSeparator}rigcraft_glb_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _safeFileName(String url) {
    final hash = url.codeUnits.fold<int>(
      0x811c9dc5,
      (h, c) => ((h ^ c) * 0x01000193) & 0x7fffffff,
    );
    final ext = url.toLowerCase().endsWith('.png') ? 'png' : 'glb';
    return 'asset_${hash.toRadixString(16)}.$ext';
  }

  /// Fetch from local disk cache (<500ms swap) or download, then enforce LRU cap.
  Future<File?> getOrFetchAsset(String url, {bool cacheEnabled = true}) async {
    if (kIsWeb || url.isEmpty) return null;

    final dir = await _cacheDir();
    final file = File('${dir.path}${Platform.pathSeparator}${_safeFileName(url)}');

    if (cacheEnabled && await file.exists()) {
      // Touch modified timestamp for LRU ordering
      await file.setLastModified(DateTime.now());
      return file;
    }

    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null) return null;

    await file.writeAsBytes(bytes, flush: true);
    if (cacheEnabled) {
      await enforceLruLimit();
    }
    return file;
  }

  /// Evict least-recently-used files until total size <= maxBytes.
  Future<void> enforceLruLimit() async {
    if (kIsWeb) return;
    final dir = await _cacheDir();
    final entities = await dir.list().toList();
    final files = <File>[];
    for (final e in entities) {
      if (e is File) files.add(e);
    }

    final stats = <File, FileStat>{};
    var total = 0;
    for (final f in files) {
      final st = await f.stat();
      stats[f] = st;
      total += st.size;
    }

    if (total <= maxBytes) return;

    // Sort oldest modified first (LRU)
    files.sort(
      (a, b) => stats[a]!.modified.compareTo(stats[b]!.modified),
    );

    for (final f in files) {
      if (total <= maxBytes) break;
      final size = stats[f]!.size;
      await f.delete();
      total -= size;
    }
  }

  Future<int> currentSizeBytes() async {
    if (kIsWeb) return 0;
    final dir = await _cacheDir();
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  Future<void> clearCache() async {
    if (kIsWeb) return;
    final dir = await _cacheDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}

final assetCacheServiceProvider = Provider<AssetCacheService>((ref) {
  return AssetCacheService(dio: ref.watch(apiClientProvider).dio);
});
