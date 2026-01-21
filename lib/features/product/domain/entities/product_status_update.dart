import 'package:equatable/equatable.dart';

/// Represents a real-time status update for a product
/// Used for streaming availability changes
class ProductStatusUpdate extends Equatable {
  final String productId;
  final bool isAvailable;
  final int? newStock;
  final DateTime updatedAt;

  const ProductStatusUpdate({
    required this.productId,
    required this.isAvailable,
    this.newStock,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [productId, isAvailable, newStock, updatedAt];
}
