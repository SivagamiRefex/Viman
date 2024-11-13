import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class CameraFunction extends StatefulWidget {
  final Function(Uint8List?) onImageCaptured;

  const CameraFunction({Key? key, required this.onImageCaptured}) : super(key: key);

  @override
  _CameraFunctionState createState() => _CameraFunctionState();
}

class _CameraFunctionState extends State<CameraFunction> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isCameraOpen = false;
  bool _isLoading = false;
  Uint8List? _imageBytes;
  Orientation? _currentOrientation;

  Future<void> _initializeCamera() async {
    setState(() => _isLoading = true);

    try {
      _cameras = await availableCameras();
      if (_cameras?.isEmpty ?? true) return;

      final frontCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();
      if (mounted) {
        _updateCameraOrientation();
        setState(() => _isCameraOpen = true);
      }
    } catch (e) {
      print('Error initializing camera: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateCameraOrientation() async {
    final orientation = MediaQuery.of(context).orientation;
    if (_controller != null && _controller!.value.isInitialized) {
      DeviceOrientation deviceOrientation = orientation == Orientation.portrait
          ? DeviceOrientation.portraitUp
          : DeviceOrientation.portraitUp;

      await _controller!.lockCaptureOrientation(deviceOrientation);
      setState(() {
        _currentOrientation = orientation;
      });
    }
  }

  Future<void> _takePicture() async {
    if (_controller?.value.isInitialized ?? false) {
      try {
        final XFile picture = await _controller!.takePicture();
        final capturedImage = img.decodeImage(await picture.readAsBytes())!;

        int rotationAngle = _currentOrientation == Orientation.portrait ? 0 : 90;
        final rotatedImage = img.copyRotate(capturedImage, angle: rotationAngle);

        setState(() {
          _imageBytes = Uint8List.fromList(img.encodeJpg(rotatedImage));
          _isCameraOpen = false;
        });
        widget.onImageCaptured(_imageBytes);
      } catch (e) {
        print('Error taking picture: $e');
      } finally {
        await _controller?.dispose();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCameraOrientation();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    _updateCameraOrientation();
  }

@override
Widget build(BuildContext context) {
  final double imageSizeInPixels = 2.5 * MediaQuery.of(context).devicePixelRatio * 96;

  return Scaffold(
    body: Center(
      child: Column(
        children: [
          if (_isCameraOpen)
            Expanded(
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: CameraPreview(_controller!),
              ),
            )
          else if (_imageBytes != null)
            LayoutBuilder(
              builder: (context, constraints) {
                bool isTablet = constraints.maxWidth > 600;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Image.memory(
                        _imageBytes!,
                        width: imageSizeInPixels,
                        height: imageSizeInPixels,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _imageBytes = null;
                              _initializeCamera();
                            });
                          },
                          child: const Row(
                            children: [
                              Icon(Icons.refresh),
                              SizedBox(width: 5),
                              Text('Retake Photo'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_forward),
                              SizedBox(width: 8),
                              Text('Proceed'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
          if (_isLoading) const CircularProgressIndicator(),
          if (_isCameraOpen)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: FloatingActionButton(
                onPressed: _takePicture,
                child: const Icon(Icons.camera_alt),
              ),
            ),
        ],
      ),
    ),
  );
}

}
