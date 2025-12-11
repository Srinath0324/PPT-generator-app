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
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.palette_outlined,
                    color: AppColors.textOnPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Template Selection',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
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
            
            const SizedBox(height: 16),
            
            // Template Dropdown
            DropdownButtonFormField<String>(
              value: selectedTemplate,
              decoration: const InputDecoration(
                labelText: 'Choose Template',
                hintText: 'Select a template',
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? AppColors.primary.withOpacity(0.05)
              : Colors.transparent,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
