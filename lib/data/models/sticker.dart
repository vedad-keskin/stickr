/// A single sticker within an album.
class Sticker {
  final String id;
  final String name;
  final int page;
  final int categoryId;
  final String? imageAsset;

  const Sticker({
    required this.id,
    this.name = '',
    required this.page,
    required this.categoryId,
    this.imageAsset,
  });

  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      id: json['id'].toString(), // handles both int and string IDs
      name: (json['name'] as String?) ?? '',
      page: json['page'] as int,
      categoryId: json['categoryId'] as int,
      imageAsset: json['imageAsset'] as String?,
    );
  }
}
