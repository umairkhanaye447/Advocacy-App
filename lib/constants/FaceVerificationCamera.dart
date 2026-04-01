import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/DocumentsVerifications/SelectDateSCreen.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceVerificationCamera extends StatefulWidget {
  final Function(File) onFaceCaptured;

  const FaceVerificationCamera({super.key, required this.onFaceCaptured});

  @override
  State<FaceVerificationCamera> createState() => _FaceVerificationCameraState();
}

class _FaceVerificationCameraState extends State<FaceVerificationCamera> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _isFaceDetected = false;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableLandmarks: true,
      enableTracking: true,
      minFaceSize: 0.15,
    ),
  );
  List<Face> _faces = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startImageStream();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing camera: $e')),
        );
      }
    }
  }

  void _startImageStream() {
    if (!_isInitialized || _controller == null) return;

    _controller!.startImageStream((CameraImage image) {
      _processImage(image);
    });
  }

  Future<void> _processImage(CameraImage image) async {
    if (_isCapturing) return;

    final inputImage = InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.yuv420,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );

    try {
      final faces = await _faceDetector.processImage(inputImage);
      if (mounted) {
        setState(() {
          _faces = faces;
          _isFaceDetected = faces.isNotEmpty;
        });
      }
    } catch (e) {
      print('Error processing image: $e');
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isCapturing ||
        !_isFaceDetected) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      final image = await _controller!.takePicture();
      if (mounted) {
        widget.onFaceCaptured(File(image.path));
        Get.back();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error taking picture: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.stopImageStream();
    _controller?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: Column(
        children: <Widget>[
          // Top yellow header
          Container(
            color: colorConstants.buttonColor,
            padding: const EdgeInsets.only(top: 50.0, bottom: 20.0),
            child: Center(
              child: Column(
                children: <Widget>[
                  const Text(
                    'Face Verification',
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    _isFaceDetected
                        ? 'Face detected! Hold still and tap the camera button'
                        : 'Position your face within the circle and look straight at the camera',
                    style: const TextStyle(fontSize: 16.0, color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Camera preview area with face circle overlay
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey, width: 2.0),
                    ),
                    child:
                        _isInitialized
                            ? CameraPreview(_controller!)
                            : const Center(child: CircularProgressIndicator()),
                  ),
                ),
                // Face circle overlay
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isFaceDetected ? Colors.green : Colors.white,
                        width: 3.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom yellow footer with camera button
          Container(
            color: Colors.yellow[700],
            padding: const EdgeInsets.only(top: 20.0, bottom: 40.0),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Get.to(() => const DateTimeSelectionScreen());
                },
                child: Container(
                  width: 60.0,
                  height: 60.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4.0),
                    color:
                        _isCapturing || !_isFaceDetected
                            ? Colors.grey
                            : Colors.transparent,
                  ),
                  child:
                      _isCapturing
                          ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          )
                          : const Icon(
                            Icons.camera,
                            color: Colors.white,
                            size: 30,
                          ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
