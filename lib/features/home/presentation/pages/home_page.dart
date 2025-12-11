import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart' as auth;
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/models/ppt_request_model.dart';
import '../bloc/generation_bloc.dart';
import '../widgets/topic_input_card.dart';
import '../widgets/template_selector.dart';
import '../widgets/advanced_options_panel.dart';
import '../../../auth/presentation/widgets/gradient_button.dart';
import '../../../preview/presentation/pages/preview_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _extraInfoController = TextEditingController();
  
  // Template selection
  bool _isEditableTemplate = false;
  String? _selectedTemplate;
  
  // Advanced options
  int _slideCount = AppConstants.defaultSlideCount;
  String _language = AppConstants.defaultLanguage;
  bool _aiImages = false;
  bool _imageForEachSlide = true;
  bool _googleImage = false;
  bool _googleText = false;
  String _model = AppConstants.defaultModel;
  String? _presentationFor;
  
  // Watermark
  final _watermarkUrlController = TextEditingController();
  final _watermarkWidthController = TextEditingController(text: '48');
  final _watermarkHeightController = TextEditingController(text: '48');
  String _watermarkPosition = 'BottomRight';
  
  @override
  void dispose() {
    _topicController.dispose();
    _extraInfoController.dispose();
    _watermarkUrlController.dispose();
    _watermarkWidthController.dispose();
    _watermarkHeightController.dispose();
    super.dispose();
  }
  
  void _handleGenerate() {
    if (_formKey.currentState!.validate()) {
      // Get user email from auth bloc
      final authState = context.read<auth.AuthBloc>().state;
      String userEmail = AppConstants.magicSlidesEmail;
      
      if (authState is auth.AuthAuthenticated) {
        userEmail = authState.user.email;
      }
      
      // Determine template
      String template = _selectedTemplate ?? 
          (_isEditableTemplate 
              ? AppConstants.editableTemplates.first 
              : AppConstants.defaultTemplates.first);
      
      // Create watermark if URL is provided
      WatermarkModel? watermark;
      if (_watermarkUrlController.text.isNotEmpty) {
        watermark = WatermarkModel(
          width: _watermarkWidthController.text,
          height: _watermarkHeightController.text,
          brandURL: _watermarkUrlController.text,
          position: _watermarkPosition,
        );
      }
      
      // Create request
      final request = PptRequestModel(
        topic: _topicController.text.trim(),
        extraInfoSource: _extraInfoController.text.isNotEmpty 
            ? _extraInfoController.text.trim() 
            : null,
        email: userEmail,
        accessId: AppConstants.magicSlidesAccessId,
        template: template,
        language: _language,
        slideCount: _slideCount,
        aiImages: _aiImages,
        imageForEachSlide: _imageForEachSlide,
        googleImage: _googleImage,
        googleText: _googleText,
        model: _model,
        presentationFor: _presentationFor,
        watermark: watermark,
      );
      
      // Dispatch generation event
      context.read<GenerationBloc>().add(
            GeneratePresentationRequested(request),
          );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: SafeArea(
            child: BlocConsumer<GenerationBloc, GenerationState>(
              listener: (context, state) {
                if (state is GenerationError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                } else if (state is GenerationSuccess) {
                  if (state.response.url != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PreviewPage(
                          pptUrl: state.response.url!,
                        ),
                      ),
                    );
                  }
                }
              },
              builder: (context, generationState) {
                final isGenerating = generationState is GenerationLoading;
                
                return Stack(
                  children: [
                    CustomScrollView(
                      slivers: [
                        // App Bar
                        SliverAppBar(
                          floating: true,
                          snap: true,
                          elevation: 0,
                          backgroundColor: Colors.transparent,
                          title: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.slideshow_rounded,
                                  size: 20,
                                  color: AppColors.textOnPrimary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    AppColors.primaryGradient.createShader(bounds),
                                child: const Text(
                                  'MagicSlides',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textOnPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            IconButton(
                              icon: const Icon(Icons.logout, color: AppColors.textPrimary),
                              onPressed: isGenerating
                                  ? null
                                  : () {
                                      context.read<auth.AuthBloc>().add(auth.AuthSignOutRequested());
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(builder: (_) => const LoginPage()),
                                        (route) => false,
                                      );
                                    },
                            ),
                          ],
                        ),
                        
                        // Content
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Topic Input Card
                                    TopicInputCard(
                                      topicController: _topicController,
                                      extraInfoController: _extraInfoController,
                                    ).animate().fadeIn(duration: 400.ms).slideY(
                                          begin: 0.2,
                                          duration: 400.ms,
                                        ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Template Selector
                                    TemplateSelector(
                                      isEditableTemplate: _isEditableTemplate,
                                      selectedTemplate: _selectedTemplate,
                                      onTemplateTypeChanged: (isEditable) {
                                        setState(() {
                                          _isEditableTemplate = isEditable;
                                          _selectedTemplate = null;
                                        });
                                      },
                                      onTemplateChanged: (template) {
                                        setState(() {
                                          _selectedTemplate = template;
                                        });
                                      },
                                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(
                                          begin: 0.2,
                                          duration: 400.ms,
                                        ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Advanced Options
                                    AdvancedOptionsPanel(
                                      slideCount: _slideCount,
                                      language: _language,
                                      aiImages: _aiImages,
                                      imageForEachSlide: _imageForEachSlide,
                                      googleImage: _googleImage,
                                      googleText: _googleText,
                                      model: _model,
                                      presentationFor: _presentationFor,
                                      watermarkUrlController: _watermarkUrlController,
                                      watermarkWidthController: _watermarkWidthController,
                                      watermarkHeightController: _watermarkHeightController,
                                      watermarkPosition: _watermarkPosition,
                                      onSlideCountChanged: (value) {
                                        setState(() => _slideCount = value);
                                      },
                                      onLanguageChanged: (value) {
                                        setState(() => _language = value);
                                      },
                                      onAiImagesChanged: (value) {
                                        setState(() => _aiImages = value);
                                      },
                                      onImageForEachSlideChanged: (value) {
                                        setState(() => _imageForEachSlide = value);
                                      },
                                      onGoogleImageChanged: (value) {
                                        setState(() => _googleImage = value);
                                      },
                                      onGoogleTextChanged: (value) {
                                        setState(() => _googleText = value);
                                      },
                                      onModelChanged: (value) {
                                        setState(() => _model = value);
                                      },
                                      onPresentationForChanged: (value) {
                                        setState(() => _presentationFor = value);
                                      },
                                      onWatermarkPositionChanged: (value) {
                                        setState(() => _watermarkPosition = value);
                                      },
                                    ).animate().fadeIn(delay: 400.ms, duration: 400.ms).slideY(
                                          begin: 0.2,
                                          duration: 400.ms,
                                        ),
                                    
                                    const SizedBox(height: 24),
                                    
                                    // Generate Button
                                    GradientButton(
                                      text: 'Generate Presentation',
                                      onPressed: _handleGenerate,
                                      isLoading: isGenerating,
                                      height: 60,
                                    ).animate().fadeIn(delay: 600.ms, duration: 400.ms).scale(
                                          begin: const Offset(0.9, 0.9),
                                          duration: 400.ms,
                                        ),
                                    
                                    const SizedBox(height: 32),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ],
                    ),
                    
                    // Loading Overlay
                    if (isGenerating)
                      Container(
                        color: Colors.black54,
                        child: Center(
                          child: Card(
                            margin: const EdgeInsets.all(32),
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(),
                                  const SizedBox(height: 24),
                                  Text(
                                    (generationState as GenerationLoading)
                                            .progressMessage ??
                                        'Generating your presentation...',
                                    style: Theme.of(context).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'This may take 10-30 seconds',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
  }
}
