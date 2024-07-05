import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'print_card_popup.dart'; // Import the print card popup widget

class VisitorEditPopup extends StatefulWidget {
  final dynamic visitor;
  final bool isWalkIn; // New parameter to indicate if the visitor is a walk-in

  VisitorEditPopup({required this.visitor, required this.isWalkIn});

  @override
  _VisitorEditPopupState createState() => _VisitorEditPopupState();
}

class _VisitorEditPopupState extends State<VisitorEditPopup> {
  String selectedPurpose = '';
  String selectedFloor = '';
  String selectedIdCard = '';

  List<String> floorNumbers = ['First Floor', 'Second Floor', 'Third Floor', 'Fourth Floor'];
  Map<String, List<String>> idCards = {
    'First Floor': ['Refex_ID1', 'Refex_ID2', 'Refex_ID3', 'Refex_ID4', 'Refex_ID5', 'Refex_ID6', 'Refex_ID7', 'Refex_ID8', 'Refex_ID9', 'Refex_ID10'],
    'Second Floor': ['Refex_ID11', 'Refex_ID12', 'Refex_ID13', 'Refex_ID14', 'Refex_ID15', 'Refex_ID16', 'Refex_ID17', 'Refex_ID18', 'Refex_ID19', 'Refex_ID20'],
    'Third Floor': ['Refex_ID21', 'Refex_ID22', 'Refex_ID23', 'Refex_ID24', 'Refex_ID25', 'Refex_ID26', 'Refex_ID27', 'Refex_ID28', 'Refex_ID29', 'Refex_ID30'],
    'Fourth Floor': ['Refex_ID31', 'Refex_ID32', 'Refex_ID33', 'Refex_ID34', 'Refex_ID35', 'Refex_ID36', 'Refex_ID37', 'Refex_ID38', 'Refex_ID39', 'Refex_ID40'],
  };

  void updateVisitorDetails() async {
    // Prepare data for update
    Map<String, dynamic> updateData = {
      'purpose_of_visit': selectedPurpose,
      'floor': selectedFloor,
      'visitor_card_no': selectedIdCard,
    };

    // Determine the API endpoint based on the visitor type
    String apiUrl = widget.isWalkIn
        ? 'http://192.168.1.100:3001/api/update/visitors/${widget.visitor['id']}'
        : 'http://192.168.1.100:3001/api/update/scheduledvisitors/${widget.visitor['id']}';

    try {
      final response = await http.put(
        Uri.parse(apiUrl),
        body: jsonEncode(updateData),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Successfully updated
        print('Visitor details updated successfully');

        // Open PrintCardPopup on successful update
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PrintCardPopup(visitor: widget.visitor),
          ),
        );
      } else {
        // Handle errors
        print('Failed to update visitor details: ${response.statusCode}');
        // Show error message or handle accordingly
      }
    } catch (e) {
      print('Error updating visitor details: $e');
      // Handle exceptions
    }
  }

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
            children: <Widget>[
              Text(
                'Edit Visitor Details',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 24.0),
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: MemoryImage(base64Decode(widget.visitor['visitor_photo'] ?? '')), // Handle null or empty visitor photo
                ),
                title: Text(
                  widget.visitor['visitor_name'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.visitor['visitor_phone'] ?? ''),
                    SizedBox(height: 8.0),
                    Text(widget.visitor['visitor_email'] ?? 'Email not provided'),
                  ],
                ),
              ),
              SizedBox(height: 16.0),
              ListTile(
                leading: Icon(Icons.assignment),
                title: Text('Purpose of Visit'),
                trailing: DropdownButton<String>(
                  value: selectedPurpose.isEmpty ? null : selectedPurpose,
                  hint: Text('Select purpose'),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedPurpose = newValue!;
                    });
                  },
                  items: ['Meeting', 'Vendor', 'Interview', 'Discussion']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              if (selectedPurpose.isNotEmpty) SizedBox(height: 16.0),
              ListTile(
                leading: Icon(Icons.home),
                title: Text('Floor Number'),
                trailing: DropdownButton<String>(
                  value: selectedFloor.isEmpty ? null : selectedFloor,
                  hint: Text('Select floor'),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedFloor = newValue!;
                      selectedIdCard = '';
                    });
                  },
                  items: floorNumbers.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              if (selectedFloor.isNotEmpty) SizedBox(height: 16.0),
              if (selectedFloor.isNotEmpty)
                ListTile(
                  leading: Icon(Icons.credit_card),
                  title: Text('ID Card Number'),
                  trailing: DropdownButton<String>(
                    value: selectedIdCard.isEmpty ? null : selectedIdCard,
                    hint: Text('Select ID card'),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedIdCard = newValue!;
                      });
                    },
                    items: idCards[selectedFloor]!.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              SizedBox(height: 24.0),
              ElevatedButton(
                onPressed: () {
                  // Validate if all fields are filled
                  if (selectedPurpose.isNotEmpty && selectedFloor.isNotEmpty && selectedIdCard.isNotEmpty) {
                    updateVisitorDetails();
                  } else {
                    // Show a message or handle according to your app's logic
                    print('Please fill in all fields');
                  }
                },
                child: Text('Preview Pass'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
