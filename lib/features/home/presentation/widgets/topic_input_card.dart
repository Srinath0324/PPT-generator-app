import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';

class TopicInputCard extends StatelessWidget {
  final TextEditingController topicController;
  final TextEditingController extraInfoController;
  
  const TopicInputCard({
    super.key,
    required this.topicController,
    required this.extraInfoController,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: AppColors.shadowLight,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.textOnPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Presentation Topic',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: topicController,
              maxLines: 3,
              validator: Validators.validateTopic,
              decoration: const InputDecoration(
                hintText: 'Enter your topic (e.g., Artificial Intelligence in Healthcare)',
                labelText: 'Topic',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: extraInfoController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Additional context or focus areas (optional)',
                labelText: 'Extra Information',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
