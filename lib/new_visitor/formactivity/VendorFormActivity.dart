import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class VendorFormActivity extends StatefulWidget {
  @override
  _VendorFormActivityState createState() => _VendorFormActivityState();
}

class _VendorFormActivityState extends State<VendorFormActivity> {
  TextEditingController _usernameController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();
  TextEditingController _companyNameController = TextEditingController();
  TextEditingController _companyLocationController = TextEditingController();
  TextEditingController _idProofNameController = TextEditingController();
  TextEditingController _idProofNumberController = TextEditingController();
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _openCamera() async {
    // Request camera permission
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
      if (!status.isGranted) {
        // The user denied the permission
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Camera permission is required to take a picture'),
        ));
        return;
      }
    }

    try {
      final image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _imageFile = image;
        });
      }
    } catch (e) {
      print('Error opening camera: $e');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneNumberController.dispose();
    _companyNameController.dispose();
    _companyLocationController.dispose();
    _idProofNameController.dispose();
    _idProofNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vendor Form'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: _imageFile == null
                  ? AssetImage('assets/default_profile.png') // Add a default profile picture in your assets
                  : FileImage(File(_imageFile!.path)) as ImageProvider,
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _openCamera,
              child: Text('Open Camera'),
            ),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: _phoneNumberController,
              decoration: InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: _companyNameController,
              decoration: InputDecoration(labelText: 'Company Name'),
            ),
            TextField(
              controller: _companyLocationController,
              decoration: InputDecoration(labelText: 'Company Location'),
            ),
            TextField(
              controller: _idProofNameController,
              decoration: InputDecoration(labelText: 'ID Proof Name'),
            ),
            TextField(
              controller: _idProofNumberController,
              decoration: InputDecoration(labelText: 'ID Proof Number'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {
                // Handle form submission
              },
              child: Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
