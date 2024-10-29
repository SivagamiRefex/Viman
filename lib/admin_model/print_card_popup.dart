import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;  // Add this import for HTTP requests
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;


class PrintCardPopup extends StatelessWidget {
  final dynamic visitor;
  final bool isWalkIn; // Add this parameter to determine which update URL to use
  final String selectedIdCard; // Add this parameter to pass the selected ID card

  PrintCardPopup({
    required this.visitor,
    required this.isWalkIn,
    required this.selectedIdCard,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black,
                blurRadius: 10.0,
                offset: const Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/LOGO_Refex.png',
                width: 100,
                height: 100,
              ),
              SizedBox(height: 16.0),
              FutureBuilder<Uint8List>(
                future: _convertBase64ToImage(visitor['visitor_photo']),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                    return CircleAvatar(
                      radius: 50,
                      backgroundImage: MemoryImage(snapshot.data!),
                    );
                  } else {
                    return CircularProgressIndicator(); // Show loading indicator while decoding
                  }
                },
              ),
              SizedBox(height: 16.0),
              Text(
                visitor['visitor_name'] ?? '',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
              ),
              SizedBox(height: 8.0),
              Text(
                visitor['visitor_phone'] ?? '',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 8.0),
              Text(
                visitor['visitor_email'] ?? 'Email not provided',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Host: ${visitor['host_name'] ?? ''}',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 8.0),
              Text(
                'Date & Time: ${_formatDateTime(visitor['check_in'])}',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Check Out Token: ${visitor['visitor_token'] ?? visitor['token'] ?? ''}',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Please Return the Card to the Admin When Returning',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.0, fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 24.0),
              ElevatedButton(
                onPressed: () {

                  _print(context);
                },
                child: Text('Print'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Uint8List> _convertBase64ToImage(String? base64String) async {
    if (base64String != null && base64String.isNotEmpty) {
      try {
        Uint8List bytes = base64Decode(base64String);
        return bytes;
      } catch (e) {
        print('Error decoding base64 image: $e');
        return Uint8List(0);
      }
    }
    return Uint8List(0);
  }



Future<bool> _updateVisitorPass(BuildContext context, String base64Card) async {
  // Ensure that visitor and ID are available
  if (visitor == null || visitor['id'] == null) {
    print('Error: Visitor ID is missing');
    return false;
  }

  // Determine the correct API URL based on the visitor type (walk-in or scheduled)
  String apiUrl = isWalkIn
      ? 'https://viman.refex.group/api/update/visitors/${visitor['id']}'
      : 'https://viman.refex.group/api/update/scheduledvisitors/${visitor['id']}';


  String adminProcessEnd = DateFormat('HH:mm:ss').format(DateTime.now());


  Map<String, dynamic> updateData;


  if (apiUrl.contains('visitors')) {

    updateData = {
      'visitor_pass': base64Card,
      'admin_process_end': adminProcessEnd,
    };
  } else {
    // If the URL is for updating 'scheduledvisitors', only include 'visitor_pass'
    updateData = {
      'visitor_pass': base64Card,
    };
  }

  print('API URL: $apiUrl');  // Debugging log for API URL
  print('Update Data: ${jsonEncode(updateData)}');  // Debugging log for data

  // Attempt to update the visitor pass
  try {
    final response = await http.put(
      Uri.parse(apiUrl),
      body: jsonEncode(updateData),
      headers: {
        'Content-Type': 'application/json', // Ensure the content type is correct
      },
    );

    // Log the status code and response body for debugging
    print('Response Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      print('Visitor pass updated successfully');
      return true; // Return success
    } else {
      print('Failed to update visitor pass: ${response.statusCode}');
      return false; // Return failure
    }
  } catch (e) {
    print('Error updating visitor pass: $e');
    return false; // Return failure
  }
}



  void _print(BuildContext context) async {
    final ByteData byteData = await rootBundle.load('assets/LOGO_Refex.png');
    final Uint8List logoBytes = byteData.buffer.asUint8List();

    final Uint8List visitorPhotoData = await _convertBase64ToImage(visitor['visitor_photo']);

    final Map<String, dynamic> printData = {
      'logo': base64Encode(logoBytes),
      'visitor_photo': base64Encode(visitorPhotoData),
      'visitor_name': visitor['visitor_name'] ?? '',
      'visitor_phone': visitor['visitor_phone'] ?? '',
      'visitor_email': visitor['visitor_email'] ?? 'Email not provided',
      'host_name': visitor['host_name'] ?? '',
      'check_in': _formatDateTime(visitor['check_in']),
      'token': visitor['visitor_token'] ?? visitor['token'] ?? '',
    };

    // Convert the printData to Base64 format for insertion
    String base64Card = base64Encode(utf8.encode(jsonEncode(printData)));


    _updateVisitorPass(context, base64Card).then((success) {
      if (success) {
        // If the update was successful, proceed to print
        _openPrintWindow(printData);
      } else {
        // Handle update failure (e.g., show an error message)
        print('Failed to update visitor_pass');
      }
    });
  }

  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString != null && dateTimeString.isNotEmpty) {
      DateTime dateTime = DateTime.parse(dateTimeString);
      return DateFormat('yyyy-MM-dd hh:mm:ss a').format(dateTime);
    }
    return '';
  }
void _openPrintWindow(Map<String, dynamic> data) {
  // Splitting date and time in Dart
  List<String> dateTimeParts = data['check_in'].split(' ');
  String datePart = dateTimeParts[0];
  String timePart = dateTimeParts.length > 1 ? dateTimeParts[1] : '';

  // Prepare the JavaScript script
  var script = '''
    var printWindow = window.open('', 'Print Window');
    printWindow.document.write('<html><head><title>Print Card</title></head><body>');
    printWindow.document.write('<div style="width: 2.21in; height: 3.30in; padding: 10px; background-color: white; border: 1px solid black; border-radius: 10px; display: flex; flex-direction: column; align-items: center; font-size: 12px; box-sizing: border-box;">');
    printWindow.document.write('<img src="data:image/png;base64,${data['logo']}" style="width: 50px; height: 50px; margin-bottom: 5px;"/><br/>');
    printWindow.document.write('<img src="data:image/png;base64,${data['visitor_photo']}" style="width: 50px; height: 50px; margin-bottom: 5px;"/><br/>');
    printWindow.document.write('<div style="text-align: center; font-weight: bold; margin-bottom: 5px;">Visitor Details:</div>');
    printWindow.document.write('<div>${data['visitor_name']}</div>');
    printWindow.document.write('<div>${data['visitor_phone']}</div>');
    printWindow.document.write('<div>${data['visitor_email']}</div>');
    printWindow.document.write('<div style="text-align: center; font-weight: bold; margin-top: 5px; margin-bottom: 5px;">Host Details:</div>');
    printWindow.document.write('<div>Host: ${data['host_name']}</div>');
    printWindow.document.write('<div>Date: ${datePart}</div>');
    printWindow.document.write('<div>Time: ${timePart}</div>');
    printWindow.document.write('<div>Check Out Token: ${data['token']}</div>');
    printWindow.document.write('<div style="font-style: italic; text-align: center; margin-top: 5px;">Please Return the Card to the Admin When Returning</div>');
    printWindow.document.write('</div></body></html>');
    printWindow.document.close();
    printWindow.focus();
    printWindow.print();
    printWindow.close();
  ''';

  // Inject the JavaScript into the HTML document
  final scriptElement = html.ScriptElement()
    ..type = 'text/javascript'
    ..text = script;
  
  html.document.body!.append(scriptElement);
}


}

