import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class TemplateSelector extends StatelessWidget {
  final bool isEditableTemplate;
  final String? selectedTemplate;
  final Function(bool) onTemplateTypeChanged;
  final Function(String?) onTemplateChanged;
  
  const TemplateSelector({
    super.key,
    required this.isEditableTemplate,
    required this.selectedTemplate,
    required this.onTemplateTypeChanged,
    required this.onTemplateChanged,
  });
  
  @override
  Widget build(BuildContext context) {
    final templates = isEditableTemplate
        ? AppConstants.editableTemplates
        : AppConstants.defaultTemplates;
    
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
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.palette_outlined,
                    color: AppColors.textOnAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 18),
                Text(
                  'Template Selection',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Template Type Toggle
            Row(
              children: [
                Expanded(
                  child: _TemplateTypeCard(
                    title: 'Default',
                    subtitle: 'Standard templates',
                    icon: Icons.article_outlined,
                    isSelected: !isEditableTemplate,
                    onTap: () => onTemplateTypeChanged(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TemplateTypeCard(
                    title: 'Editable',
                    subtitle: 'Customizable templates',
                    icon: Icons.edit_outlined,
                    isSelected: isEditableTemplate,
                    onTap: () => onTemplateTypeChanged(true),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Template Dropdown
            DropdownButtonFormField<String>(
              value: selectedTemplate,
              decoration: const InputDecoration(
                labelText: 'Choose Template',
                hintText: 'Select a template',
                prefixIcon: Icon(Icons.layers_outlined),
              ),
              items: templates.map((template) {
                return DropdownMenuItem(
                  value: template,
                  child: Text(template),
                );
              }).toList(),
              onChanged: onTemplateChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _TemplateTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          color: isSelected
              ? AppColors.accent.withOpacity(0.05)
              : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.accent : AppColors.textSecondary,
              size: 32,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
