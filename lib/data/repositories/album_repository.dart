import 'package:stickr/data/models/album.dart';

/// Static registry of all available sticker albums.
class AlbumRepository {
  AlbumRepository._();

  // Newest albums first.
  static const List<Album> albums = [
    Album(
      id: 'paniniwc2026',
      name: 'Panini World Cup 2026',
      dataAsset: 'lib/data/albums/paniniwc2026.json',
      stickerFontScale: 0.75,
    ),
    Album(
      id: 'wc2026',
      name: 'World Cup 2026',
      dataAsset: 'lib/data/albums/wc2026.json',
    ),
  ];
}
