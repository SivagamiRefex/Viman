import 'package:flutter/material.dart';

class VisitorPhoneNumberScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Fetch screen width and height for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Calculate responsive sizes based on screen width
    final double paddingRight = screenWidth > 600 ? 50 : 20;  // Adjust padding for larger screens
    final double containerWidth = screenWidth > 600 ? screenWidth * 0.5 : screenWidth * 0.9;  // Control width based on device size
    final double fontSize = screenWidth > 600 ? 24 : 18;  // Larger font size for bigger screens
    final double buttonFontSize = screenWidth > 600 ? 20 : 16;
    final double textFontSize = screenWidth > 600 ? 16 : 12;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Phone Number'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              "assets/Enter-Email.jpg",  // Ensure your image is added to assets and declared in pubspec.yaml
              fit: BoxFit.cover,
            ),
          ),
          
          // The main content aligned to the right side of the screen
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: paddingRight),  // Responsive right padding
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your phone number to receive OTP',
                    style: TextStyle(
                      fontSize: fontSize,  // Responsive font size
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.05),  // Responsive vertical spacing
                  Container(
                    width: containerWidth,  // Responsive container width
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'Enter Phone Number',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        prefixIcon: Icon(Icons.phone, color: Colors.teal),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),  // Responsive vertical spacing
                  ElevatedButton(
                    onPressed: () {
                      // Generate and send OTP logic
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.1, vertical: screenHeight * 0.02),  // Responsive padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      shadowColor: Colors.black12,
                      elevation: 8,
                    ),
                    child: Text(
                      'Request OTP',
                      style: TextStyle(
                        fontSize: buttonFontSize,  // Responsive button font size
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),  // Responsive spacing
                  Text(
                    'We will send an OTP to verify your phone number.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: textFontSize,  // Responsive text font size
                    ),
                    textAlign: TextAlign.center,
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
