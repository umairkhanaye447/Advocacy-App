import 'package:advocacy/view/MainScreens/BottomNavBar/BottomNavBarScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:advocacy/data/models/user_model.dart';
import 'package:advocacy/view/Auth/Email_verification.dart';
import 'package:advocacy/view/Auth/OTP_verification.dart';
import 'package:advocacy/view/Auth/sign_in.dart';
import 'package:advocacy/data/services/token_service.dart';
import 'package:advocacy/view/DocumentsVerifications/ResidencyCheckScreen.dart';

class AuthController extends GetxController {
  final ApiService _apiService = ApiService();
  final TokenService _tokenService = TokenService();

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString otpEmail = ''.obs;
  final RxBool isLoggedIn = false.obs;
  final RxString userRole = ''.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final token = _tokenService.getToken();
    if (token != null) {
      isLoggedIn.value = true;
      // If we have user data, set the role
      if (user.value?.data != null) {
        userRole.value = user.value!.data!['role'] ?? '';
      }
    }
  }

  Future<void> signUp(String email, String password, String role) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _apiService.signUp(email, password, role);
      user.value = response;
      otpEmail.value = email;

      if (response.isSuccess) {
        Get.snackbar(
          'Success',
          response.message ?? 'Account created successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.to(() => const EmailVerificationScreen());
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to create account',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendOTP(String email) async {
    try {
      isLoading.value = true;
      error.value = '';
      otpEmail.value = email;

      final response = await _apiService.sendOTP(email);

      if (response.isSuccess) {
        Get.snackbar(
          'Success',
          response.message ?? 'OTP sent successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.to(() => const OTPScreen());
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to send OTP',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOTP(String email, String otp) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _apiService.verifyOTP(email, otp);

      if (response.isSuccess) {
        Get.snackbar(
          'Success',
          response.message ?? 'OTP verified successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.offAll(() => const SignInScreen());
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to verify OTP',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _apiService.login(email, password);
      user.value = response;

      if (response.isSuccess) {
        // Save token to shared preferences
        if (response.token != null) {
          await _tokenService.saveToken(response.token!);
          isLoggedIn.value = true;
          // Set the user role from the response
          if (response.data != null) {
            userRole.value = response.data!['role'] ?? '';
          }
        }

        Get.snackbar(
          'Success',
          response.message ?? 'Logged in successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to ResidencyCheckScreen with the role
        Get.offAll(() => BottomNavBar());
      } else {
        Get.snackbar(
          'Error',
          response.message ?? 'Failed to login',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _tokenService.removeToken();
    isLoggedIn.value = false;
    Get.offAll(() => const SignInScreen());
  }
}
