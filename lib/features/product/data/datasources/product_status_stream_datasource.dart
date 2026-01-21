import 'dart:async';
import 'dart:math';
import '../../domain/entities/product_status_update.dart';

/// Data source for real-time product status updates
/// Uses Stream to emit status changes
abstract class ProductStatusStreamDataSource {
  /// Get stream of product status updates
  Stream<ProductStatusUpdate> get statusStream;

  /// Start emitting status updates
  void startSimulation();

  /// Stop emitting status updates
  void stopSimulation();

  /// Dispose resources
  void dispose();
}

/// Implementation that simulates real-time product status changes
/// In production, this would connect to a real-time service (WebSocket, SSE, etc.)
class ProductStatusStreamDataSourceImpl implements ProductStatusStreamDataSource {
  final _statusController = StreamController<ProductStatusUpdate>.broadcast();
  Timer? _simulationTimer;
  final Random _random = Random();

  /// List of product IDs to simulate updates for
  final List<String> _productIds = List.generate(
    100,
    (index) => 'product_$index',
  );

  @override
  Stream<ProductStatusUpdate> get statusStream => _statusController.stream;

  @override
  void startSimulation() {
    // Stop any existing simulation
    stopSimulation();

    // Emit random status updates every 3-8 seconds
    _scheduleNextUpdate();
  }

  void _scheduleNextUpdate() {
    final delaySeconds = _random.nextInt(5) + 3; // 3-8 seconds
    
    _simulationTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!_statusController.isClosed) {
        _emitRandomUpdate();
        _scheduleNextUpdate();
      }
    });
  }

  void _emitRandomUpdate() {
    final productId = _productIds[_random.nextInt(_productIds.length)];
    final isAvailable = _random.nextBool();
    final newStock = isAvailable ? _random.nextInt(50) + 1 : 0;

    final update = ProductStatusUpdate(
      productId: productId,
      isAvailable: isAvailable,
      newStock: newStock,
      updatedAt: DateTime.now(),
    );

    print('Emitting status update: $productId -> ${isAvailable ? "Available" : "Sold Out"}');
    _statusController.add(update);
  }

  @override
  void stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  @override
  void dispose() {
    stopSimulation();
    _statusController.close();
  }
}
