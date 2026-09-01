import 'package:flutter/material.dart';
import '../../../../shared_widgets/main_layout.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String currentRoute;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: currentRoute,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This module ($currentRoute) is configured and ready for data integration.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
