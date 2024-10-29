import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:intl/intl.dart';

// Import form activities
import '../new_visitor/formactivity/DiscussionFormActivity.dart';
import '../new_visitor/formactivity/VendorFormActivity.dart';
import '../new_visitor/formactivity/InterviewFormActivity.dart';

class VisitTypeScreen extends StatefulWidget {
  final String phoneNumber;

  VisitTypeScreen({required this.phoneNumber});

  @override
  _VisitTypeScreenState createState() => _VisitTypeScreenState();
}

class _VisitTypeScreenState extends State<VisitTypeScreen> {
  Office? _selectedOffice;
  Host? _selectedHost;
  String? _selectedVisitType;
  TextEditingController _hostSearchController = TextEditingController();
  Timer? _debounce;
  bool _isSelectionMade = false;

  List<Office> _offices = [];
  List<Host> _hosts = [];
  List<Host> _filteredHosts = [];
  final List<String> _visitTypes = ['Visitor', 'Vendor', 'Government Official / VIP'];

  int? _visitorId;
  int? _hostId;

  @override
  void initState() {
    super.initState();
    fetchOffices();
    _hostSearchController.addListener(_onHostSearchChanged);
    fetchVisitorId();
  }

  @override
  void dispose() {
    _hostSearchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> fetchVisitorId() async {
    try {
      final response = await http.get(Uri.parse('https://viman.refex.group/api/getIdbyphone/${Uri.encodeComponent(widget.phoneNumber)}'));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _visitorId = data['results']['visitor_id'];
          print('Visitor ID: $_visitorId');
        });
      } else {
        throw Exception('Failed to load visitor ID');
      }
    } catch (e) {
      print('Error fetching visitor ID: $e');
    }
  }

  Future<void> fetchOffices() async {
    final response = await http.get(Uri.parse('https://viman.refex.group/api/offices'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        _offices = data.map((json) => Office.fromJson(json)).toList();
      });
    } else {
      throw Exception('Failed to load offices');
    }
  }



Future<void> fetchHosts(int officeId, String query) async {
  if (!_isSelectionMade) {
    final response = await http.get(Uri.parse('https://viman.refex.group/api/hosts/office/$officeId?query=$query'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        _hosts = data.map((json) => Host.fromJson(json)).toList();
        _filteredHosts = _hosts.where((host) => host.name.toLowerCase().startsWith(query.toLowerCase())).toList();
      });
    } else {
      throw Exception('Failed to load hosts');
    }
  }
}

void _onHostSearchChanged() {
  if (_debounce?.isActive ?? false) _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 500), () {
    if (_selectedOffice != null && _hostSearchController.text.length >= 3) {
      fetchHosts(_selectedOffice!.id, _hostSearchController.text);
    } else {
      setState(() {
        _filteredHosts = [];
      });
    }
  });
}

void _clearSelectedHost() {
  setState(() {
    _selectedHost = null;
    _hostId = null;
    _hostSearchController.clear();
    _isSelectionMade = false; // Reset the flag
    _filteredHosts = [];
  });
}


int? _generatedToken;

Future<void> _insertVisitorHostData() async {
  if (_visitorId != null && _hostId != null) {
    _generatedToken = _generateRandomToken(); // Generate the token here

    String visitorProcessStart = DateFormat('HH:mm:ss').format(DateTime.now());

    try {
      Map<String, dynamic> data = {
        'visitor_id': _visitorId,
        'host_id': _hostId,
        'is_approved': '1',
        'token': _generatedToken.toString(), // Use the same token here
        'host_reject': '0',
        'purpose_of_visit': _selectedVisitType,
        'date': DateTime.now().toIso8601String(), // Capture current date
        'visitor_process_start': visitorProcessStart, // Current time for visitor process
      };

      // Send the data to the API
      final response = await http.post(
        Uri.parse('https://viman.refex.group/api/visitors'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        print('Visitor and Host data inserted successfully');
        _navigateToFormActivity(); // Navigate after successfully inserting data
      } else {
        print('Failed to insert visitor and host data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error inserting visitor and host data: $e');
    }
  }
}

void _navigateToFormActivity() {
  // Ensure the token has been generated before navigating
 

  // Navigate to the correct form based on the selected visit type
  if (_selectedVisitType == 'Visitor') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InterviewFormActivity(
          phoneNumber: widget.phoneNumber,
          token: _generatedToken!, // Pass the generated token as int
        ),
      ),
    );
  } else if (_selectedVisitType == 'Vendor') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VendorFormActivity(
          phoneNumber: widget.phoneNumber,
          token: _generatedToken!, // Pass the generated token as int
        ),
      ),
    );
  } else if (_selectedVisitType == 'Government Official / VIP') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DiscussionFormActivity(
          phoneNumber: widget.phoneNumber,
          token: _generatedToken!, // Pass the generated token as int
        ),
      ),
    );
  }
}

// Token generation method
int _generateRandomToken() {
  final random = Random();
  return random.nextInt(900000) + 100000; // Generates a 6-digit random number
}


@override
Widget build(BuildContext context) {
  print('Email in VisitTypeScreen: ${widget.phoneNumber}'); // Print email in terminal

  return Scaffold(
    appBar: AppBar(
      title: Image.asset('assets/LOGO_Refex.png', height: 40),
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          // Handle back action
        },
      ),
    ),
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<Office>(
              decoration: InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.location_on),
              ),
              value: _selectedOffice,
              onChanged: (Office? newValue) {
                setState(() {
                  _selectedOffice = newValue;
                  if (newValue != null) {
                    _hostSearchController.clear();
                    _hosts = [];
                    _filteredHosts = [];
                    _selectedHost = null;
                    _isSelectionMade = false; // Reset the flag
                  }
                  _selectedVisitType = null;
                });
              },
              items: _offices.map((Office office) {
                return DropdownMenuItem<Office>(
                  value: office,
                  child: Text(office.officeName),
                );
              }).toList(),
            ),
            if (_selectedOffice != null) ...[
              SizedBox(height: 20),
              TextFormField(
                controller: _hostSearchController,
                decoration: InputDecoration(
                  labelText: 'Enter The First 3 Letters Of The Host Name.',
                  prefixIcon: Icon(Icons.person),
                  suffixIcon: _selectedHost != null
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: _clearSelectedHost,
                        )
                      : null,
                ),
                onChanged: (value) {
                  _onHostSearchChanged();
                },
              ),
              SizedBox(height: 10),
              if (_filteredHosts.isNotEmpty)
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
                            _hostSearchController.text = _selectedHost!.name; // Update the text field
                            _filteredHosts = []; // Clear the filtered hosts list
                            _hostId = _selectedHost!.id; // Set host ID
                            _isSelectionMade = true; // Set the flag
                            print('Host ID: $_hostId'); // Print Host ID
                          });
                        },
                      );
                    },
                  ),
                ),
              if (_selectedHost != null) ...[
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(8.0),
                  margin: EdgeInsets.only(bottom: 16.0),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedHost!.name,
                        style: TextStyle(color: Colors.white, fontSize: 16.0),
                      ),
                      IconButton(
                        icon: Icon(Icons.clear, color: Colors.white),
                        onPressed: _clearSelectedHost,
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 20),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Visit Type',
                  prefixIcon: Icon(Icons.assignment),
                ),
                value: _selectedVisitType,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedVisitType = newValue;
                  });
                },
                items: _visitTypes.map((String visitType) {
                  return DropdownMenuItem<String>(
                    value: visitType,
                    child: Text(visitType),
                  );
                }).toList(),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  if (_selectedOffice != null &&
                      _selectedHost != null &&
                      _selectedVisitType != null) {
                    _navigateToFormActivity();
                    _insertVisitorHostData(); // Insert visitor and host data
                  } else {
                    // Show an error message if any field is not selected
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select all fields')),
                    );
                  }
                },
                child: Text('Next'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, // Background color
                  foregroundColor: Colors.white, // Text color
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
}

class Office {
  final int id;
  final String officeName;

  Office({
    required this.id,
    required this.officeName,
  });

  factory Office.fromJson(Map<String, dynamic> json) {
    return Office(
      id: json['id'],
      officeName: json['office_name'],
    );
  }
}

class Host {
  final int id;
  final String name;

  Host({
    required this.id,
    required this.name,
  });
  factory Host.fromJson(Map<String, dynamic> json) {
    return Host(
      id: json['host_id'],
      name: json['name'],
    );
  }
}