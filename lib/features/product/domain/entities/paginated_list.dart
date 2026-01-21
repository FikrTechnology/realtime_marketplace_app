import 'package:equatable/equatable.dart';

/// Represents a paginated list response
/// Contains the data and pagination metadata
class PaginatedList<T> extends Equatable {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasNextPage;

  const PaginatedList({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasNextPage,
  });

  /// Check if this is the first page
  bool get isFirstPage => currentPage == 1;

  /// Check if we've reached the last page
  bool get isLastPage => !hasNextPage;

  @override
  List<Object?> get props => [
        items,
        currentPage,
        totalPages,
        totalItems,
        hasNextPage,
      ];
}
