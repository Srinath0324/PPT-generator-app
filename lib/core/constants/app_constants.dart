class AppConstants {
  // App Info
  static const String appName = 'MagicSlides';
  static const String appVersion = '1.0.0';
  
  // API Endpoints
  static const String magicSlidesApiUrl = 'https://api.magicslides.app/public/api/ppt_from_topic';
  
  // Supabase (loaded from .env)
  static String supabaseUrl = '';
  static String supabaseAnonKey = '';
  
  // MagicSlides (loaded from .env)
  static String magicSlidesAccessId = '';
  static String magicSlidesEmail = '';
  
  // Default Values
  static const int defaultSlideCount = 10;
  static const int minSlideCount = 1;
  static const int maxSlideCount = 50;
  static const String defaultLanguage = 'en';
  static const String defaultModel = 'gpt-4';
  
  // Template Lists
  static const List<String> defaultTemplates = [
    'bullet-point1',
    'bullet-point2',
    'bullet-point4',
    'bullet-point5',
    'bullet-point6',
    'bullet-point7',
    'bullet-point8',
    'bullet-point9',
    'bullet-point10',
    'custom2',
    'custom3',
    'custom4',
    'custom5',
    'custom6',
    'custom7',
    'custom8',
    'custom9',
    'verticalBulletPoint1',
    'verticalCustom1',
  ];
  
  static const List<String> editableTemplates = [
    'ed-bullet-point1',
    'ed-bullet-point2',
    'ed-bullet-point4',
    'ed-bullet-point5',
    'ed-bullet-point6',
    'ed-bullet-point7',
    'ed-bullet-point9',
    'custom gold 1',
    'custom Dark 1',
    'custom sync 1',
    'custom sync 2',
    'custom sync 3',
    'custom sync 4',
    'custom sync 5',
    'custom sync 6',
    'custom-ed-7',
    'custom-ed-8',
    'custom-ed-9',
    'custom-ed-10',
    'custom-ed-11',
    'custom-ed-12',
    'pitchdeckorignal',
    'pitch-deck-2',
    'pitch-deck-3',
  ];
  
  // Languages
  static const Map<String, String> languages = {
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'it': 'Italian',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'zh': 'Chinese',
    'ja': 'Japanese',
    'ko': 'Korean',
    'ar': 'Arabic',
    'hi': 'Hindi',
  };
  
  // Models
  static const List<String> aiModels = ['gpt-4', 'gpt-3.5-turbo'];
  
  // Presentation Audience
  static const List<String> presentationAudiences = [
    'students',
    'teachers',
    'business professionals',
    'investors',
    'general audience',
    'technical audience',
    'executives',
    'clients',
  ];
  
  // Watermark Positions
  static const List<String> watermarkPositions = [
    'TopLeft',
    'TopRight',
    'BottomLeft',
    'BottomRight',
    'Center',
  ];
  
  // Validation
  static const int minTopicLength = 3;
  static const int maxTopicLength = 500;
  static const int minPasswordLength = 6;
  
  // Storage Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserEmail = 'user_email';
  static const String keyUserId = 'user_id';
  
  // Error Messages
  static const String errorNoInternet = 'No internet connection. Please check your network.';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorInvalidEmail = 'Please enter a valid email address.';
  static const String errorWeakPassword = 'Password must be at least 6 characters.';
  static const String errorEmptyTopic = 'Please enter a topic for your presentation.';
  static const String errorTopicTooShort = 'Topic must be at least 3 characters.';
  static const String errorApiFailure = 'Failed to generate presentation. Please try again.';
  
  // Success Messages
  static const String successSignup = 'Account created successfully!';
  static const String successLogin = 'Welcome back!';
  static const String successGeneration = 'Presentation generated successfully!';
  static const String successDownload = 'File downloaded successfully!';
}
