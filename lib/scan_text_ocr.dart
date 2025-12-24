import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ScanTextOCR extends StatefulWidget {
  final Function(String) onTextScanned;
  const ScanTextOCR({super.key, required this.onTextScanned});

  @override
  State<ScanTextOCR> createState() => _ScanTextOCRState();
}

class _ScanTextOCRState extends State<ScanTextOCR> {
  late final TextRecognizer _textRecognizer;
  bool _isProcessing = false;
  CameraController? _controller;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    // Try to find the back camera, otherwise use the first available
    final camera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      camera,
      ResolutionPreset.high, // Changed from medium to high for better OCR
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      // Set focus mode to auto to help with text clarity
      // Note: FocusMode.continuousPicture is not available in camera 0.11.0, using auto instead
      await _controller!.setFocusMode(FocusMode.auto); 
    } catch (e) {
      debugPrint("Camera initialization error: $e");
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _scanText() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // 1. Take the picture
      final image = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);
      
      // 2. Process the image
      final recognizedText = await _textRecognizer.processImage(inputImage);

      debugPrint("OCR RAW TEXT: ${recognizedText.text}");

      if (!mounted) return;

      if (recognizedText.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No text detected. Try moving closer or improving lighting.")),
        );
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      // 3. Return the result
      final text = recognizedText.text;
      widget.onTextScanned(text);
      Navigator.pop(context);
      
    } catch (e) {
      debugPrint("Error scanning text: $e");
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Scan Text",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          // CAMERA PREVIEW WITH FRAME
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CameraPreview(_controller!),
              ),
            ),
          ),

          // INSTRUCTIONS
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: const [
                Text(
                  "Align text inside the frame",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                SizedBox(height: 4),
                Text(
                  "Tap capture to scan text",
                  style: TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),

      // ACTION BUTTON
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: BoxDecoration(
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: _isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.camera_alt),
              label: Text(
                _isProcessing ? "Processing..." : "Capture Text",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: _isProcessing ? null : _scanText,
            ),
          ),
        ),
      ),
    );
  }
}
