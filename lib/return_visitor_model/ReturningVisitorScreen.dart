import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'VisitorInfoScreen.dart';

class ReturningVisitorScreen extends StatefulWidget {
  @override
  _ReturningVisitorScreenState createState() => _ReturningVisitorScreenState();
}

class _ReturningVisitorScreenState extends State<ReturningVisitorScreen> {
  TextEditingController _mobileController = TextEditingController();
  bool _isLoading = false;
  late Map<String, dynamic> _visitorData;

  @override
  void initState() {
    super.initState();
    _visitorData = {}; // Initialize _visitorData here
  }

  Future<void> _fetchVisitorData(String phone) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.get(
        Uri.parse('http://192.168.1.100:3001/api/visitors_master/phone/$phone'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _visitorData = data['results'][0];
          _isLoading = false;
        });
        // Navigate to new page or display data
        if (_visitorData.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VisitorInfoScreen(visitorData: _visitorData),
            ),
          );
        }
      } else {
        // Handle error
        setState(() {
          _isLoading = false;
        });
        print('Failed to fetch visitor data');
      }
    } catch (error) {
      // Handle error
      setState(() {
        _isLoading = false;
      });
      print('Error: $error');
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
              'assets/Enter-Email.jpg', // Replace with your background image path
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
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
