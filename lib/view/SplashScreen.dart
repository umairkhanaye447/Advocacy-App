import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:advocacy/data/services/token_service.dart';
import 'package:advocacy/view/MainScreens/BottomNavBar/BottomNavBarScreen.dart';
import 'package:advocacy/view/Auth/RoleScreen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    _checkLogin();
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }

  void _checkLogin() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final token = TokenService().getToken();
    if (token != null) {
      Get.offAll(() => BottomNavBar());
    } else {
      Get.offAll(() => ChooseRoleScreen());
    }
  }
}
