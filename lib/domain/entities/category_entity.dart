class CategoryEntity {
  final int? id;
  final int serverId;
  final String categoryId;
  final String categoryName;
  final String type; // live/vod/series

  CategoryEntity({
    this.id,
    required this.serverId,
    required this.categoryId,
    required this.categoryName,
    required this.type,
  });
}

