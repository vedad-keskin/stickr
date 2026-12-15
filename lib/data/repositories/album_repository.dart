import 'package:stickr/data/models/album.dart';

/// Static registry of all available sticker albums.
class AlbumRepository {
  AlbumRepository._();

  // Release order, newest first (not the order collections were added).
  static const List<Album> albums = [
    Album(
      id: 'onepiece',
      name: 'Kinder Joy One Piece',
      shortName: 'One Piece',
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
    Album(
      id: 'harrypotterquidditch2024',
      name: 'Kinder Joy Harry Potter Quidditch',
      shortName: 'Harry Potter Quidditch',
      dataAsset: 'lib/data/albums/harrypotterquidditch2024.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/harrypotterquidditch2024.webp',
    ),
    Album(
      id: 'dc',
      name: 'Kinder Joy DC heroes',
      shortName: 'DC Heroes',
      dataAsset: 'lib/data/albums/dc.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/dc.webp',
    ),
    Album(
      id: 'harrypotter2024',
      name: 'Kinder Joy Harry Potter',
      shortName: 'Harry Potter',
      dataAsset: 'lib/data/albums/harrypotter2024.json',
      isFigurineCollection: true,
      coverImageAsset: 'assets/albums/harrypotter2024.webp',
    ),
  ];
}
