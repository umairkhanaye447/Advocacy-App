import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  List<String> otpCodes = List.filled(4, '');
  final List<FocusNode> focusNodes = List.generate(4, (index) => FocusNode());
  final List<TextEditingController> controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final _authController = Get.find<AuthController>();

  @override
  void dispose() {
    for (var node in focusNodes) {
      node.dispose();
    }
    for (var controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'OTP Verification',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Enter 4 Digit Code',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Obx(
              () => Text(
                'Enter the OTP sent to ${_authController.otpEmail.value}',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                4,
                (index) => buildOTPTextField(index, context),
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // Resend OTP logic here
                  _authController.sendOTP(_authController.otpEmail.value);
                },
                child: Text(
                  'Didn\'t receive the OTP? Resend OTP',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ),
            const Spacer(),
            Obx(
              () => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorConstants.buttonColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onPressed:
                      _authController.isLoading.value
                          ? null
                          : () {
                            final otp = otpCodes.join();
                            if (otp.length != 4) {
                              Get.snackbar(
                                'Error',
                                'Please enter the complete OTP',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }
                            _authController.verifyOTP(
                              _authController.otpEmail.value,
                              otp,
                            );
                          },
                  child:
                      _authController.isLoading.value
                          ? const CircularProgressIndicator()
                          : const Text(
                            'Verify',
                            style: TextStyle(fontSize: 18, color: Colors.black),
                          ),
                ),
              ),
            ),
            if (_authController.error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  _authController.error.value,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildOTPTextField(int index, BuildContext context) {
    return Container(
      width: 60,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 15,
            child: Container(width: 30, height: 2, color: Colors.grey[400]),
          ),
          TextField(
            controller: controllers[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              border: InputBorder.none,
              counterText: '',
              contentPadding: EdgeInsets.only(bottom: 20),
            ),
            focusNode: focusNodes[index],
            onChanged: (value) {
              otpCodes[index] = value;
              if (value.isNotEmpty) {
                if (index < 3) {
                  FocusScope.of(context).requestFocus(focusNodes[index + 1]);
                } else {
                  FocusScope.of(context).unfocus();
                }
              } else if (index > 0) {
                FocusScope.of(context).requestFocus(focusNodes[index - 1]);
              }
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
}
