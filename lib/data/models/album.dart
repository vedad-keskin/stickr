/// A sticker album definition.
/// Albums are registered statically in AlbumRepository.
class Album {
  final String id;
  final String name;
  final String dataAsset;
  final bool isFigurineCollection;
  final String? coverImageAsset;

  /// Scale factor for sticker number font size (1.0 = default).
  final double stickerFontScale;

  const Album({
    required this.id,
    required this.name,
    required this.dataAsset,
    this.isFigurineCollection = false,
    this.coverImageAsset,
    this.stickerFontScale = 1.0,
  });

  /// Cover image path for album selection grid.
  String get coverAsset => coverImageAsset ?? 'assets/albums/$id.png';
}
