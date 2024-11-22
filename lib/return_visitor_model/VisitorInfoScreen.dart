import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'edit_visitor_data_page.dart';
import 'selecthost.dart';


class VisitorInfoScreen extends StatelessWidget {
  final Map<String, dynamic> visitorData;
  final VoidCallback onEditComplete;

  VisitorInfoScreen({required this.visitorData, required this.onEditComplete});

  Future<Image?> _decodePhoto(String base64Photo) async {
    try {
      if (base64Photo.startsWith('data:image')) {
        base64Photo = base64Photo.split(',')[1];
      }

      base64Photo = base64Photo.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      base64Photo = _addPadding(base64Photo);
      Uint8List bytes = base64Decode(base64Photo);
      return Image.memory(bytes);
    } catch (error) {
      print('Error decoding base64 string: $error');
      return null;
    }
  }

  String _addPadding(String base64String) {
    int missingPadding = (4 - base64String.length % 4) % 4;
    return base64String.padRight(base64String.length + missingPadding, '=');
  }

  @override
  Widget build(BuildContext context) {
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
    'Visitor Information',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          double containerWidth = constraints.maxWidth * 0.8;
          double containerHeight = constraints.maxHeight * 0.8;

          if (constraints.maxWidth < 600) {
            containerWidth = constraints.maxWidth * 0.9;
            containerHeight = constraints.maxHeight * 0.9;
          } else if (constraints.maxWidth < 1200) {
            containerWidth = constraints.maxWidth * 0.85;
            containerHeight = constraints.maxHeight * 0.85;
          }

          bool isMobile = constraints.maxWidth < 600;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              Positioned.fill(
                child: Image.asset(
                  'assets/Introduction-Page.jpg', // Replace with your image path
                  fit: BoxFit.cover,
                ),
              ),
              // Content on top of the background
              Center(
                child: SingleChildScrollView(
                  child: Container(
                    width: containerWidth,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8), // Semi-transparent background
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditVisitorDataPage(visitorData: visitorData),
                                  ),
                                );
                                onEditComplete();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 5,
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SelectHostPage(
                                      visitorId: visitorData['visitor_id'],
                                      phone: visitorData['phone'],
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 5,
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                child: Text(
                                  'Proceed',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        FutureBuilder<Image?>(
                          future: _decodePhoto(visitorData['photo']),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return Center(child: CircularProgressIndicator());
                            } else if (snapshot.hasError) {
                              return Center(child: Text('Error: ${snapshot.error}'));
                            } else if (snapshot.data != null) {
                              return isMobile
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 5 * 63,
                                          height: 6 * 63,
                                          child: snapshot.data!,
                                        ),
                                        SizedBox(height: 20),
                                        Text(
                                          'Visitor ID: ${visitorData['visitor_id']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'Name: ${visitorData['name']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'Phone: ${visitorData['phone']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'Email: ${visitorData['email']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'Company Name: ${visitorData['company_name']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'Company Location: ${visitorData['company_location']}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        SizedBox(
                                          width: 5 * 63,
                                          height: 6 * 63,
                                          child: snapshot.data!,
                                        ),
                                        SizedBox(width: 20),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Visitor ID: ${visitorData['visitor_id']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                              SizedBox(height: 10),
                                              Text(
                                                'Name: ${visitorData['name']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                              SizedBox(height: 10),
                                              Text(
                                                'Phone: ${visitorData['phone']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                              SizedBox(height: 10),
                                              Text(
                                                'Email: ${visitorData['email']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                              SizedBox(height: 10),
                                              Text(
                                                'Company Name: ${visitorData['company_name']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                              SizedBox(height: 10),
                                              Text(
                                                'Company Location: ${visitorData['company_location']}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [Shadow(color: Colors.grey, blurRadius: 2)]),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                            } else {
                              return Center(child: Text('Failed to load image'));
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
