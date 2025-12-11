import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';

class TopicInputCard extends StatelessWidget {
  final TextEditingController topicController;
  
  const TopicInputCard({
    super.key,
    required this.topicController,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shadowColor: AppColors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.edit_note,
                    color: AppColors.textOnAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create AI ppt slides',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Describe your presentation topic in detail',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: topicController,
              maxLines: 6,
              validator: Validators.validateTopic,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Example: "The Future of Artificial Intelligence - covering machine learning, neural networks, ethical considerations, and real-world applications"',
                labelText: 'Topic',
                alignLabelWithHint: true,
                hintMaxLines: 3,
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
