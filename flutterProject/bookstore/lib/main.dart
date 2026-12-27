import 'package:bookstore/providers/book_provider.dart';
import 'package:bookstore/providers/cart_provider.dart';
import 'package:bookstore/providers/order_provider.dart';
import 'package:bookstore/providers/review_provider.dart';
import 'package:bookstore/providers/splash_provider.dart';
import 'package:bookstore/providers/wishlist_provider.dart';
import 'package:bookstore/screens/splash_screen.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kIsWeb) {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  }

  // 1. Fetch saved theme preference before app loads
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;

  runApp(MyApp(key: MyApp.appKey, initialDarkMode: isDarkMode));
}

class MyApp extends StatefulWidget {
  final bool initialDarkMode;

  const MyApp({super.key, required this.initialDarkMode});

  static final GlobalKey<_MyAppState> appKey = GlobalKey<_MyAppState>();

  static void toggleTheme() => appKey.currentState?._toggle();

  // ADD THIS METHOD TO RESET THE THEME FOR GUESTS
  static void resetToLightTheme() => appKey.currentState?._resetToLight();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _mode;

  @override
  void initState() {
    super.initState();
    // 2. Initialize state with stored setting
    _mode = widget.initialDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  // 3. Toggle and save choice locally
  Future<void> _toggle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_mode == ThemeMode.light) {
        _mode = ThemeMode.dark;
        prefs.setBool('isDarkMode', true);
      } else {
        _mode = ThemeMode.light;
        prefs.setBool('isDarkMode', false);
      }
    });
  }

  // METHOD TO CLEAR PREFS AND FORCE LIGHT MODE
  Future<void> _resetToLight() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isDarkMode'); // Clear stored dark mode preference
    setState(() {
      _mode = ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SplashProvider()),
        ChangeNotifierProvider(create: (context) => BookProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => OrderProvider()),
        ChangeNotifierProvider(create: (context) => WishlistProvider()),
        ChangeNotifierProvider(create: (context) => ReviewProvider()),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: _mode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
