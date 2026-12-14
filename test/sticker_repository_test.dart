import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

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

  test('collections follow release order, newest first', () {
    expect(AlbumRepository.albums.map((album) => album.id), [
      'onepiece',
      'paniniwc2026',
      'wc2026',
      'harrypotterquidditch2024',
      'dc',
      'harrypotter2024',
    ]);
    final classic = jsonDecode(File('lib/data/albums/harrypotter2024.json').readAsStringSync());
    final quidditch = jsonDecode(File('lib/data/albums/harrypotterquidditch2024.json').readAsStringSync());
    expect(classic['year'], 2023);
    expect(quidditch['year'], 2024);
  });

  for (final entry in {'onepiece': 23, 'harrypotter2024': 24, 'harrypotterquidditch2024': 26, 'dc': 17}.entries) {
  test('${entry.key} has distinct items with small bundled images and no pages', () async {
    final album = AlbumRepository.albums.singleWhere((a) => a.id == entry.key);
    await StickerRepository.loadAlbum(album);
    final items = StickerRepository.categories
        .expand((c) => StickerRepository.stickersForCategory(c.id)).toList();
    expect(album.isFigurineCollection, isTrue);
    expect(items, hasLength(entry.value));
    expect(items.map((s) => s.id).toSet(), hasLength(entry.value));
    if (entry.key == 'harrypotter2024') {
      expect(album.name, 'Kinder Joy Harry Potter');
      expect(album.name, isNot(contains('US')));
      expect(items.map((s) => s.id), containsAll(['VD385', 'VD422', 'VD423']));
    }
    expect(StickerRepository.totalPages, 0);
    if (entry.key == 'harrypotterquidditch2024') {
      expect(album.name, 'Kinder Joy Harry Potter Quidditch');
      expect(items.map((s) => s.id), containsAll(['VD390A', 'VD391A', 'VT401', 'VT413', 'VT443']));
      expect(items.map((s) => s.id), isNot(contains('VD385')));
    }
    if (entry.key == 'dc') {
      expect(album.name, 'Kinder Joy DC heroes');
      expect(items.map((s) => s.id), containsAll(['VT270', 'VT272', 'VT272A', 'VT279', 'VT282']));
    }
    var imageBytes = 0;
    for (final item in items) {
      expect(item.name, isNotEmpty);
      final bytes = File(item.imageAsset!).readAsBytesSync();
      imageBytes += bytes.length;
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, lessThanOrEqualTo(320));
      expect(image.height, lessThanOrEqualTo(320));
      image.dispose();
      codec.dispose();
    }
    imageBytes += File(album.coverAsset).lengthSync();
    // Includes the refreshed, more detailed collection covers.
    expect(imageBytes, lessThan(512 * 1024));
    await StickerRepository.loadAlbum(first);
    expect(StickerRepository.totalStickers, 432);
    expect(StickerRepository.activeAlbum!.isFigurineCollection, isFalse);
  });
  }
}
