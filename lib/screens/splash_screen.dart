import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/screens/auth/complete_your_profile_screen.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/onboarding/language_selection.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Initialize auth first
    await authProvider.initializeAuth();

    print("authProvider.isLoggedIn ${authProvider.isLoggedIn}");
    print(
      "PrefsManager.isOnboardedKey "
      "${PrefsManager().getBool(PrefsManager.isOnboardedKey)}",
    );
    print(
      "PrefsManager().isProfileCompleted() "
      "${PrefsManager().isProfileCompleted()}",
    );

    // Splash duration
    await Future.delayed(const Duration(seconds: 8));

    _navigateNext(authProvider);
  }

  void _navigateNext(AuthProvider authProvider) {
    // Prevent double navigation if Skip is pressed
    if (_isNavigating || !mounted) return;

    _isNavigating = true;
    BookingNavigation.startupFinished(
      goingHome: authProvider.isLoggedIn && PrefsManager().isProfileCompleted(),
    );

    if (authProvider.isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PrefsManager().isProfileCompleted()
              ? HomeScreen()
              : CompleteProfileScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PrefsManager().getBool(PrefsManager.isOnboardedKey)
              ? LoginScreen()
              : LanguageSelectionScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Splash GIF
          SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset('assets/images/splash.gif', fit: BoxFit.cover),
          ),

          // Skip button
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: TextButton(
              onPressed: () {
                final authProvider = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                );

                _navigateNext(authProvider);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black.withOpacity(0.45),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Skip',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
