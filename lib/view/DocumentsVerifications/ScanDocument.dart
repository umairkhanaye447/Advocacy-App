import 'package:advocacy/constants/Camera_preview.dart';
import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/DocumentsVerifications/DocumentUploadScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

class ScanDocumentScreen extends StatefulWidget {
  const ScanDocumentScreen({super.key});

  @override
  State<ScanDocumentScreen> createState() => _ScanDocumentScreenState();
}

class _ScanDocumentScreenState extends State<ScanDocumentScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
          },
        ),
        title: const Text('Document Upload & Verification'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stage indicator
            const Text(
              'Stage 3/4',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            // Progress bar
            LinearProgressIndicator(
              minHeight: 7,
              value: 0.75,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                colorConstants.buttonColor,
              ),
            ),
            const SizedBox(height: 24),
            // Scan documents title
            const Text(
              'Scan Documents',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Scan instructions
            const Text(
              'Please scan both the front and back sides of your document before uploading.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            // Document icon
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: colorConstants.backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insert_drive_file,
                  size: 60,
                  color: colorConstants.buttonColor,
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Flat surface instruction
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
                        'Flat Surface',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Place the document on a flat, well-lit surface to avoid shadows or glare.',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Good lighting instruction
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Please take a photo in a bright place and make sure the entire document is fully visible and aligned within the frame for accurate scanning.',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Next button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await Get.to(
                      () => CameraPreviewScreen(
                        documentType: Get.arguments ?? '',
                        onDocumentCaptured: (file) {
                          // Navigate directly to DocumentUploadScreen with the image
                          Get.off(
                            () => DocumentUploadScreen(
                              documentType: Get.arguments ?? '',
                              imagePath: file.path,
                              isBahrainResident:
                                  Get.arguments['isBahrainResident'] ?? false,
                            ),
                          );
                        },
                      ),
                    );
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Error capturing image. Please try again.',
                          ),
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorConstants.buttonColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 18,
                    color: colorConstants.textColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
