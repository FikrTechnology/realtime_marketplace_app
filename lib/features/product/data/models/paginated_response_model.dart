import '../../domain/entities/paginated_list.dart';

/// Paginated response model for data layer
/// Handles API pagination response parsing
class PaginatedResponseModel<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasNextPage;

  const PaginatedResponseModel({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasNextPage,
  });

  /// Create from JSON with a mapper function for items
  factory PaginatedResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsList = (json['items'] as List<dynamic>?)
            ?.map((item) => fromJsonT(item as Map<String, dynamic>))
            .toList() ??
        [];

    return PaginatedResponseModel(
      items: itemsList,
      currentPage: json['current_page'] as int? ?? 1,
      totalPages: json['total_pages'] as int? ?? 1,
      totalItems: json['total_items'] as int? ?? itemsList.length,
      hasNextPage: json['has_next_page'] as bool? ?? false,
    );
  }

  /// Convert to domain entity
  PaginatedList<T> toEntity() {
    return PaginatedList(
      items: items,
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: totalItems,
      hasNextPage: hasNextPage,
    );
  }
}
