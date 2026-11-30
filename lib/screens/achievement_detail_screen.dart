import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/achievement.dart';

class AchievementDetailScreen extends StatelessWidget {
  const AchievementDetailScreen({required this.achievement, super.key});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          achievement.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (achievement.achievementImageUrl.trim().isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  achievement.achievementImageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              achievement.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            if (achievement.monthYear.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Date: ${achievement.monthYear}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(achievement.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text(
              'Stars: ${achievement.starCount}',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            if (achievement.starredByNames.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Starred by: ${achievement.starredByNames}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
