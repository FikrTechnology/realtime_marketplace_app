import 'package:flutter/material.dart';
import '../bloc/chat_state.dart';

/// Widget to display connection status
class ConnectionStatusBanner extends StatelessWidget {
  final ChatConnectionStatus status;

  const ConnectionStatusBanner({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    IconData icon;
    String text;

    switch (status) {
      case ChatConnectionStatus.connected:
        backgroundColor = Colors.green;
        textColor = Colors.white;
        icon = Icons.wifi;
        text = 'Connected';
      case ChatConnectionStatus.connecting:
        backgroundColor = Colors.orange;
        textColor = Colors.white;
        icon = Icons.sync;
        text = 'Connecting...';
      case ChatConnectionStatus.disconnected:
        backgroundColor = Colors.grey;
        textColor = Colors.white;
        icon = Icons.wifi_off;
        text = 'Disconnected';
      case ChatConnectionStatus.error:
        backgroundColor = Colors.red;
        textColor = Colors.white;
        icon = Icons.error_outline;
        text = 'Connection Error';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
