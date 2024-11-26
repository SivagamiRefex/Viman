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

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.visitorData['name']);
    _emailController = TextEditingController(text: widget.visitorData['email']);
    _companyNameController = TextEditingController(text: widget.visitorData['company_name']);
    _companyLocationController = TextEditingController(text: widget.visitorData['company_location']);

    // Validate form initially
    _validateForm();

    // Add listeners to form fields
    _nameController.addListener(_validateForm);
    _emailController.addListener(_validateForm);
    _companyNameController.addListener(_validateForm);
    _companyLocationController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _nameController.text.isNotEmpty &&
          _emailController.text.isNotEmpty &&
          _companyNameController.text.isNotEmpty &&
          _companyLocationController.text.isNotEmpty;
    });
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
    final url = Uri.parse(
        'https://viman.refex.group/api/visitors_master/updateByPhone/${widget.visitorData['phone']}');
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
      Navigator.pop(context, updatedData);
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Error'),
            content: const Text('Failed to update visitor data.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.teal,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 24,
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Edit Your Data',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Image.asset(
              'assets/v_logo.png',
              width: 100,
              height: 80,
              fit: BoxFit.contain,
            ),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Introduction-Page.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.6),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: SingleChildScrollView(
                child: Card(
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCompactTextField(
                          controller: _nameController,
                          label: 'Name',
                          icon: Icons.person,
                        ),
                        const SizedBox(height: 10),
                        _buildCompactTextField(
                          controller: _emailController,
                          label: 'Email',
                          icon: Icons.email,
                        ),
                        const SizedBox(height: 10),
                        _buildCompactTextField(
                          controller: _companyNameController,
                          label: 'Company Name',
                          icon: Icons.business,
                        ),
                        const SizedBox(height: 10),
                        _buildCompactTextField(
                          controller: _companyLocationController,
                          label: 'Company Location',
                          icon: Icons.location_city,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            onPressed: _isFormValid ? _updateVisitorData : null,
                            child: const Text(
                              'Save',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }
}
