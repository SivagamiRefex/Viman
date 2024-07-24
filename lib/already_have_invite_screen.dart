import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'nda_form_for_scheduled_visitor.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';






class AlreadyHaveInviteScreen extends StatefulWidget {
  final Map<String, dynamic> visitorData;
  final String token;


  AlreadyHaveInviteScreen({required this.visitorData, required this.token});


  @override
  _AlreadyHaveInviteScreenState createState() => _AlreadyHaveInviteScreenState();
}


class _AlreadyHaveInviteScreenState extends State<AlreadyHaveInviteScreen> {
  CameraController? _controller;
  Uint8List? _imageBytes;
  String? _selectedIdProof;
  TextEditingController _otherIdProofController = TextEditingController();
  TextEditingController _idProofNumberController = TextEditingController();
  bool _isFormValid = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showInstructions();
    });
  }


  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );


      _controller = CameraController(frontCamera, ResolutionPreset.high);
      await _controller!.initialize();
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }


  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized) {
      print('Camera is not initialized.');
      return;
    }


    try {
      final XFile picture = await _controller!.takePicture();
      final imageBytes = await picture.readAsBytes();
      setState(() {
        _imageBytes = imageBytes;
      });
      Navigator.pop(context); // Close the camera screen
    } catch (e) {
      print('Error occurred while taking picture: $e');
    }
  }


  void _validateForm() {
    setState(() {
      _isFormValid = _imageBytes != null &&
          _selectedIdProof != null &&
          (_selectedIdProof != 'Other' || _otherIdProofController.text.isNotEmpty) &&
          _idProofNumberController.text.isNotEmpty;
    });
  }


  void _showInstructions() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Please take a picture and fill in the required details.'),
      ),
    );
  }


  void _openCameraScreen() async {
  // Ensure previous camera controller is disposed of
  if (_controller != null) {
    await _controller!.dispose();
    _controller = null;
  }


  // Initialize the camera
  await _initializeCamera();


  if (_controller != null) {
    // Navigate to the CameraScreen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          controller: _controller!,
          onPictureTaken: () async {
            try {
              // Capture the picture
              final XFile picture = await _controller!.takePicture();
              final imageBytes = await picture.readAsBytes();
              setState(() {
                _imageBytes = imageBytes;
              });
            } catch (e) {
              print('Error taking picture: $e');
            }
          },
        ),
      ),
    );


    // Ensure to dispose of the controller after coming back from CameraScreen
    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
    }
  }
}




  Future<void> _updateVisitorDetails() async {
    if (_imageBytes == null || _selectedIdProof == null) {
      print('Missing image or ID proof selection.');
      return;
    }


    final String base64Image = base64Encode(_imageBytes!);
    final String idProofName = _selectedIdProof == 'Other' ? _otherIdProofController.text : _selectedIdProof!;
    final String idProofNumber = _idProofNumberController.text;


    final Map<String, dynamic> data = {
      'photo': base64Image,
      'id_proof_type': idProofName,
      'id_proof_no': idProofNumber,
    };


    final Uri url = Uri.parse('http://192.168.1.100:3001/api/update/visitor/from-sv/${widget.token}');
    print('URL: $url'); // Print the URL to the terminal


    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );


      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Visitor details updated successfully')),
        );
        await _approveVisitor();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update visitor details')),
        );
      }
    } catch (e) {
      print('Error during HTTP request: $e');
    }
  }


  Future<void> _approveVisitor() async {
    final Uri approvalUrl = Uri.parse('http://192.168.1.100:3001/api/scheduled-visitor/${widget.token}');
    final Map<String, dynamic> approvalData = {
      'send_for_approval': 1,
      'is_admin_approved': 1,
      'is_rejected_by_admin': 0,
      'check_in': DateTime.now().toIso8601String(),
    };


    try {
      final response = await http.put(
        approvalUrl,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(approvalData),
      );


      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Visitor approved successfully')),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NDAFormPage(token: widget.token),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to approve visitor')),
        );
      }
    } catch (e) {
      print('Error during HTTP request: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Details'),
        backgroundColor: Color(0xFF6C0BA9),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: _imageBytes != null
                            ? MemoryImage(_imageBytes!)
                            : (widget.visitorData['visitor_photo'] != null
                                ? MemoryImage(base64Decode(widget.visitorData['visitor_photo']))
                                : AssetImage('assets/default_profile.png')) as ImageProvider,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _openCameraScreen,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.camera_alt, color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  widget.visitorData['visitor_name'] ?? 'Not provided',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                Divider(thickness: 2),
                ListTile(
                  title: Text('Email'),
                  subtitle: Text(widget.visitorData['visitor_email'] ?? 'Not provided'),
                ),
                ListTile(
                  title: Text('Phone'),
                  subtitle: Text(widget.visitorData['visitor_phone'] ?? 'Not provided'),
                ),
                ListTile(
                  title: Text('Company'),
                  subtitle: Text(widget.visitorData['visitor_company_name'] ?? 'Not provided'),
                ),
                ListTile(
                  title: Text('Location'),
                  subtitle: Text(widget.visitorData['visitor_company_location'] ?? 'Not provided'),
                ),
                DropdownButtonFormField<String>(
                  value: _selectedIdProof,
                  items: ['Aadhar Card', 'Pan Card', 'Driving Licence', 'Voter ID', 'Other']
                      .map((label) => DropdownMenuItem(
                            child: Text(label),
                            value: label,
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedIdProof = value!;
                      _idProofNumberController.clear();
                      _validateForm();
                    });
                  },
                  decoration: InputDecoration(labelText: 'ID Proof Name'),
                ),
                if (_selectedIdProof == 'Other')
                  TextFormField(
                    controller: _otherIdProofController,
                    decoration: InputDecoration(labelText: 'Specify Other ID Proof'),
                    onChanged: (_) => _validateForm(),
                  ),
                TextFormField(
                  controller: _idProofNumberController,
                  decoration: InputDecoration(labelText: 'ID Proof Number'),
                  onChanged: (_) => _validateForm(),
                  maxLength: _selectedIdProof == 'Aadhar Card'
                      ? 12
                      : _selectedIdProof == 'Pan Card' || _selectedIdProof == 'Voter ID'
                          ? 10
                          : _selectedIdProof == 'Driving Licence'
                              ? 15
                              : null,
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isFormValid ? _updateVisitorDetails : null,
                  child: Text('Update and Approve'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Color(0xFF6C0BA9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  @override
  void dispose() {
    _controller?.dispose();
    _otherIdProofController.dispose();
    _idProofNumberController.dispose();
    super.dispose();
  }
}


class CameraScreen extends StatelessWidget {
  final CameraController controller;
  final Future<void> Function() onPictureTaken;

  CameraScreen({required this.controller, required this.onPictureTaken});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isTablet = false;

          // Check if the app is running on a mobile device
          if (Platform.isAndroid || Platform.isIOS) {
            // Calculate the aspect ratio of the screen to determine if it's a tablet
            double aspectRatio = constraints.maxWidth / constraints.maxHeight;
            isTablet = aspectRatio < 1.5; // Tablets typically have an aspect ratio closer to 1.5 or less
          }

          return Stack(
            children: [
              Container(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: Transform.rotate(
                  // Rotate the camera preview by 180 degrees only for tablet devices
                  angle: isTablet ? 0 : 3.14159,
                  child: CameraPreview(controller),
                ),
              ),
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        // Execute the onPictureTaken callback
                        await onPictureTaken();
                      } catch (e) {
                        print('Error during picture taking: $e');
                      } finally {
                        // Dispose of the camera controller after the picture is taken
                        await controller.dispose();
                        Navigator.pop(context); // Go back to the previous screen
                      }
                    },
                    child: Icon(Icons.camera, size: 30),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: CircleBorder(),
                      padding: EdgeInsets.all(20),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}


