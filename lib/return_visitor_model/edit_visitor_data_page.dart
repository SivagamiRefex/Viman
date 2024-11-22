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
        Icons.arrow_back_ios_new, // Sleek back icon
        color: Colors.white,
        size: 24,
      ),
    ),
    onPressed: () {
      Navigator.of(context).pop(); // Navigate back to the previous screen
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
  centerTitle: true, // Ensures the title is centered
  actions: [
    Padding(
      padding: const EdgeInsets.only(right: 8.0), // Adds some padding for aesthetics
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
            color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.6), // Adds a dark overlay for readability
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
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _companyNameController,
                          decoration: const InputDecoration(
                            labelText: 'Company Name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.business),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _companyLocationController,
                          decoration: const InputDecoration(
                            labelText: 'Company Location',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.location_city),
                          ),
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
                            onPressed: _updateVisitorData,
                            child: const Text(
                              'Save',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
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
}
