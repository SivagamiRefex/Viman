import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import '../nda_form.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';


class DiscussionFormActivity extends StatefulWidget {
  final String email;


  DiscussionFormActivity({required this.email});


  @override
  _DiscussionFormActivityState createState() => _DiscussionFormActivityState();
}


class _DiscussionFormActivityState extends State<DiscussionFormActivity> {
  CameraController? _controller;
  Uint8List? _imageBytes;


  final _formKey = GlobalKey<FormState>();


  TextEditingController _nameController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();
  TextEditingController _companyNameController = TextEditingController();
  TextEditingController _companyLocationController = TextEditingController();
  TextEditingController _idProofNumberController = TextEditingController();
  TextEditingController _otherIdProofController = TextEditingController();


  String _selectedIdProof = 'Aadhar Card';


  bool _isFormValid = false;
  bool _isCameraOpen = false;
  bool _isLoading = false;


  @override
  void initState() {
    super.initState();
  }


Future<void> _initializeCamera() async {
  setState(() {
    _isLoading = true;
  });

  final cameras = await availableCameras();
  final frontCamera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.front);
  _controller = CameraController(frontCamera, ResolutionPreset.high);
  try {
    await _controller!.initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Apply rotation transformation only for Android tablets
      if (MediaQuery.of(context).size.shortestSide >= 600) { // Check if the device is a tablet
        _controller!.setZoomLevel(1); // Set zoom level to 1 to fix any zoom issues
      }
    }
    setState(() {
      _isCameraOpen = true; // Set camera open state
    });
  } catch (e) {
    print('Error initializing camera: $e');
  }

  setState(() {
    _isLoading = false;
  });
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
        _isCameraOpen = false; // Close camera after capturing image
      });
    } catch (e) {
      print('Error occurred while taking picture: $e');
    } finally {
      _controller?.dispose();
      setState(() {
        _controller = null;
      });
    }
  }


  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _imageBytes != null) {
      setState(() {
        _isLoading = true;
      });


      // Convert image to base64
      String base64Image = base64Encode(_imageBytes!);


      // Prepare data to send to the API
      Map<String, dynamic> formData = {
        'name': _nameController.text,
        'phone': _phoneNumberController.text,
        'company_name': _companyNameController.text,
        'company_location': _companyLocationController.text,
        'photo': base64Image,
        'id_proof_type': _selectedIdProof == 'Other'
            ? _otherIdProofController.text
            : _selectedIdProof,
        'id_proof_no': _idProofNumberController.text,
      };


      // Construct API endpoint with email
      String apiUrl =
          'http://192.168.1.100:3001/api/visitors_master/updateByEmail/${widget.email}';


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


      setState(() {
        _isLoading = false;
      });
    }
  }


  void _validateForm() {
    setState(() {
      _isFormValid = _formKey.currentState!.validate() && _imageBytes != null;
    });
  }


  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    } else if (value.length != 10) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }


  String? _validateIDProofNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'ID Proof number is required';
    }


   switch (_selectedIdProof) {
      case 'Aadhar Card':
        if (value.length != 12) {
          return 'Enter a valid 12-digit Aadhar number';
        }
        break;
      case 'Driving Licence':
        if (value.length != 16) {
          return 'Enter a valid 16-digit number';
        }
        break;
      case 'Pan Card':
      case 'Voter ID':
        if (value.length != 10) {
          return 'Enter a valid 10-digit number';
        }
        break;
    }


    return null;
  }


@override
Widget build(BuildContext context) {
  print('Email in DiscussionFormActivity: ${widget.email}'); // Print email in terminal

  return Scaffold(
    appBar: AppBar(
      title: Text('Government Official/VIP Form'),
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (!_isCameraOpen) // Show "Take Picture" button if camera is closed
                      ElevatedButton(
                        onPressed: _initializeCamera,
                        child: Text('Take Picture'),
                      ),
                    if (_isCameraOpen)
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Transform.rotate(
                            angle: defaultTargetPlatform == TargetPlatform.android
                                && MediaQuery.of(context).size.shortestSide >= 600
                                ? -math.pi
                                : 0,
                            child: AspectRatio(
                              
                              aspectRatio: _controller!.value.aspectRatio,
                              child: CameraPreview(_controller!),
                            ),
                          ),
                          Positioned(
                            bottom: 16.0,
                            child: ElevatedButton.icon(
                              onPressed: _takePicture,
                              icon: Icon(Icons.camera_alt),
                              label: Text('Capture'),
                            ),
                          ),
                        ],
                      ),
                    if (_imageBytes != null)
                      Container(
                        height: 300,
                        width: double.infinity,
                        child: Image.memory(
                          _imageBytes!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    if (_imageBytes != null && !_isCameraOpen) // Show form fields if image is captured and camera is closed
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(labelText: 'Name'),
                            onChanged: (_) => _validateForm(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Name is required';
                              }
                              return null;
                            },
                          ),
                          TextFormField(
                            controller: _phoneNumberController,
                            decoration: InputDecoration(labelText: 'Phone Number'),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (_) => _validateForm(),
                            validator: _validatePhoneNumber,
                          ),
                          TextFormField(
                            controller: _companyNameController,
                            decoration: InputDecoration(labelText: 'Company Name'),
                            onChanged: (_) => _validateForm(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Company name is required';
                              }
                              return null;
                            },
                          ),
                          TextFormField(
                            controller: _companyLocationController,
                            decoration: InputDecoration(labelText: 'Company Location'),
                            onChanged: (_) => _validateForm(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Company location is required';
                              }
                              return null;
                            },
                          ),
                          DropdownButtonFormField<String>(
                            value: _selectedIdProof,
                            items: [
                              'Aadhar Card',
                              'Pan Card',
                              'Driving Licence',
                              'Voter ID',
                              'Other'
                            ]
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'ID Proof type is required';
                              }
                              return null;
                            },
                          ),
                          if (_selectedIdProof == 'Other')
                            TextFormField(
                              controller: _otherIdProofController,
                              decoration: InputDecoration(labelText: 'Specify Other ID Proof'),
                              onChanged: (_) => _validateForm(),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please specify the ID Proof';
                                }
                                return null;
                              },
                            ),
                          TextFormField(
                            controller: _idProofNumberController,
                            decoration: InputDecoration(labelText: 'ID Proof Number'),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(
                                _selectedIdProof == 'Aadhar Card' ||
                                _selectedIdProof == 'Driving Licence' ? 16 : 10,
                              ),
                            ],
                            onChanged: (_) => _validateForm(),
                            validator: _validateIDProofNumber,
                          ),
                          SizedBox(height: 20),
                          if (_isFormValid)
                            ElevatedButton(
                              onPressed: _submitForm,
                              child: Text('Submit'),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
  );
}


}



