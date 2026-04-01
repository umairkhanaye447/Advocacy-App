import 'package:advocacy/constants/Camera_preview.dart';
import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/DocumentsVerifications/FaceVerificationScreen.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class DocumentUploadScreen extends StatefulWidget {
  final String? documentType;
  final String? imagePath;
  final bool isBahrainResident;

  const DocumentUploadScreen({
    super.key,
    this.documentType,
    this.imagePath,
    required this.isBahrainResident,
  });

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  File? _cprFrontImage;
  File? _cprBackImage;
  File? _cprReaderFile;
  File? _passportImage;
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // Set the image if it was passed
    if (widget.imagePath != null && widget.documentType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          switch (widget.documentType) {
            case 'cprFront':
              _cprFrontImage = File(widget.imagePath!);
              break;
            case 'cprBack':
              _cprBackImage = File(widget.imagePath!);
              break;
            case 'passport':
              _passportImage = File(widget.imagePath!);
              break;
          }
        });
      });
    }
  }

  bool get _isUploadButtonEnabled {
    if (widget.isBahrainResident) {
      return _cprFrontImage != null && _passportImage != null;
    } else {
      return _cprFrontImage != null &&
          _cprBackImage != null &&
          _passportImage != null;
    }
  }

  Future<void> _handleUpload() async {
    if (!_isUploadButtonEnabled) return;

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('Starting document upload...');

      // Validate file sizes
      if (_cprFrontImage != null &&
          _cprFrontImage!.lengthSync() > 10 * 1024 * 1024) {
        throw Exception('CPR Front image size should be less than 10MB');
      }
      if (!widget.isBahrainResident &&
          _cprBackImage != null &&
          _cprBackImage!.lengthSync() > 10 * 1024 * 1024) {
        throw Exception('CPR Back image size should be less than 10MB');
      }
      if (_passportImage != null &&
          _passportImage!.lengthSync() > 10 * 1024 * 1024) {
        throw Exception('Passport image size should be less than 10MB');
      }
      if (_cprReaderFile != null &&
          _cprReaderFile!.lengthSync() > 10 * 1024 * 1024) {
        throw Exception('CPR Reader file size should be less than 10MB');
      }

      Map<String, dynamic> response;
      if (widget.isBahrainResident) {
        response = await _apiService.uploadDocuments(
          cprFrontSide: _cprFrontImage!,
          cprBackSide: null,
          cprReader: _cprReaderFile,
          passport: _passportImage!,
        );
      } else {
        if (_cprBackImage == null) {
          throw Exception(
            'CPR Back image is required for non-Bahrain residents',
          );
        }
        response = await _apiService.uploadDocuments(
          cprFrontSide: _cprFrontImage!,
          cprBackSide: _cprBackImage,
          cprReader: _cprReaderFile,
          passport: _passportImage!,
        );
      }

      debugPrint('Upload response: $response');

      if (response['status'] == 'success') {
        Get.snackbar(
          'Success',
          'Documents uploaded successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.to(() => const FaceVerificationScreen());
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to upload documents',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      debugPrint('Error in _handleUpload: $e');
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Document Upload & Verification',
          style: TextStyle(fontFamily: 'SP Pro'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Stage 2/4',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                minHeight: 7,
                value: 0.5,
                backgroundColor: Colors.grey[300],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  colorConstants.buttonColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Upload Documents',
                style: TextStyle(
                  fontFamily: 'SP Pro',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'To proceed, please upload these following documents. Your files are protected with end-to-end encryption to ensure complete privacy and security!',
                style: TextStyle(
                  fontFamily: 'SP Pro',
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),

              // CPR Front Side
              _buildDocumentSection(
                title: 'CPR (Front Side)',
                currentFile: _cprFrontImage,
                defaultText: 'Scan CPR',
                onPressed: () => _showScanInstructions('cprFront'),
              ),
              const SizedBox(height: 16),

              // CPR Back Side - Only show if not Bahrain resident
              if (!widget.isBahrainResident) ...[
                _buildDocumentSection(
                  title: 'CPR (Back Side)',
                  currentFile: _cprBackImage,
                  defaultText: 'Scan CPR',
                  onPressed: () => _showScanInstructions('cprBack'),
                ),
                const SizedBox(height: 16),
              ],

              // CPR Reader
              _buildDocumentSection(
                title: 'CPR Reader',
                currentFile: _cprReaderFile,
                defaultText: 'Choose File',
                subText: 'JPEG, PNG, PDF, up to 10 MB',
                onPressed: () => _handleFileSelection('cprReader'),
              ),
              const SizedBox(height: 16),

              // Passport
              _buildDocumentSection(
                title: 'Passport',
                currentFile: _passportImage,
                defaultText: 'Scan Passport',
                onPressed: () => _showScanInstructions('passport'),
              ),
              const SizedBox(height: 32),

              // Upload Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _isUploadButtonEnabled && !_isLoading
                          ? _handleUpload
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isUploadButtonEnabled
                            ? colorConstants.buttonColor
                            : Colors.grey[300],
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(fontFamily: 'SP Pro'),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:
                      _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Upload'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentSection({
    required String title,
    required String defaultText,
    File? currentFile,
    String? subText,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'SP Pro',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subText != null) ...[
          const SizedBox(height: 4),
          Text(
            subText,
            style: TextStyle(
              fontFamily: 'SP Pro',
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (currentFile != null)
                  Image.file(
                    currentFile,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) => const Icon(
                          Icons.insert_drive_file,
                          size: 40,
                          color: Colors.grey,
                        ),
                  )
                else
                  const Icon(
                    Icons.insert_drive_file,
                    size: 40,
                    color: Colors.grey,
                  ),
                const SizedBox(height: 8),
                Text(
                  currentFile != null ? 'Change Document' : defaultText,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _handleFileSelection(String type) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          switch (type) {
            case 'cprReader':
              _cprReaderFile = File(pickedFile.path);
              break;
          }
        });
      }
    } on PlatformException catch (e) {
      if (e.code == 'already_active') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please close the current image picker first'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error selecting image: ${e.message}'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting image: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _showScanInstructions(String type) async {
    try {
      await Get.to(
        () => CameraPreviewScreen(
          documentType: type,
          onDocumentCaptured: (file) {
            setState(() {
              switch (type) {
                case 'cprFront':
                  _cprFrontImage = file;
                  break;
                case 'cprBack':
                  _cprBackImage = file;
                  break;
                case 'passport':
                  _passportImage = file;
                  break;
              }
            });
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error capturing image. Please try again.'),
          ),
        );
      }
    }
  }
}
