import 'package:flutter/material.dart';

class HealthSourceBanner extends StatelessWidget {
  const HealthSourceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Дані надходять у реальному часі через Google Health Connect із вашого смарт-годинника або фітнес-браслета.',
                style: TextStyle(fontSize: 13, color: Colors.blue.shade900),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
