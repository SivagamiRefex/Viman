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
          setState(() {
            _visitorData = data['results'][0];
            _isLoading = false;
          });
          // Navigate to new page or display data
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VisitorInfoScreen(
                visitorData: _visitorData,
                onEditComplete: () => _fetchVisitorData(phone), // Add this line
              ),
            ),
          );
        } else {
          // Handle no data found
          setState(() {
            _isLoading = false;
            _errorMessage = 'You are a new visitor. Your phone number is not registered. Please do a new check-in.';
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
        // Handle error
        setState(() {
          _isLoading = false;
          _errorMessage = 'Your Phone number is not registered , Please do New Check-in';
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
      // Handle error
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
        title: Text('Returning Visitor'),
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
                  ? CircularProgressIndicator()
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
                            prefixIcon: Icon(Icons.phone),
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 16.0, horizontal: 16.0),
                          ),
                          style: TextStyle(fontSize: 18.0),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            String phone = _mobileController.text;
                            _fetchVisitorData(phone);
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 30, vertical: 10),
                            textStyle: TextStyle(fontSize: 20),
                          ),
                          child: Text('Proceed'),
                        ),
                        if (_errorMessage.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 20.0),
                            child: Text(
                              _errorMessage,
                              style: TextStyle(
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
