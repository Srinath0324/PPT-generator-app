import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class AdvancedOptionsPanel extends StatefulWidget {
  final int slideCount;
  final String language;
  final bool aiImages;
  final bool imageForEachSlide;
  final bool googleImage;
  final bool googleText;
  final String model;
  final String? presentationFor;
  final TextEditingController watermarkUrlController;
  final TextEditingController watermarkWidthController;
  final TextEditingController watermarkHeightController;
  final String watermarkPosition;
  final Function(int) onSlideCountChanged;
  final Function(String) onLanguageChanged;
  final Function(bool) onAiImagesChanged;
  final Function(bool) onImageForEachSlideChanged;
  final Function(bool) onGoogleImageChanged;
  final Function(bool) onGoogleTextChanged;
  final Function(String) onModelChanged;
  final Function(String?) onPresentationForChanged;
  final Function(String) onWatermarkPositionChanged;
  
  const AdvancedOptionsPanel({
    super.key,
    required this.slideCount,
    required this.language,
    required this.aiImages,
    required this.imageForEachSlide,
    required this.googleImage,
    required this.googleText,
    required this.model,
    required this.presentationFor,
    required this.watermarkUrlController,
    required this.watermarkWidthController,
    required this.watermarkHeightController,
    required this.watermarkPosition,
    required this.onSlideCountChanged,
    required this.onLanguageChanged,
    required this.onAiImagesChanged,
    required this.onImageForEachSlideChanged,
    required this.onGoogleImageChanged,
    required this.onGoogleTextChanged,
    required this.onModelChanged,
    required this.onPresentationForChanged,
    required this.onWatermarkPositionChanged,
  });
  
  @override
  State<AdvancedOptionsPanel> createState() => _AdvancedOptionsPanelState();
}

class _AdvancedOptionsPanelState extends State<AdvancedOptionsPanel> {
  bool _isExpanded = false;
  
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
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.tune,
                      color: AppColors.textOnAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      'Advanced Options',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 16),
                  
                  // Slide Count
                  Text(
                    'Slide Count: ${widget.slideCount}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Slider(
                    value: widget.slideCount.toDouble(),
                    min: AppConstants.minSlideCount.toDouble(),
                    max: AppConstants.maxSlideCount.toDouble(),
                    divisions: AppConstants.maxSlideCount - AppConstants.minSlideCount,
                    label: widget.slideCount.toString(),
                    
                    onChanged: (value) {
                      widget.onSlideCountChanged(value.toInt());
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Language
                  DropdownButtonFormField<String>(
                    value: widget.language,
                    decoration: const InputDecoration(
                      labelText: 'Language',
                      prefixIcon: Icon(Icons.language),
                    ),
                    items: AppConstants.languages.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onLanguageChanged(value);
                      }
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // AI Model
                  DropdownButtonFormField<String>(
                    value: widget.model,
                    decoration: const InputDecoration(
                      labelText: 'AI Model',
                      prefixIcon: Icon(Icons.smart_toy),
                    ),
                    items: AppConstants.aiModels.map((model) {
                      return DropdownMenuItem(
                        value: model,
                        child: Text(model),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onModelChanged(value);
                      }
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Presentation For
                  DropdownButtonFormField<String>(
                    value: widget.presentationFor,
                    decoration: const InputDecoration(
                      labelText: 'Presentation For (Optional)',
                      prefixIcon: Icon(Icons.people),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Not specified'),
                      ),
                      ...AppConstants.presentationAudiences.map((audience) {
                        return DropdownMenuItem(
                          value: audience,
                          child: Text(audience),
                        );
                      }),
                    ],
                    onChanged: widget.onPresentationForChanged,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Image Options
                  Text(
                    'Image Options',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  
                  SwitchListTile(
                    title: const Text('AI Generated Images'),
                    subtitle: const Text('Use AI to generate images'),
                    value: widget.aiImages,
                    onChanged: widget.onAiImagesChanged,
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  SwitchListTile(
                    title: const Text('Image on Each Slide'),
                    subtitle: const Text('Add image to every slide'),
                    value: widget.imageForEachSlide,
                    onChanged: widget.onImageForEachSlideChanged,
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  SwitchListTile(
                    title: const Text('Google Images'),
                    subtitle: const Text('Use Google Images'),
                    value: widget.googleImage,
                    onChanged: widget.onGoogleImageChanged,
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  SwitchListTile(
                    title: const Text('Google Text'),
                    subtitle: const Text('Use Google for text content'),
                    value: widget.googleText,
                    onChanged: widget.onGoogleTextChanged,
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Watermark Section
                  Text(
                    'Watermark (Optional)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: widget.watermarkUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Brand Logo URL',
                      hintText: 'https://example.com/logo.png',
                      prefixIcon: Icon(Icons.image),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: widget.watermarkWidthController,
                          decoration: const InputDecoration(
                            labelText: 'Width',
                            hintText: '48',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: widget.watermarkHeightController,
                          decoration: const InputDecoration(
                            labelText: 'Height',
                            hintText: '48',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  DropdownButtonFormField<String>(
                    value: widget.watermarkPosition,
                    decoration: const InputDecoration(
                      labelText: 'Position',
                      prefixIcon: Icon(Icons.place),
                    ),
                    items: AppConstants.watermarkPositions.map((position) {
                      return DropdownMenuItem(
                        value: position,
                        child: Text(position),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onWatermarkPositionChanged(value);
                      }
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
