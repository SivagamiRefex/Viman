import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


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




  _debounce = Timer(const Duration(milliseconds: 600), () {
    if (_hostSearchController.text.length >= 3) {
      fetchHosts(2, _hostSearchController.text);
    } else {
      setState(() {
        _filteredHosts = []; // Clear filtered hosts if query length < 3
      });
    }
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


  void _applyIdFormatRestrictions(String idType) {
    if (idType == 'Aadhar Card') {
      _idNumberController.text = '';
      _idNumberController.clear();
      _idNumberController.addListener(() {
        if (_idNumberController.text.length > 12) {
          _idNumberController.text = _idNumberController.text.substring(0, 12);
        }
      });
    } else if (idType == 'PAN Card' || idType == 'Voter ID') {
      _idNumberController.text = '';
      _idNumberController.clear();
      _idNumberController.addListener(() {
        if (_idNumberController.text.length > 10) {
          _idNumberController.text = _idNumberController.text.substring(0, 10);
        }
      });
    } else if (idType == 'Driving Licence') {
      _idNumberController.text = '';
      _idNumberController.clear();
      _idNumberController.addListener(() {
        if (_idNumberController.text.length > 16) {
          _idNumberController.text = _idNumberController.text.substring(0, 16);
        }
      });
    } else {
      _idNumberController.clear();
    }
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
  return Scaffold(
    appBar: AppBar(
      title: Image.asset('assets/LOGO_Refex.png', height: 40),
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
    ),
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: GlobalKey<FormState>(),
          child: Column(
            children: [
              if (_capturedImage != null)
                Image.memory(_capturedImage!, width: 100, height: 100, fit: BoxFit.cover), // Show captured image
              ElevatedButton(
                onPressed: () async {
                  // Navigate to camera function
                  final image = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CameraFunction(onImageCaptured: _onImageCaptured)),
                  );
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min, // Make sure the button size is not too large
                  children: [
                    Icon(Icons.camera_alt), // You can change the icon as per your preference
                    SizedBox(width: 8), // Add some space between the icon and text
                    Text('Take Picture'),
                  ],
                ),
              ),
              TextFormField(
                controller: _visitorNameController,
                decoration: const InputDecoration(labelText: 'Visitor Name', prefixIcon: Icon(Icons.person_outline)),
              ),
              TextFormField(
                controller: _visitorEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email)),
              ),
              TextFormField(
                controller: _visitorCompanyNameController,
                decoration: const InputDecoration(labelText: 'Company Name', prefixIcon: Icon(Icons.apartment)),
              ),
              TextFormField(
                controller: _visitorOfficeLocationController,
                decoration: const InputDecoration(labelText: 'Company Location', prefixIcon: Icon(Icons.location_on)),
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'ID Proof Type', prefixIcon: Icon(Icons.perm_identity)),
                value: _selectedIdProof,
                items: _idProofTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedIdProof = value;
                    _applyIdFormatRestrictions(value!);
                  });
                },
              ),
              TextFormField(
                controller: _idNumberController,
                decoration: const InputDecoration(labelText: 'ID Number', prefixIcon: Icon(Icons.confirmation_number)),
                keyboardType: TextInputType.text,
              ),
              TextFormField(
                controller: _hostSearchController,
                readOnly: _selectedHost != null, // Disable typing if a host is selected
                decoration: InputDecoration(
                  labelText: _selectedHost != null
                      ? 'Host selected: Click "X" to change'
                      : 'Enter The First 3 Letters Of The Host Name',
                  prefixIcon: const Icon(Icons.person_2),
                  suffixIcon: _selectedHost != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: _clearSelectedHost,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              if (_hostSearchController.text.length >= 3 && _filteredHosts.isNotEmpty)
                Container(
                  height: 200,
                  child: ListView.builder(
                    itemCount: _filteredHosts.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(_filteredHosts[index].name),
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
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Visit Type',
                  prefixIcon: Icon(Icons.assignment),
                ),
                value: _selectedVisitType,
                items: _visitTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedVisitType = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              if (_isFormComplete()) // Conditionally show the button
                ElevatedButton(
                  onPressed: () {
                    if (_isFormComplete()) {
                      _insertVisitorHostData(); // Call the function to insert data
                      _submitForm(); // Call the function to submit the form
                    } else {
                      _showAlertDialog();
                    }
                  },
                  child: const Text('Submit'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}


// Helper function to check if the form is complete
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


