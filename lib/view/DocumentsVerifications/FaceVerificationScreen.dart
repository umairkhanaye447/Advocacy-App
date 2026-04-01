import 'package:advocacy/constants/FaceVerificationCamera.dart';
import 'package:advocacy/constants/Styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

class FaceVerificationScreen extends StatefulWidget {
  const FaceVerificationScreen({super.key});

  @override
  State<FaceVerificationScreen> createState() => _FaceVerificationScreenState();
}

class _FaceVerificationScreenState extends State<FaceVerificationScreen> {
  File? _faceImage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.grey),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Face Upload & Verification',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // Stage Indicator
            const Text(
              'Stage 3/4',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 0.75,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                colorConstants.buttonColor,
              ),
            ),
            const SizedBox(height: 32),
            // Face Verification Section
            const Text(
              'Face Verification',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'We use face verification to compare your selfie with the passport file you uploaded for security and identity verification.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            // Face Circle with captured image or placeholder
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey, width: 1),
                ),
                child:
                    _faceImage != null
                        ? ClipOval(
                          child: Image.file(_faceImage!, fit: BoxFit.cover),
                        )
                        : const Center(
                          child: Icon(
                            Icons.person_outline,
                            size: 100,
                            color: colorConstants.buttonColor,
                          ),
                        ),
              ),
            ),
            const SizedBox(height: 32),
            // Good Lighting Tip
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: colorConstants.buttonColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Good Lighting',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Please take a selfie in a bright place for clear and accurate face verification.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Complete the Circle Tip
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: colorConstants.buttonColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Complete the Circle',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Please look straight at the camera and slowly move your head until the circle is complete.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Open Camera Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.to(
                    () => FaceVerificationCamera(
                      onFaceCaptured: (File image) {
                        setState(() {
                          _faceImage = image;
                        });
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorConstants.buttonColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: Text(
                  _faceImage != null ? 'Retake Photo' : 'Open Camera',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
