import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/snackbar.dart';
import '../../../../core/models/credentials_model.dart';
import '../../../../core/storage/credentials_storage.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart' as auth;
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/models/ppt_request_model.dart';
import '../bloc/generation_bloc.dart';
import '../widgets/topic_input_card.dart';
import '../widgets/template_selector.dart';
import '../widgets/advanced_options_panel.dart';
import 'credentials_page.dart';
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
  // Watermark settings
  bool _useWatermark = false;
  final _watermarkUrlController = TextEditingController();
  final _watermarkWidthController = TextEditingController(text: '100');
  final _watermarkHeightController = TextEditingController(text: '100');
  
  // User credentials
  CredentialsModel? _credentials;
  
  @override
  void initState() {
    super.initState();
    _loadCredentials();
  }
  
  Future<void> _loadCredentials() async {
    final credentials = await CredentialsStorage.getCredentials();
    if (mounted) {
      setState(() {
        _credentials = credentials;
      });
    }
  }
  String? _presentationFor;
  String _watermarkPosition = 'BottomRight';
  
  @override
  void dispose() {
    _topicController.dispose();
    _watermarkUrlController.dispose();
    _watermarkWidthController.dispose();
    _watermarkHeightController.dispose();
    super.dispose();
  }
  
  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    // Get credentials (user-provided or from env)
    final email = _credentials?.email ?? AppConstants.magicSlidesEmail;
    final accessId = _credentials?.accessId ?? AppConstants.magicSlidesAccessId;
    
    if (email.isEmpty || accessId.isEmpty) {
      await _showCredentialsDialog();
      return;
    }
    
    try {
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
        email: email,
        accessId: accessId,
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
      context.read<GenerationBloc>().add(GeneratePresentationRequested(request));
    } catch (e) {
      ModernSnackBar.show(
        context,
        message: 'Error: $e',
        type: SnackBarType.error,
      );
    }
  }
  
  Future<void> _showCredentialsDialog({String? errorMessage}) async {
    final credentials = await Navigator.of(context).push<CredentialsModel>(
      MaterialPageRoute(
        builder: (context) => CredentialsPage(errorMessage: errorMessage),
      ),
    );
    
    if (credentials != null) {
      await CredentialsStorage.saveCredentials(credentials);
      setState(() {
        _credentials = credentials;
      });
      
      // Retry generation with new credentials
      _handleGenerate();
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
                if (state is GenerationInsufficientCredits) {
                  // Navigate to credentials page with error message
                  _showCredentialsDialog(errorMessage: state.message);
                } else if (state is GenerationError) {
                  ModernSnackBar.show(
                    context,
                    message: state.message,
                    type: SnackBarType.error,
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
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome,
                                  size: 24,
                                  color: AppColors.textOnAccent,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Text(
                                'MagicSlides',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            // Settings button for credentials
                            IconButton(
                              icon: const Icon(Icons.settings_outlined),
                              tooltip: 'Update Credentials',
                              onPressed: isGenerating ? null : () {
                                _showCredentialsDialog();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.logout, color: AppColors.textPrimary),
                              onPressed: isGenerating
                                  ? null
                                  : () {
                                      context.read<auth.AuthBloc>().add(auth.AuthSignOutRequested());
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => const LoginPage(),
                                        ),
                                      );
                                    },
                            ),
                          ],
                        ),
                        
                        // Content
                        SliverPadding(
                          padding: const EdgeInsets.all(20),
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
                                    ).animate().fadeIn(duration: 400.ms).slideY(
                                          begin: 0.2,
                                          duration: 400.ms,
                                        ),
                                    
                                    const SizedBox(height: 20),
                                    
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
                                    
                                    const SizedBox(height: 20),
                                    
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
                                    
                                    const SizedBox(height: 28),
                                    
                                    // Generate Button
                                    GradientButton(
                                      text: 'Generate Presentation',
                                      onPressed: _handleGenerate,
                                      isLoading: isGenerating,
                                      height: 64,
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
                        color: AppColors.textPrimary.withOpacity(0.7),
                        child: Center(
                          child: Card(
                            margin: const EdgeInsets.all(32),
                            elevation: 8,
                            shadowColor: AppColors.shadow,
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.auto_awesome,
                                      size: 48,
                                      color: AppColors.textOnAccent,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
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
