import 'package:flutter/material.dart';
import 'core/di/injection_container.dart';
import 'app.dart';

/// Entry point of the application
/// 
/// This is where we:
/// 1. Initialize Flutter binding
/// 2. Set up dependency injection
/// 3. Run the app
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize all dependencies (DI container)
  await initializeDependencies();

  // Run the application
  runApp(const MarketplaceApp());
}
