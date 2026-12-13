import 'package:stickr/data/models/album.dart';

/// Static registry of all available sticker albums.
class AlbumRepository {
  AlbumRepository._();

  // Newest albums first.
  static const List<Album> albums = [
    Album(
      id: 'dc',
      name: 'Kinder Joy DC heroes',
      dataAsset: 'lib/data/albums/dc.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/dc.webp',
    ),
    Album(
      id: 'harrypotter2024',
      name: 'Kinder Joy Harry Potter 2024',
      dataAsset: 'lib/data/albums/harrypotter2024.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/harrypotter2024.webp',
    ),
    Album(
      id: 'onepiece',
      name: 'Kinder Joy One Piece',
      dataAsset: 'lib/data/albums/onepiece.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/onepiece.webp',
    ),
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
