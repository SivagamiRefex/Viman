import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CheckoutScreen extends StatelessWidget {
  final TextEditingController tokenController = TextEditingController();

  Future<void> checkout(String token, BuildContext context) async {
    try {
      // Check if token is for Walk-in visitor
      String walkinUrl = 'https://viman.refex.group/api/walkin-visitor/getbytoken/$token';
      print('Fetching Walk-in visitor: $walkinUrl');
      final walkinResponse = await http.get(Uri.parse(walkinUrl));

      if (walkinResponse.statusCode == 200) {
        var walkinData = json.decode(walkinResponse.body);
        bool walkinStatus = walkinData['status'];
        if (walkinStatus) {
          String walkinUpdateUrl = 'https://viman.refex.group/api/walkin-visitor/checkout-update/visitor/$token';
          print('Updating Walk-in visitor checkout: $walkinUpdateUrl');

          // Format datetime as per MySQL datetime format
          DateTime now = DateTime.now();
          String formattedDate = "${now.year}-${_twoDigits(now.month)}-${_twoDigits(now.day)} ${_twoDigits(now.hour)}:${_twoDigits(now.minute)}:${_twoDigits(now.second)}";

          var body = json.encode({
            'check_out': formattedDate,
          });

          // Perform the update request
          final walkinUpdateResponse = await http.put(
            Uri.parse(walkinUpdateUrl),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: body,
          );

          print('Update response status code: ${walkinUpdateResponse.statusCode}');
          print('Update response body: ${walkinUpdateResponse.body}');

          if (walkinUpdateResponse.statusCode == 200) {
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Thank you! Please return again.')),
            );

            // Navigate back to HomeScreen after 10 seconds
            Future.delayed(Duration(seconds: 10), () {
              Navigator.pop(context);
            });
            return;
          } else {
            // Handle update failure for Walk-in visitor
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to update checkout status for Walk-in visitor.')),
            );
            return;
          }
        }
      }

      // If not a Walk-in visitor, check if token is for invited visitor
      String inviteUrl = 'https://viman.refex.group/api/find/scheduled-visitor/$token';
      final inviteResponse = await http.get(Uri.parse(inviteUrl));

      if (inviteResponse.statusCode == 200) {
        var inviteData = json.decode(inviteResponse.body);
        bool inviteStatus = inviteData['status'];
        if (inviteStatus) {
          int svId = inviteData['results']['sv_id']; // Use 'sv_id' for invited visitor
          // Update checkout status for invited visitor
          String updateUrl = 'https://viman.refex.group/api/scheduled_visitors/check_out/$svId';
          print('Updating invited visitor checkout: $updateUrl');
          final updateResponse = await http.put(Uri.parse(updateUrl));
          if (updateResponse.statusCode == 200) {
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Thank you! Please return again.')),
            );

            // Navigate back to HomeScreen after 10 seconds
            Future.delayed(Duration(seconds: 10), () {
              Navigator.pop(context);
            });
            return;
          } else {
            // Handle update failure for invited visitor
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to update checkout status for invited visitor.')),
            );
            return;
          }
        }
      }

      // If token not found in either endpoint
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid token. Please try again.')),
      );
    } catch (e) {
      // Handle network or other errors
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  String _twoDigits(int n) {
    if (n >= 10) return "$n";
    return "0$n";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout Screen'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Please enter your token:',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: tokenController,
                    decoration: InputDecoration(
                      hintText: 'Enter token',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      String token = tokenController.text.trim();
                      if (token.isNotEmpty) {
                        // Call checkout function with entered token
                        checkout(token, context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Please enter a token.')),
                        );
                      }
                    },
                    child: Text('Checkout'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
