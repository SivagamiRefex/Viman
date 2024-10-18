import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditVisitorDataPage extends StatefulWidget {
  final Map<String, dynamic> visitorData;

  EditVisitorDataPage({required this.visitorData});

  @override
  _EditVisitorDataPageState createState() => _EditVisitorDataPageState();
}

class _EditVisitorDataPageState extends State<EditVisitorDataPage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _companyNameController;
  late TextEditingController _companyLocationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.visitorData['name']);
    _emailController = TextEditingController(text: widget.visitorData['email']);
    _companyNameController = TextEditingController(text: widget.visitorData['company_name']);
    _companyLocationController = TextEditingController(text: widget.visitorData['company_location']);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _companyNameController.dispose();
    _companyLocationController.dispose();
    super.dispose();
  }

  Future<void> _updateVisitorData() async {
    final url = Uri.parse('https://viman.refex.group/api/visitors_master/updateByPhone/${widget.visitorData['phone']}');
    final updatedData = {
      'name': _nameController.text,
      'email': _emailController.text,
      'company_name': _companyNameController.text,
      'company_location': _companyLocationController.text,
    };
    final response = await http.put(
      url,
      body: json.encode(updatedData),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      // Data updated successfully
      Navigator.pop(context, updatedData); // Pass updated data back to VisitorInfoScreen
    } else {
      // Error occurred while updating data
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Failed to update visitor data.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Visitor Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _companyNameController,
              decoration: InputDecoration(labelText: 'Company Name'),
            ),
            TextField(
              controller: _companyLocationController,
              decoration: InputDecoration(labelText: 'Company Location'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateVisitorData,
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
