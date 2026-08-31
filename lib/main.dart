import 'package:flutter/foundation.dart'; // Add this for kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'admin/admin_dashboard.dart';
import 'models/user_profile.dart';
import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'services/database_service.dart';
import 'screens/login_option_screen.dart';
import 'screens/mobile_auth_screen.dart';
import 'screens/main_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/photo_upload_screen.dart';
import 'screens/google_otp_screen.dart';
import 'models/user_model.dart';
import 'models/enums.dart';
import 'providers/user_provider.dart';
import 'providers/task_provider.dart';
import 'controllers/training_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey:
              "AIzaSyD51NYuiUeY78bqAauq5fzTkjlHFYRFGAo", // Extracted from your json
          appId: "1:279755588297:web:XXXXX", // YOU NEED TO REPLACE THIS
          messagingSenderId: "279755588297",
          projectId: "assign-a7eb5",
          storageBucket: "assign-a7eb5.firebasestorage.app",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
    // Start keep-alive ping
    ApiService().keepApiAlive();
  } catch (e) {
    debugPrint("Initialization error: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<DatabaseService>(create: (_) => DatabaseService()),
        ChangeNotifierProvider(create: (context) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => TrainingController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ailocity',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto', // Ideally Poppins or Inter if added to pubspec
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF97316),
          brightness: Brightness.light,
          primary: const Color(0xFFF97316),
          onPrimary: Colors.white,
          secondary: const Color(0xFFFB923C),
          surface: Colors.white,
          background: const Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.black, size: 18),
          titleTextStyle: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF97316),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 15,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFF97316), width: 1.2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
        ),
      ),
      home: //const AdminDashboard(),
      const SplashScreen(nextScreen: AuthWrapper()),
       );

  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final dbService = Provider.of<DatabaseService>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return StreamBuilder(
      stream: authService.userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginOptionScreen();
        }

        // New Logic: If logged in via Google, force OTP verification once per session
        bool isGoogleUser = user.providerData.any(
          (p) => p.providerId == 'google.com',
        );
        if (isGoogleUser && !userProvider.isSessionVerified) {
          return const GoogleOtpScreen();
        }

        return StreamBuilder<UserProfile?>(
          stream: dbService.streamUserProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = profileSnapshot.data;

            if (profile != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final userProvider = Provider.of<UserProvider>(
                  context,
                  listen: false,
                );
                if (userProvider.user?.name != profile.name ||
                    userProvider.user?.id != profile.uid ||
                    userProvider.user?.photoUrl != profile.photoUrl) {
                  userProvider.updateFromProfile(
                    profile.uid,
                    profile.name,
                    profile.isKycVerified,
                    profile.photoUrl,
                  );
                }
              });
            }

            // Sequential Flow:
            // 1. If no profile exists yet in Firestore (no phone number linked)
            if (profile == null) {
              return MobileAuthScreen();
            }

            // 2. If phone exists but name/details are missing
            if (profile.name == null) {
              return ProfileSetupScreen();
            }

            // 3. New Screen: Photo Upload
            if (profile.photoUrl == null) {
              return const PhotoUploadScreen();
            }

            // 4. Everything is complete
            return const MainScreen();
          },
        );
      },
    );
  }
}
