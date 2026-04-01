import 'package:advocacy/translations/app_translations.dart';
import 'package:advocacy/view/Auth/Sign-up_Screen.dart';
import 'package:advocacy/view/Auth/sign_in.dart';
import 'package:advocacy/data/services/token_service.dart';
import 'package:advocacy/view/Auth/RoleScreen.dart';
import 'package:advocacy/view/Auth/splashScreen.dart';
import 'package:advocacy/view/MainScreens/BottomNavBar/BottomNavBarScreen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:advocacy/controllers/language_controller.dart';
import 'package:advocacy/controllers/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await TokenService().init();

  // Initialize language controller
  final languageController = Get.put(LanguageController());
  await languageController.initializeLanguage();

  // Initialize theme controller
  Get.put(ThemeController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final themeController = Get.find<ThemeController>();
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Advocacy',

        // Localization setup
        translations: AppTranslations(),
        locale: Get.find<LanguageController>().currentLocale.value,
        fallbackLocale: const Locale('en', 'US'),
        supportedLocales: const [
          Locale('en', 'US'), // English
          Locale('ar', 'SA'), // Arabic
        ],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],

        // Theme setup
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: themeController.themeMode.value,

        // Initial screen
        home: const InitialScreen(),

        // Named routes
        getPages: [
          GetPage(name: '/role', page: () => ChooseRoleScreen()),
          GetPage(name: '/signin', page: () => const SignInScreen()),
          GetPage(
            name: '/signup',
            page: () => SignUpScreen(role: 'individual'),
          ),
          GetPage(name: '/home', page: () => BottomNavBar()),
        ],

        // RTL/LTR directionality
        builder: (context, child) {
          final isRTL = Get.find<LanguageController>().isRTL.value;
          return Directionality(
            textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          );
        },
      );
    });
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      final hasToken = TokenService().hasToken();
      if (hasToken) {
        Get.offAll(() => BottomNavBar());
      } else {
        Get.offAll(() => SplashScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
