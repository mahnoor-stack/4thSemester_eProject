import 'package:bookstore/firebase/auth_session.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookstore/providers/splash_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SplashProvider>(context, listen: false);

      // Start logo animation      
      provider.triggerAnimations();

      // Start navigation timer
      provider.redirectToHome(() {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AuthSession()),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // --- LOGO ANIMATION LAYER (Targeted Consumer Rebuild) ---
            Consumer<SplashProvider>(
              builder: (context, provider, child) {
                return AnimatedScale(                  
                  scale: provider.scale,
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutBack,
                  child: AnimatedOpacity(
                    opacity: provider.opacity,
                    duration: const Duration(milliseconds: 1000),
                    child:
                        child, // Uses static child so Image widget is not recreated
                  ),
                );
              },
              child: Container(
                height: 180,
                width: 180,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/logo3.png"),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // --- BOTTOM BRANDING / LOADER LAYER (Static - Doesn't Rebuild) ---
            Positioned(
              bottom: 60,
              child: Column(
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text("BOOK STORE", style: AppTextStyles.splashBrand(context)),
                  Text(
                    "Discover • Read • Inspire",
                    style: AppTextStyles.splashTagline(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
