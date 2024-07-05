import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import '../nda_form.dart';



class DiscussionFormActivity extends StatefulWidget {
  final String email;

  DiscussionFormActivity({required this.email});

  @override
  _DiscussionFormActivityState createState() => _DiscussionFormActivityState();
}

class _DiscussionFormActivityState extends State<DiscussionFormActivity> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  Uint8List? _imageBytes;

  TextEditingController _nameController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();
  TextEditingController _companyNameController = TextEditingController();
  TextEditingController _companyLocationController = TextEditingController();
  TextEditingController _idProofNumberController = TextEditingController();
  TextEditingController _otherIdProofController = TextEditingController();

  String _selectedIdProof = 'Aadhar Card';

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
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
      });
    } catch (e) {
      print('Error occurred while taking picture: $e');
    }
  }

  Future<void> _submitForm() async {
    if (_isFormValid && _imageBytes != null) {
      // Convert image to base64
      String base64Image = base64Encode(_imageBytes!);

      // Prepare data to send to the API
      Map<String, dynamic> formData = {
        'name': _nameController.text,
        'phone': _phoneNumberController.text,
        'company_name': _companyNameController.text,
        'company_location': _companyLocationController.text,
        'photo': base64Image,
        'id_proof_type': _selectedIdProof == 'Other' ? _otherIdProofController.text : _selectedIdProof,
        'id_proof_no': _idProofNumberController.text,
      };

      // Construct API endpoint with email
      String apiUrl = 'http://192.168.1.100:3001/api/visitors_master/updateByEmail/${widget.email}';

      try {
        // Send PUT request to API
        http.Response response = await http.put(
          Uri.parse(apiUrl),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(formData),
        );

        if (response.statusCode == 200) {
          print('Data successfully submitted');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NDAFormPage(email: widget.email),
            ),
          );
        } else {
          print('Failed to submit data: ${response.statusCode}');
        }
      } catch (e) {
        print('Error submitting data: $e');
      }
    }
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _nameController.text.isNotEmpty &&
          _phoneNumberController.text.isNotEmpty &&
          _companyNameController.text.isNotEmpty &&
          _companyLocationController.text.isNotEmpty &&
          (_selectedIdProof != 'Other' || _otherIdProofController.text.isNotEmpty) &&
          _idProofNumberController.text.isNotEmpty &&
          _imageBytes != null;
    });
  }

  Widget _buildCameraPreview() {
    if (_isCameraInitialized) {
      return Stack(
        children: [
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.grey[200],
            child: _imageBytes != null
                ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                : (_controller != null && _controller!.value.isInitialized)
                    ? CameraPreview(_controller!)
                    : Center(child: CircularProgressIndicator()),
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
      );
    } else {
      return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Email in DiscussionFormActivity: ${widget.email}'); // Print email in terminal

    return Scaffold(
      appBar: AppBar(
        title: Text('Discussion Form'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Show Camera Button
            ElevatedButton(
              onPressed: () {
                _initializeCamera();
              },
              child: Text('Show Camera'),
            ),
            SizedBox(height: 20),
            // Camera Preview and Captured Image Display
            _buildCameraPreview(),
            SizedBox(height: 20),
            // Form fields for user details
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Name'),
              onChanged: (_) => _validateForm(),
            ),
            TextFormField(
              controller: _phoneNumberController,
              decoration: InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
              onChanged: (_) => _validateForm(),
            ),
            TextFormField(
              controller: _companyNameController,
              decoration: InputDecoration(labelText: 'Company Name'),
              onChanged: (_) => _validateForm(),
            ),
            TextFormField(
              controller: _companyLocationController,
              decoration: InputDecoration(labelText: 'Company Location'),
              onChanged: (_) => _validateForm(),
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
            ),
            SizedBox(height: 20),
            // Submit button (conditionally displayed)
            if (_isFormValid)
              ElevatedButton(
                onPressed: _submitForm,
                child: Text('Submit'),
              ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
