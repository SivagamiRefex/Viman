import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import '../saftyvideo/ThankYouPage.dart';
import 'package:intl/intl.dart'; // Import this package for date formatting


class NDAFormPage extends StatefulWidget {
  final String phoneNumber;
  final int token;


  NDAFormPage({required this.phoneNumber, required this.token});


  @override
  _NDAFormPageState createState() => _NDAFormPageState();
}


class _NDAFormPageState extends State<NDAFormPage> {
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 5,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );


  bool _termsAccepted = false;
  String _termsTitle = '';
  String _termsBody = '';


  @override
  void initState() {
    super.initState();
    _fetchTerms();
  }


  Future<void> _fetchTerms() async {
    final response = await http.get(Uri.parse('https://viman.refex.group/api/terms'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        _termsTitle = data['results'][0]['title'];
        _termsBody = data['results'][0]['term_body'];
      });
    } else {
      print('Failed to load terms and conditions');
    }
  }


  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }


  Future<void> _submitForm() async {
    if (_termsAccepted && !_signatureController.isEmpty) {
      final signatureBytes = await _signatureController.toPngBytes();
      final signatureBase64 = base64Encode(signatureBytes!);
      final response = await http.put(
        Uri.parse('https://viman.refex.group/api/visitors_master/updateByPhone/${widget.phoneNumber}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'is_nda_accepted': 1,
          'e_signature': signatureBase64,
        }),
      );


      if (response.statusCode == 200) {
        await _updateProcess();
       
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ThankYouPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit NDA form')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms and provide your signature.')),
      );
    }
  }


  Future<void> _updateProcess() async {
    // Get the current time in HH:mm format
    String currentTime = DateFormat('HH:mm:ss').format(DateTime.now());


    // Prepare the data to be sent
    final response = await http.put(
      Uri.parse('https://viman.refex.group/api/visitors/update-process/${widget.token}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'visitor_process_end': currentTime,
        'admin_process_start': currentTime,
      }),
    );


    if (response.statusCode == 200) {
      print('Process updated successfully');
    } else {
      print('Failed to update process: ${response.statusCode}');
    }
  }


  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }


  @override
  Widget build(BuildContext context) {
    // print('Phonenumber in NDA: ${widget.phoneNumber}');
     
  return WillPopScope(
      onWillPop: () async {
        return false; // Disable back navigation
      },
    child: Scaffold(
appBar: AppBar(
        leading: Container(), // Disable back button
        title: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/v_logo.png',
                width: 100,
                height: 80,
              ),
            ),
            const Center(
              child: Text(
                'Non-Disclosure Agreement ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),

      body: 
      Stack(
  children: [
Positioned.fill(
      child: Image.asset(
        'assets/Introduction-Page.jpg',
        fit: BoxFit.cover, // Cover the entire screen
      ),
    ),

    // White Translucent Layer
    Positioned.fill(
      child: Container(
        color: Colors.white.withOpacity(0.4), // White layer with 80% opacity
      ),
    ),
    
    Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(
                      _termsTitle,
                      style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _termsBody,
                      style: const TextStyle(fontSize: 18.0, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            CheckboxListTile(
              title: const Text('I agree to these terms and conditions'),
              value: _termsAccepted,
              onChanged: (bool? value) {
                setState(() {
                  _termsAccepted = value ?? false;
                });
                if (_termsAccepted) {
                  _showToast('Please provide your signature.');
                }
              },
            ),
            const SizedBox(height: 20),
            if (_termsAccepted) ...[
              const Text(
                'Signature:',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.teal),
              ),
              const SizedBox(height: 10),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: Signature(
                  controller: _signatureController,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _signatureController.clear();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Clear Signature',style: TextStyle(color: Colors.white),),
                  ),
                  ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                    child: const Text('Submit',style: TextStyle(color: Colors.white),),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ],
    ),
    ),
    );
  }




}
