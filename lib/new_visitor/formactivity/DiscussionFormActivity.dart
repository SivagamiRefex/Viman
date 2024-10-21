import 'dart:convert';

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import '../nda_form.dart';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;


class DiscussionFormActivity extends StatefulWidget {
  final String phoneNumber;
  final int token;


  DiscussionFormActivity({required this.phoneNumber,required this.token});


  @override
  _DiscussionFormActivityState createState() => _DiscussionFormActivityState();
}


class _DiscussionFormActivityState extends State<DiscussionFormActivity> {
  CameraController? _controller;
  Uint8List? _imageBytes;


  final _formKey = GlobalKey<FormState>();


  TextEditingController _nameController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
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

// enable this command to make the camera work for mobile phone

// Future<void> _initializeCamera() async {
//     setState(() {
//       _isLoading = true;
//     });

//     final cameras = await availableCameras();
//     final frontCamera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.front);
//     _controller = CameraController(frontCamera, ResolutionPreset.high);

//     try {
//       await _controller!.initialize();

//       if (MediaQuery.of(context).size.shortestSide >= 600) {
// //tab screen
//         await _controller!.lockCaptureOrientation(DeviceOrientation.portraitDown);
//       } else {
// //mobile screen //LandscapeRight left //Portrait Up Down
//         await _controller!.lockCaptureOrientation(DeviceOrientation.portraitUp);
//       }

//       setState(() {
//         _isCameraOpen = true;
//       });
//     } catch (e) {
//       print('Error initializing camera: $e');
//     }

//     setState(() {
//       _isLoading = false;
//     });
//   }


// enable this of make the camera postion correct in the browser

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



// enable this command to make the camera work for mobile paa

//  Future<void> _takePicture() async {
//     if (!_controller!.value.isInitialized) {
//       print('Camera is not initialized.');
//       return;
//     }

//     try {
//       final XFile picture = await _controller!.takePicture();
//       final imageBytes = await picture.readAsBytes();

//       img.Image capturedImage = img.decodeImage(imageBytes)!;

//       int desiredAngle = -90;
//       capturedImage = img.copyRotate(capturedImage, angle: desiredAngle);


//       final manipulatedImageBytes = img.encodeJpg(capturedImage);

//       setState(() {
//         _imageBytes = manipulatedImageBytes;
//         _isCameraOpen = false; 
//       });
//     } catch (e) {
//       print('Error occurred while taking picture: $e');
//     } finally {
//       await _controller?.dispose();
//       setState(() {
//         _controller = null;
//       });
//     }
//   }


// enable this to make the caputered image possiton is correct for browser

  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized) {
      print('Camera is not initialized.');
      return;
    }

    try {
      final XFile picture = await _controller!.takePicture();
      final imageBytes = await picture.readAsBytes();

      img.Image capturedImage = img.decodeImage(imageBytes)!;

      int desiredAngle = 360;
      capturedImage = img.copyRotate(capturedImage, angle: desiredAngle);


      final manipulatedImageBytes = img.encodeJpg(capturedImage);

      setState(() {
        _imageBytes = manipulatedImageBytes;
        _isCameraOpen = false; 
      });
    } catch (e) {
      print('Error occurred while taking picture: $e');
    } finally {
      await _controller?.dispose();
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
        'email': _emailController.text,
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
          'http://192.168.1.100:3001/api/visitors_master/updateByPhone/${widget.phoneNumber}';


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
              builder: (context) => NDAFormPage(phoneNumber: widget.phoneNumber,token: widget.token,),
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

    String? _validateEmail(String? value) {
  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (value == null || value.isEmpty) {
    return 'Email is required';
  } else if (!emailRegex.hasMatch(value)) {
    return 'Enter a valid email address';
  }
  return null;
}


@override
Widget build(BuildContext context) {
  print('Email in DiscussionFormActivity: ${widget.phoneNumber}'); // Print email in terminal

  return Scaffold(
    appBar: AppBar(
      title: Text('Government Official / VIP Form'),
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
                    if (_imageBytes != null && !_isCameraOpen)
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
                              controller: _emailController,
                              decoration: InputDecoration(labelText: 'Email Address'),
                              keyboardType: TextInputType.emailAddress,
                              onChanged: (_) => _validateForm(),
                              validator: _validateEmail, // Make sure to implement _validateEmail function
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
                            keyboardType: _selectedIdProof == 'Aadhar Card' 
                                         ? TextInputType.number 
                                         : TextInputType.text,
                            inputFormatters: _getInputFormatters(_selectedIdProof),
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

List<TextInputFormatter> _getInputFormatters(String idProof) {
  switch (idProof) {
    case 'Aadhar Card':
      return [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(12),
      ];
    case 'Pan Card':
    case 'Voter ID':
      return [
        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
        LengthLimitingTextInputFormatter(10),
      ];
    case 'Driving Licence':
      return [
        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
        LengthLimitingTextInputFormatter(16),
      ];
    case 'Other':
    default:
      return [
        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
      ];
  }
}

String? _validateIDProofNumber(String? value) {
  if (value == null || value.isEmpty) {
    return 'ID Proof Number is required';
  }
  switch (_selectedIdProof) {
    case 'Aadhar Card':
      if (!RegExp(r'^\d{12}$').hasMatch(value)) {
        return 'Aadhar Card number must be 12 digits';
      }
      break;
    case 'Pan Card':
    case 'Voter ID':
      if (!RegExp(r'^[A-Za-z0-9]{10}$').hasMatch(value)) {
        return 'ID Proof Number must be 10 alphanumeric characters';
      }
      break;
    case 'Driving Licence':
      if (!RegExp(r'^[A-Za-z0-9]{1,16}$').hasMatch(value)) {
        return 'Driving Licence number must be up to 16 alphanumeric characters';
      }
      break;
  }
  return null;
}


}


