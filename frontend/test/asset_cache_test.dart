import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/features/viewer_3d/data/asset_cache_service.dart';

void main() {
  test('AssetCacheService enforces LRU eviction under maxBytes', () async {
    final tempDir = await Directory.systemTemp.createTemp('rigcraft_cache_test_');
    try {
      final cache = AssetCacheService(
        dio: Dio(),
        maxBytes: 10, // 10 bytes cap for fast deterministic test
        directoryProvider: () async => tempDir,
      );

      final cacheSubdir =
          Directory('${tempDir.path}${Platform.pathSeparator}rigcraft_glb_cache');
      await cacheSubdir.create(recursive: true);

      final oldFile = File('${cacheSubdir.path}${Platform.pathSeparator}old.glb');
      await oldFile.writeAsBytes(List<int>.filled(7, 1));
      await oldFile.setLastModified(DateTime.now().subtract(const Duration(hours: 2)));

      final newFile = File('${cacheSubdir.path}${Platform.pathSeparator}new.glb');
      await newFile.writeAsBytes(List<int>.filled(7, 2));
      await newFile.setLastModified(DateTime.now());

      await cache.enforceLruLimit();

      expect(await oldFile.exists(), isFalse);
      expect(await newFile.exists(), isTrue);
      expect(await cache.currentSizeBytes(), 7);
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
