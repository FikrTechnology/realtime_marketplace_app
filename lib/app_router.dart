import 'package:flutter/material.dart';
import 'features/product/presentation/pages/product_list_page.dart';
import 'features/chat/presentation/pages/chat_page.dart';

/// App Router - Centralized routing configuration
class AppRouter {
  static const String products = '/';
  static const String chat = '/chat';

  /// Generate routes based on settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case products:
        return MaterialPageRoute(
          builder: (_) => const ProductListPage(),
          settings: settings,
        );
      case chat:
        return MaterialPageRoute(
          builder: (_) => const ChatPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
