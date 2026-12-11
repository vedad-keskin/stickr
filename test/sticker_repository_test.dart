import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final first = AlbumRepository.albums.singleWhere((a) => a.id == 'wc2026');
  final second = AlbumRepository.albums.singleWhere((a) => a.id == 'paniniwc2026');
  late Completer<ByteData?> delayedSecond;

  ByteData bytesFor(String asset) =>
      ByteData.sublistView(File(asset).readAsBytesSync());

  setUp(() {
    StickerRepository.clear();
    rootBundle.evict(first.dataAsset);
    rootBundle.evict(second.dataAsset);
    delayedSecond = Completer<ByteData?>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
          final asset = utf8.decode(
            message!.buffer.asUint8List(
              message.offsetInBytes,
              message.lengthInBytes,
            ),
          );
          return asset == second.dataAsset
              ? delayedSecond.future
              : bytesFor(asset);
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
    StickerRepository.clear();
    rootBundle.evict(first.dataAsset);
    rootBundle.evict(second.dataAsset);
  });

  test(
    'a later selection of the loaded album invalidates a pending load',
    () async {
      await StickerRepository.loadAlbum(first);
      final pending = StickerRepository.loadAlbum(second);
      await StickerRepository.loadAlbum(first);
      delayedSecond.complete(bytesFor(second.dataAsset));
      await pending;

      expect(StickerRepository.activeAlbum?.id, first.id);
      expect(StickerRepository.totalStickers, 432);
      expect(StickerRepository.categories.length, 26);
    },
  );

  test('clear invalidates pending activation', () async {
    final pending = StickerRepository.loadAlbum(second);
    StickerRepository.clear();
    delayedSecond.complete(bytesFor(second.dataAsset));
    await pending;

    expect(StickerRepository.isLoaded, isFalse);
    expect(StickerRepository.totalStickers, 0);
    expect(StickerRepository.categories, isEmpty);
  });

  test('overview counts never activate an album', () async {
    final overview = Album(
      id: 'overview-panini',
      name: second.name,
      dataAsset: second.dataAsset,
    );
    await StickerRepository.loadAlbum(first);
    final pendingCounts = StickerRepository.loadAlbumCounts(overview);
    await StickerRepository.loadAlbum(first);
    delayedSecond.complete(bytesFor(second.dataAsset));
    await pendingCounts;

    expect(StickerRepository.totalStickersForAlbum(overview.id), 992);
    expect(StickerRepository.totalCategoriesForAlbum(overview.id), 51);
    expect(StickerRepository.totalPagesForAlbum(overview.id), 99);
    expect(StickerRepository.activeAlbum?.id, first.id);
    expect(StickerRepository.totalStickers, 432);

    StickerRepository.clear();
    await StickerRepository.loadAlbumCounts(overview);
    expect(StickerRepository.isLoaded, isFalse);
  });
}
