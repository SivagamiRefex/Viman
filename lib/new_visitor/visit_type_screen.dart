import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:flutter/services.dart';
import 'camera_function.dart';
import 'nda_form.dart';


class VisitTypeScreen extends StatefulWidget {
  final String phoneNumber;


  VisitTypeScreen({required this.phoneNumber});


  @override
  _VisitTypeScreenState createState() => _VisitTypeScreenState();
}


class _VisitTypeScreenState extends State<VisitTypeScreen> {


  Uint8List? _capturedImage;
  Uint8List? _imageBytes;
 
  Host? _selectedHost;
  String? _selectedVisitType;
   Timer? _debounce;
String? _errorText; 


String? _selectedIdProof;
  final TextEditingController _hostSearchController = TextEditingController();
 
  final TextEditingController _visitorNameController = TextEditingController();
  final TextEditingController _visitorEmailController = TextEditingController();
  final TextEditingController _visitorCompanyNameController = TextEditingController();
  final TextEditingController _visitorOfficeLocationController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  bool _isSelectionMade = false;
  List<Host> _hosts = [];
  List<Host> _filteredHosts = [];
  final List<String> _visitTypes = ['Visitor', 'Vendor', 'Government Official / VIP'];
  final List<String> _idProofTypes = ['Aadhar Card', 'PAN Card', 'Voter ID', 'Driving Licence', 'Other'];


  int? _visitorId;
  int? _hostId;


  Future<void> fetchVisitorId() async {
    try {
      final response = await http.get(Uri.parse('https://viman.refex.group/api/getIdbyphone/${Uri.encodeComponent(widget.phoneNumber)}'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _visitorId = data['results']['visitor_id'];
        });
      } else {
        throw Exception('Failed to load visitor ID');
      }
    } catch (e) {
      print('Error fetching visitor ID: $e');
    }
  }


@override
  void initState() {
    super.initState();
    _hostSearchController.addListener(_onHostSearchChanged);
    fetchVisitorId();
  }


  @override
  void dispose() {
    _hostSearchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

 void _onEmailChanged(String value) {
  // Cancel any existing timer
  if (_debounce?.isActive ?? false) _debounce!.cancel();

  // Start a new timer
  _debounce = Timer(const Duration(seconds: 2), () {
    if (value.isEmpty) {
      setState(() {
        _errorText = 'Email address is required';
      });
    } else {
      const emailPattern =
          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
      final regex = RegExp(emailPattern);

      if (!regex.hasMatch(value)) {
        setState(() {
          _errorText = 'Invalid email format. Example: user@example.com';
        });
      } else {
        // Additional domain validation
        final parts = value.split('@');
        if (parts.length != 2) {
          setState(() {
            _errorText = 'Invalid email format: Missing "@" or domain';
          });
        } else {
          final domain = parts[1]; // Domain part after '@'

          // Check if the domain has a dot
          if (!domain.contains('.')) {
            setState(() {
              _errorText = 'Email domain must include a "." (e.g., example.com)';
            });
          } else {
            // Check if the domain and top-level domain are valid
            final domainParts = domain.split('.');
            if (domainParts.length < 2 ||
                domainParts.any((part) => part.isEmpty || part.length < 2)) {
              setState(() {
                _errorText = 'Invalid domain format. Example: example.com';
              });
            } else {
              // Clear the error if everything is valid
              setState(() {
                _errorText = null;
              });
            }
          }
        }
      }
    }
  });
}

  Future<void> fetchHosts(int officeId, String query) async {
    final response = await http.get(Uri.parse('https://viman.refex.group/api/hosts/office/$officeId?query=$query'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        _hosts = data.map((json) => Host.fromJson(json)).toList();
        // Filter hosts based on the search query
        _filteredHosts = _hosts.where((host) => host.name.toLowerCase().startsWith(query.toLowerCase())).toList();
      });
    } else {
      throw Exception('Failed to load hosts');
    }
  }

void _onHostSearchChanged() {
  if (_selectedHost != null) {
    return;
  }

  if (_debounce?.isActive ?? false) _debounce!.cancel();

  _debounce = Timer(const Duration(milliseconds: 1200), () {
    fetchHosts(2, _hostSearchController.text);
  });
}


void _clearSelectedHost() {
    setState(() {
      _selectedHost = null;
      _hostSearchController.clear();
      _isSelectionMade = false;
      _filteredHosts = []; // Reset filtered hosts
    });
  }

void _onImageCaptured(Uint8List? imageBytes) {
    setState(() {
      _capturedImage = imageBytes;
      _imageBytes = imageBytes;
    });
  }

// Define a global variable to hold the currently active listener
VoidCallback? _currentIdRestrictListener;

void _applyIdFormatRestrictions(String idType) {
  // Clear the controller text
  _idNumberController.clear();

  // Remove the existing listener if one exists
  if (_currentIdRestrictListener != null) {
    _idNumberController.removeListener(_currentIdRestrictListener!);
  }

  // Assign the appropriate restriction
  int maxLength;
  switch (idType) {
    case 'Aadhar Card':
      maxLength = 12;
      break;
    case 'PAN Card':
    case 'Voter ID':
      maxLength = 10;
      break;
    case 'Driving Licence':
      maxLength = 16;
      break;
    default:
      maxLength = 50; // Default maximum length for "Other"
  }

  // Define the new listener
  _currentIdRestrictListener = () {
    if (_idNumberController.text.length > maxLength) {
      _idNumberController.text = _idNumberController.text.substring(0, maxLength);
      _idNumberController.selection = TextSelection.fromPosition(
        TextPosition(offset: _idNumberController.text.length),
      );
    }
  };

  // Add the new listener
  _idNumberController.addListener(_currentIdRestrictListener!);
}

Future<void> _submitForm() async {
 {
String base64Image = base64Encode(_imageBytes!);
      Map<String, dynamic> formData = {
        'name': _visitorNameController.text,
        'email': _visitorEmailController.text,
        'company_name': _visitorCompanyNameController.text,
        'company_location': _visitorOfficeLocationController.text,
        'photo': base64Image,
        'id_proof_type': _selectedIdProof,
        'id_proof_no': _idNumberController.text,
      };


      String apiUrl = 'https://viman.refex.group/api/visitors_master/updateByPhone/${widget.phoneNumber}';

try {
        http.Response response = await http.put(
          Uri.parse(apiUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(formData),
        );

if (response.statusCode == 200) {
          print('Data successfully submitted');


        } else {
          print('Failed to submit data: ${response.statusCode}');
        }
      } catch (e) {
        print('Error submitting data: $e');
      }
    }
  }

  int? _generatedToken;


Future<void> _insertVisitorHostData() async {
  if (_visitorId != null && _hostId != null && _selectedVisitType != null) {
    _generatedToken = _generateRandomToken();


    String visitorProcessStart = DateFormat('HH:mm:ss').format(DateTime.now());

// Show loading dialog with a message
showDialog(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(),
          SizedBox(height: 20), // Space between spinner and text
Text(
  'Please wait while we create your entry...',
  style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w900,  // Thicker bold
    color: Colors.white,         // White text color
  ),
),

        ],
      ),
    );
  },
);


    try {
      Map<String, dynamic> data = {
        'visitor_id': _visitorId!,
        'host_id': _hostId!,
        'is_approved': '1',
        'token': _generatedToken.toString(),
        'host_reject': '0',
        'purpose_of_visit': _selectedVisitType ?? 'Unknown',
        'date': DateTime.now().toIso8601String(),
        'visitor_process_start': visitorProcessStart,
      };


      final response = await http.post(
        Uri.parse('https://viman.refex.group/api/visitors'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );


   
      Navigator.pop(context);


      if (response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        print('Response Body: $responseBody');


        if (responseBody['status'] == true && responseBody['status_code'] == 201) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NDAFormPage(phoneNumber: widget.phoneNumber, token: _generatedToken!),
            ),
          );
        } else {
          print('Failed to insert visitor and host data: ${responseBody['message']}');
        }
      } else {
        print('Failed to insert visitor and host data: ${response.statusCode}');
      }
    } catch (e) {
      // Close the loading dialog if there's an error
      Navigator.pop(context);
      print('Error inserting visitor and host data: $e');
    }
  } else {
    print('Visitor ID or Host ID is null. Cannot proceed with insertion.');
  }
}


  int _generateRandomToken() {
    final random = Random();
    return random.nextInt(900000) + 100000;
  }


 @override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async {
      // Prevent navigation back
      return false;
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
                'Enter Your Details',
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
    
   
body:Stack(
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

SingleChildScrollView(
  
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: Form(
      key: GlobalKey<FormState>(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
if (_capturedImage != null)
  Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: Image.memory(
        _capturedImage!,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
      ),
    ),
  ),
const SizedBox(height: 10),

// Camera Icon Button
Center(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ElevatedButton(
        onPressed: () async {
          // Navigate to camera function
          final image = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CameraFunction(onImageCaptured: _onImageCaptured),
            ),
          );

          if (image != null) {
            setState(() {
              _capturedImage = image; // Save the captured image
            });
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal, // Background color
          shape: const CircleBorder(), // Circular shape
          padding: const EdgeInsets.all(20), // Inner padding for the icon
          elevation: 5, // Add elevation for a shadow effect
        ),
        child: const Icon(
          Icons.camera_alt, // Camera icon
          color: Colors.white, // Icon color
          size: 30, // Icon size
        ),
      ),
      const SizedBox(height: 8),
      if (_capturedImage == null) // Show text only if no image is captured
        const Text(
          'Snap Your Selfie 📸',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
    ],
  ),
),
          const SizedBox(height: 20),
          const SizedBox(height: 20),
          // Visitor Name

_buildTextField(
  controller: _visitorNameController,
  label: 'Visitor Name',
  icon: Icons.person_outline,
  isMandatory: true, // Mark as mandatory
  validator: (value) =>
      value == null || value.isEmpty ? 'Please enter the visitor name' : null,
),

          const SizedBox(height: 10),
          // Email Address
_buildTextField(
  controller: _visitorEmailController,
  label: 'Email Address',
  icon: Icons.email,
  keyboardType: TextInputType.emailAddress,
  isMandatory: true, // Mark as mandatory
  errorText: _errorText,
  onChanged: _onEmailChanged,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email address';
    }
    const emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    final regex = RegExp(emailPattern);
    if (!regex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  },
),

          const SizedBox(height: 10),
          // Company Name
          _buildTextField(
            controller: _visitorCompanyNameController,
            label: 'Company Name',
            icon: Icons.apartment,
          ),
          const SizedBox(height: 10),
          // Company Location
          _buildTextField(
            controller: _visitorOfficeLocationController,
            label: 'Company Location',
            icon: Icons.location_on,
          ),
          const SizedBox(height: 10),
          // ID Proof Type
_buildDropdownField(
  value: _selectedIdProof,
  label: 'ID Proof Type',
  icon: Icons.perm_identity,
  items: _idProofTypes,
  hintText: 'Select your ID proof', // Hint for better guidance
  onChanged: (value) {
    setState(() {
      _selectedIdProof = value;
      _applyIdFormatRestrictions(value!);
    });
  },
),
          const SizedBox(height: 10),
          // ID Number
          _buildTextField(
            controller: _idNumberController,
            label: 'ID Number',
            icon: Icons.confirmation_number,
          ),
          const SizedBox(height: 10),
          // Host Search
         _buildTextField(
  controller: _hostSearchController,
  label: _selectedHost != null
      ? 'Host selected: Click "X" to change'
      : 'Enter The First 3 Letters Of The Host Name',
  icon: Icons.person_2,
  suffixIcon: _selectedHost != null
      ? IconButton(
          icon: const Icon(Icons.clear),
          onPressed: _clearSelectedHost,
        )
      : null,
  readOnly: _selectedHost != null,
),
const SizedBox(height: 10),
if (_hostSearchController.text.length >= 3 && _filteredHosts.isNotEmpty)
  Container(
    height: 200,
    decoration: BoxDecoration(
      color: Colors.white, // Set the background color to white
      border: Border.all(color: Colors.grey), // Optional: Add a border
      borderRadius: BorderRadius.circular(8), // Optional: Add rounded corners
    ),
    child: ListView.builder(
      itemCount: _filteredHosts.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(
            _filteredHosts[index].name,
            style: TextStyle(color: Colors.black), // Ensure text is visible
          ),
          onTap: () {
            setState(() {
              _selectedHost = _filteredHosts[index];
              _hostSearchController.text = _selectedHost!.name;
              _filteredHosts = [];
              _hostId = _selectedHost!.id;
              _isSelectionMade = true;
            });
          },
        );
      },
    ),
  ),

          const SizedBox(height: 20),
          // Visit Type
_buildDropdownField(
  value: _selectedVisitType,
  label: 'Visit Type',
  icon: Icons.assignment,
  items: _visitTypes,
  hintText: 'Select the type of visit', // Hint for better guidance
  onChanged: (value) {
    setState(() {
      _selectedVisitType = value;
    });
  },
),
          const SizedBox(height: 20),
          // Submit Button
          if (_isFormComplete())
            Center(
              child: ElevatedButton(
                onPressed: () {
                  if (_isFormComplete()) {
                    _insertVisitorHostData();
                    _submitForm();
                  } else {
                    _showAlertDialog();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    ),
  ),

),
  ], 
  ),
    ),
  );
}

Widget _buildTextField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  String? errorText,
  void Function(String)? onChanged,
  Widget? suffixIcon,
  String? Function(String?)? validator,
  bool isMandatory = false, // New parameter to mark the field as mandatory
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final isTablet = constraints.maxWidth > 600; // Adjust for tablet screens
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10), // Add spacing around the field
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 18 : 16, // Larger font for tablets
                    fontWeight: FontWeight.w600, // Semi-bold for a cleaner look
                    color: Colors.teal, // Use a modern color
                  ),
                ),
                if (isMandatory)
                  const Text(
                    ' *',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red, // Red color for mandatory indication
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6), // Small spacing between label and field
            TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              readOnly: readOnly,
              style: TextStyle(
                fontSize: isTablet ? 18 : 16, // Adjust text size for tablets
                color: Colors.black, // Text color for input
              ),
              decoration: InputDecoration(
                hintText: '$label', // Add a helpful placeholder
                prefixIcon: Icon(icon, color: Colors.teal), // Modern icon color
                suffixIcon: suffixIcon,
                errorText: errorText,
                filled: true,
                fillColor: Colors.grey[200], // Light grey background for the field
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 20 : 16,
                  vertical: isTablet ? 16 : 12,
                ), // Adjust padding for tablet screens
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2), // Focus border
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 1), // Default border
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2), // Error border
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2), // Error focus border
                ),
              ),
              onChanged: onChanged,
              validator: validator,
            ),
          ],
        ),
      );
    },
  );
}


Widget _buildDropdownField({
  required String? value,
  required String label,
  required IconData icon,
  required List<String> items,
  required void Function(String?) onChanged,
  String? hintText, // Added hintText for better guidance
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final isTablet = constraints.maxWidth > 600; // Adjust for tablet screens
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10), // Add spacing
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 18 : 16, // Larger font for tablets
                fontWeight: FontWeight.w600,
                color: Colors.teal, // Modern label color
              ),
            ),
            const SizedBox(height: 6), // Spacing between label and dropdown
            DropdownButtonFormField<String>(
              value: value,
              hint: hintText != null
                  ? Text(
                      hintText,
                      style: TextStyle(
                        fontSize: isTablet ? 16 : 14, // Adjust font size for tablets
                        color: Colors.black, // Changed hint text color to black
                      ),
                    )
                  : null,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 20 : 16,
                  vertical: isTablet ? 16 : 12,
                ), // Adjust padding for tablets
                prefixIcon: Icon(icon, color: Colors.teal), // Icon styling
                filled: true,
                fillColor: Colors.grey[200], // Light grey dropdown background
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 1),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
              dropdownColor: Colors.white, // Dropdown background color
              items: items.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: isTablet ? 16 : 14, // Adjust item font size for tablets
                      color: Colors.black, // Text color for dropdown items
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ],
        ),
      );
    },
  );
}

bool _isFormComplete() {
  return _visitorNameController.text.isNotEmpty &&
      _visitorEmailController.text.isNotEmpty &&
      _visitorCompanyNameController.text.isNotEmpty &&
      _visitorOfficeLocationController.text.isNotEmpty &&
      _selectedIdProof != null &&
      _idNumberController.text.isNotEmpty &&
      _selectedHost != null &&
      _selectedVisitType != null &&
      _capturedImage != null;
}


// Function to show alert dialog if any field is missing
void _showAlertDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Incomplete Form'),
        content: const Text('Please fill in all fields and take a picture before submitting.'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}


}

class Host {
  final int id;
  final String name;


  Host({required this.id, required this.name});


  factory Host.fromJson(Map<String, dynamic> json) {
    return Host(
      id: json['host_id'] ?? 0,
      name: json['name'] ?? 'Unknown',
    );
  }
}


class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(), // Converts text to uppercase
      selection: newValue.selection,
    );
  }
}


