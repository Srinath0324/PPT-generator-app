# MagicSlides PPT Generator

A modern Flutter application that generates professional PowerPoint presentations using AI. Built with clean architecture and featuring a beautiful UI/UX.


##  Demo & Downloads

- **GitHub Repository**: [PPT-generator-app](https://github.com/Srinath0324/PPT-generator-app)
- **App Demo & APK**: [Google Drive](https://drive.google.com/drive/folders/1jrGmjq29qLEdrIzkuIo9ga-uj8PdA1YJ?usp=sharing)

## 📖 Overview

MagicSlides PPT Generator is an AI-powered mobile application that transforms your ideas into professional presentations. Simply enter a topic, customize your preferences, and let AI create a complete PowerPoint presentation for you.

## ✨ Features

### Core Functionality

- **AI-Powered Generation**: Create presentations from simple text prompts using GPT-4
- **Template Selection**: Choose from default or editable templates
- **Customization Options**:
  - Slide count (5-15 slides)
  - Multiple languages support
  - AI-generated images
  - Google Images integration
  - Custom watermarks
  - Presentation audience targeting

### User Experience

- **Modern UI/UX**: design with vibrant blue accents
- **Credentials Management**: Persistent storage of MagicSlides API credentials
- **Real-time Preview**: View generated presentations (PDF format)
- **Easy Download**: One-tap download with automatic file management
- **Share Functionality**: Share presentations directly from the app

### Authentication

- **Supabase Integration**: Secure email/password authentication
- **Session Management**: Persistent login across app restarts

##  Tech Stack

### Frontend

- **Framework**: Flutter 3.9.2
- **Language**: Dart
- **State Management**: flutter_bloc (BLoC pattern)
- **UI Components**: Material Design 3

### Backend & Services

- **Authentication**: Supabase
- **API**: MagicSlides API (GPT-4 powered)
- **Storage**: SharedPreferences (local credentials)

### Key Dependencies

```yaml
# State Management
flutter_bloc: ^8.1.6
equatable: ^2.0.5

# Backend & Auth
supabase_flutter: ^2.8.0

# Networking
dio: ^5.4.0
http: ^1.2.0

# UI & Design
google_fonts: ^6.1.0
flutter_animate: ^4.5.0

# PDF & File Handling
syncfusion_flutter_pdfviewer: ^27.1.58
path_provider: ^2.1.4
permission_handler: ^11.3.1
open_file: ^3.5.7
share_plus: ^10.0.2

# Utilities
shared_preferences: ^2.2.2
url_launcher: ^6.2.3
flutter_dotenv: ^5.1.0
```

##  Architecture

The app follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/
│   ├── constants/        # App-wide constants
│   ├── exceptions/       # Custom exceptions
│   ├── models/          # Shared models
│   ├── network/         # API client configuration
│   ├── storage/         # Local storage services
│   ├── theme/           # App theming (colors, styles)
│   ├── utils/           # Utility functions
│   └── widgets/         # Reusable widgets
│
├── features/
│   ├── auth/
│   │   ├── data/        # Data sources, repositories
│   │   └── presentation/ # BLoC, pages, widgets
│   │
│   ├── home/
│   │   ├── data/        # API models, data sources
│   │   └── presentation/ # Generation BLoC, UI
│   │
│   └── preview/
│       └── presentation/ # Preview page, download logic
│
└── main.dart            # App entry point
```

### Design Patterns

- **BLoC Pattern**: For state management
- **Repository Pattern**: For data layer abstraction
- **Dependency Injection**: Using BlocProvider

##  Database

- **Supabase (PostgreSQL)**: User authentication and session management
- **SharedPreferences**: Local storage for:
  - User credentials (email, access ID)
  - App preferences

##  How to Run

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Android Studio / VS Code
- Android device or emulator

### Setup Steps

1. **Clone the repository**

   ```bash
   git clone https://github.com/Srinath0324/PPT-generator-app.git
   cd PPT-generator-app
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Configure environment variables**

   Create a `.env` file in the root directory:

   ```env
   SUPABASE_URL=your_supabase_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   MAGICSLIDES_ACCESS_ID=your_magicslides_access_id
   MAGICSLIDES_EMAIL=your_magicslides_email
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Build APK

```bash
flutter build apk --release
```

##  Known Issues

### 1. **MagicSlides API Credentials**

- **Issue**: Default credentials may have insufficient credits
- **Solution**: Users can enter their own credentials via Settings
- **How to get credentials**:
  1. Visit [magicslides.app](https://www.magicslides.app/)
  2. Login or create an account
  3. Go to Dashboard → Settings
  4. Copy your Email and Access ID

### 2. **PPTX File Viewing**

- **Issue**: API returns `.pptx` files, which require external apps to view
- **Current Behavior**:
  - PDF previews work natively in-app
  - PPTX files show a placeholder and require external apps (MS PowerPoint, Google Slides, etc.)
- **Workaround**: Download the file and open with your preferred presentation app

### 3. **Android Permissions**

- **Issue**: Storage permissions required for downloads
- **Solution**: App requests permissions at runtime

##  Design

The app features a modern, clean design :

- **Color Scheme**: Deep navy blue (#0F1729), vibrant blue (#2563EB), pink accents (#EC4899)
- **Typography**: Google Fonts (Inter)
- **Components**: Card-based layouts with soft shadows and rounded corners
- **Animations**: Smooth transitions using flutter_animate


## Acknowledgments

- [MagicSlides API](https://www.magicslides.app/docs-api) for AI-powered presentation generation
- [Supabase](https://supabase.com/) for authentication services

## Developer

**Srinath**

- Email: [srinathm101@gmail.com](mailto:srinathm101@gmail.com)
- linkedIn: [LinkedIn](http://www.linkedin.com/in/srinath-m-5ab6822aa)

