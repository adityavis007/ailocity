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
import 'models/user_model.dart';
import 'models/enums.dart';
import 'providers/user_provider.dart';
import 'providers/task_provider.dart';
import 'controllers/training_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Providers early
  final userProvider = UserProvider();
  await userProvider.init();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey:
              "AIzaSyD51NYuiUeY78bqAauq5fzTkjlHFYRFGAo",
          appId: "1:279755588297:web:XXXXX", 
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
        ChangeNotifierProvider.value(value: userProvider),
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
        fontFamily: 'Manrope',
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
          // Fix: Avoid calling setSessionVerified(false) on every null snapshot
          // Only do it once if we are truly logged out.
          return const LoginOptionScreen();
        }

        // 1. Check if it's a Google User
        bool isGoogleUser = user.providerData.any((p) => p.providerId == 'google.com') || 
                           (user.email != null && user.email!.endsWith('@gmail.com'));

        // 2. If Google User and session not verified (fresh login), show OTP Screen
        if (isGoogleUser && !userProvider.isSessionVerified) {
          return MobileAuthScreen(isGoogleFlow: true, googleEmail: user.email);
        }

        return StreamBuilder<UserProfile?>(
          stream: dbService.streamUserProfile(user.uid).timeout(
            const Duration(seconds: 15),
            onTimeout: (sink) {
              debugPrint("Profile stream timeout for ${user.uid}");
              sink.add(null);
            },
          ),
          builder: (context, profileSnapshot) {
            // 1. If we already know the profile is complete from SharedPreferences, 
            // go straight to MainScreen to avoid flicker/redirection during stream gaps.
            if (userProvider.isProfileComplete && userProvider.isSessionVerified) {
              return const MainScreen();
            }

            // 2. If still loading initial profile data, show a centered spinner
            if (profileSnapshot.connectionState == ConnectionState.waiting && !profileSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator(color: Color(0xFFFF6A00))),
              );
            }

            final profile = profileSnapshot.data;

            // 3. Sequential Flow:
            // A. If profile doesn't exist yet
            if (profile == null) {
              if (userProvider.isSessionVerified) {
                return const ProfileSetupScreen();
              }
              return MobileAuthScreen(isGoogleFlow: isGoogleUser, googleEmail: user.email);
            }

            // B. If profile exists, sync it to Provider
            bool isDataComplete = profile.name != null && 
                                 profile.name!.isNotEmpty && 
                                 profile.name != "User" &&
                                 profile.photoUrl != null && 
                                 profile.photoUrl!.isNotEmpty;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              // Update completion flag if data is complete
              if (isDataComplete && !userProvider.isProfileComplete) {
                userProvider.setProfileComplete(true);
              }

              if (userProvider.user?.id != profile.uid || 
                  userProvider.user?.name != profile.name ||
                  userProvider.user?.photoUrl != profile.photoUrl ||
                  userProvider.user?.walletBalance != profile.walletBalance) {
                userProvider.updateFromProfile(
                  profile.uid,
                  profile.name,
                  profile.isKycVerified,
                  profile.photoUrl,
                  profile.walletBalance,
                  profile.pendingCredits,
                  profile.totalEarned,
                );
              }
            });

            // C. Redirect to setup if data is missing
            if (!isDataComplete) {
              if (profile.name == null || profile.name!.isEmpty || profile.name == "User") {
                return const ProfileSetupScreen();
              }
              if (profile.photoUrl == null || profile.photoUrl!.isEmpty) {
                return const PhotoUploadScreen();
              }
            }

            // D. Everything is complete
            return const MainScreen();
          },
        );
      },
    );
  }
}
