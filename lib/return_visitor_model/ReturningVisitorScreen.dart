import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'VisitorInfoScreen.dart';

class ReturningVisitorScreen extends StatefulWidget {
  @override
  _ReturningVisitorScreenState createState() => _ReturningVisitorScreenState();
}

class _ReturningVisitorScreenState extends State<ReturningVisitorScreen> {
  TextEditingController _mobileController = TextEditingController();
  bool _isLoading = false;
  late Map<String, dynamic> _visitorData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _visitorData = {}; // Initialize _visitorData here
  }


Future<void> _fetchVisitorData(String phone) async {
  setState(() {
    _isLoading = true;
    _errorMessage = '';
  });
  try {
    final response = await http.get(
      Uri.parse('https://viman.refex.group/api/visitors_master/phone/$phone'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['results'].isNotEmpty) {
        final visitor = data['results'][0];

        // Check if the name field exists and is not null or empty
        if (visitor['name'] != null && visitor['name'].isNotEmpty) {
          // Proceed to the next screen if the name exists
          setState(() {
            _visitorData = visitor;
            _isLoading = false;
          });
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VisitorInfoScreen(
                visitorData: _visitorData,
                onEditComplete: () => _fetchVisitorData(phone),
              ),
            ),
          );
        } else {
          // Show alert if name is null or empty
          setState(() {
            _isLoading = false;
          });
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
    title: const Text('Incomplete Registration'),
    content: const Text(
      'It appears that your previous registration was incomplete, '
      'and we cant allow you to proceed further. '
      'contact the support for assistance "9551933890".',
    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } else {
        // No data found for the entered phone number
        setState(() {
          _isLoading = false;
          _errorMessage =
              'You are a new visitor. Your phone number is not registered. Please do a new check-in.';
        });
        Fluttertoast.showToast(
          msg: _errorMessage,
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } else {
      // Server returned a non-200 status code
      setState(() {
        _isLoading = false;
        _errorMessage =
            'You are a new visitor. Your phone number is not registered. Please do a new check-in';
      });
      Fluttertoast.showToast(
        msg: _errorMessage,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  } catch (error) {
    // Handle network or other errors
    setState(() {
      _isLoading = false;
      _errorMessage = 'Error: $error';
    });
    Fluttertoast.showToast(
      msg: _errorMessage,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}




  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Scaffold(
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
    'Returning Visitor',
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
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/Enter-Email.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextField(
                          controller: _mobileController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.9),
                            hintText: 'Enter Registered Mobile Number',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            prefixIcon: const Icon(Icons.phone),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 16.0, horizontal: 16.0),
                          ),
                          style: const TextStyle(fontSize: 18.0),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            String phone = _mobileController.text;
                            _fetchVisitorData(phone);
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 10),
                            textStyle: const TextStyle(fontSize: 20),
                          ),
                          child: const Text('Proceed'),
                        ),
                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 20.0),
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 16.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
