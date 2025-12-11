import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart' as auth;
import 'features/auth/presentation/pages/login_page.dart';
import 'features/home/data/datasources/magicslides_api_datasource.dart';
import 'features/home/presentation/bloc/generation_bloc.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: '.env');
  
  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  
  // Set app constants from environment
  AppConstants.supabaseUrl = dotenv.env['SUPABASE_URL']!;
  AppConstants.supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY']!;
  AppConstants.magicSlidesAccessId = dotenv.env['MAGICSLIDES_ACCESS_ID']!;
  AppConstants.magicSlidesEmail = dotenv.env['MAGICSLIDES_EMAIL']!;
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => auth.AuthBloc(
            AuthRemoteDataSource(Supabase.instance.client),
          )..add(auth.AuthCheckRequested()),
        ),
        BlocProvider(
          create: (context) => GenerationBloc(
            MagicSlidesApiDataSource(ApiClient()),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'MagicSlides',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BlocBuilder<auth.AuthBloc, auth.AuthState>(
          builder: (context, state) {
            if (state is auth.AuthLoading || state is auth.AuthInitial) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            } else if (state is auth.AuthAuthenticated) {
              return const HomePage();
            } else {
              return const LoginPage();
            }
          },
        ),
      ),
    );
  }
}
