import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart'; // Import camera package

class AlreadyHaveInviteScreen extends StatefulWidget {
  final Map<String, dynamic> visitorData;

  AlreadyHaveInviteScreen({required this.visitorData});

  @override
  _AlreadyHaveInviteScreenState createState() =>
      _AlreadyHaveInviteScreenState();
}

class _AlreadyHaveInviteScreenState extends State<AlreadyHaveInviteScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  Uint8List? _imageBytes;
  TextEditingController _companyNameController = TextEditingController();
  TextEditingController _companyLocationController = TextEditingController();
  TextEditingController _idProofTypeController = TextEditingController();
  TextEditingController _idProofNoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _companyNameController.text = widget.visitorData['company_name'] ?? '';
    _companyLocationController.text =
        widget.visitorData['company_location'] ?? '';
    _idProofTypeController.text = widget.visitorData['id_proof_type'] ?? '';
    _idProofNoController.text = widget.visitorData['id_proof_no'] ?? '';
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _controller = CameraController(cameras[0], ResolutionPreset.high);
      try {
        await _controller!.initialize();
        setState(() {
          _isCameraInitialized = true;
        });
      } catch (e) {
        print('Error initializing camera: $e');
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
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
        _isCameraInitialized = false; // Close the camera after taking picture
      });
    } catch (e) {
      print('Error occurred while taking picture: $e');
    }
  }

  void _handleIdProofTypeChange(String? newValue) {
    setState(() {
      if (newValue == 'Other') {
        _openOtherIdProofTypeInput();
      } else {
        _idProofTypeController.text = newValue ?? '';
      }
    });
  }

  void _openOtherIdProofTypeInput() {
    // Implement logic to handle 'Other' ID proof type input if needed
  }

  void _updateVisitorDetails() {
    // Implement logic to update visitor details using API or local storage
    // For demonstration, just printing updated details here
    print('Updated Company Name: ${_companyNameController.text}');
    print('Updated Company Location: ${_companyLocationController.text}');
    print('Updated ID Proof Type: ${_idProofTypeController.text}');
    print('Updated ID Proof Number: ${_idProofNoController.text}');
    if (_imageBytes != null) {
      print('Image captured');
      // Implement logic to save or upload image
    }
    // Add API call or storage logic to update visitor details
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: CircleAvatar(
                radius: 30,
                backgroundImage: _imageBytes != null
                    ? MemoryImage(_imageBytes!)
                    : widget.visitorData['photo'] != null
                        ? MemoryImage(base64Decode(widget.visitorData['photo']))
                        : AssetImage('assets/default_profile.png') as ImageProvider,
                child: _imageBytes == null && widget.visitorData['photo'] == null
                    ? IconButton(
                        icon: Icon(Icons.add_a_photo),
                        onPressed: () async {
                          await _initializeCamera();
                          _takePicture();
                        },
                      )
                    : null,
              ),
              title: Text('Visitor Name: ${widget.visitorData['visitor_name'] ?? 'Unknown'}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Visitor Email: ${widget.visitorData['visitor_email'] ?? 'No Email'}'),
                  Text('Visitor Phone: ${widget.visitorData['visitor_phone'] ?? 'No Phone'}'),
                ],
              ),
            ),
            _isCameraInitialized
                ? Stack(
                    children: [
                      Container(
                        height: 300,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: _imageBytes != null
                            ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                            : CameraPreview(_controller!),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ElevatedButton(
                            onPressed: _takePicture,
                            child: Icon(Icons.camera_alt),
                          ),
                        ),
                      ),
                    ],
                  )
                : SizedBox.shrink(), // Camera UI only shown when initialized
            SizedBox(height: 20),
            TextFormField(
              controller: _companyNameController,
              decoration: InputDecoration(labelText: 'Company Name'),
              onChanged: (value) {
                // Implement logic to update company name
              },
            ),
            TextFormField(
              controller: _companyLocationController,
              decoration: InputDecoration(labelText: 'Company Location'),
              onChanged: (value) {
                // Implement logic to update company location
              },
            ),
            TextFormField(
              controller: _idProofTypeController,
              decoration: InputDecoration(labelText: 'ID Proof Type'),
              readOnly: true,
              onTap: () {
                _openIdProofTypeDropdown();
              },
            ),
            TextFormField(
              controller: _idProofNoController,
              decoration: InputDecoration(labelText: 'ID Proof Number'),
              onChanged: (value) {
                // Implement logic to update ID proof number
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateVisitorDetails,
              child: Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _openIdProofTypeDropdown() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select ID Proof Type'),
          content: DropdownButton<String>(
            value: _idProofTypeController.text,
            items: <String>[
              'Aadhar card',
              'Voter ID',
              'Pan Card',
              'Driving License',
              'Other',
            ].map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: _handleIdProofTypeChange,
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
