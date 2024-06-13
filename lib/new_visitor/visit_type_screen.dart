import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: VisitTypeScreen(),
    );
  }
}

class VisitTypeScreen extends StatefulWidget {
  @override
  _VisitTypeScreenState createState() => _VisitTypeScreenState();
}

class _VisitTypeScreenState extends State<VisitTypeScreen> {
  Office? _selectedOffice;
  Host? _selectedHost;
  String? _selectedVisitType;

  List<Office> _offices = [];
  List<Host> _hosts = [];
  final List<String> _visitTypes = ['Interview', 'Vendor', 'Discussion'];

  @override
  void initState() {
    super.initState();
    fetchOffices();
  }

  Future<void> fetchOffices() async {
    final response = await http.get(Uri.parse('http://192.168.1.100:3001/api/offices'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        _offices = data.map((json) => Office.fromJson(json)).toList();
        if (_offices.isNotEmpty) {
          _selectedOffice = _offices[0];
          fetchHosts(_selectedOffice!.id);
        }
      });
    } else {
      throw Exception('Failed to load offices');
    }
  }

  Future<void> fetchHosts(int officeId) async {
    final response = await http.get(Uri.parse('http://192.168.1.100:3001/api/hosts/office/$officeId'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        _hosts = data.map((json) => Host.fromJson(json)).toList();
        if (_hosts.isNotEmpty) {
          _selectedHost = _hosts[0];
        }
      });
    } else {
      throw Exception('Failed to load hosts');
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: Padding(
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
                    fetchHosts(newValue.id);
                  }
                });
              },
              items: _offices.map((Office office) {
                return DropdownMenuItem<Office>(
                  value: office,
                  child: Text(office.officeName),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<Host>(
              decoration: InputDecoration(
                labelText: 'Host',
                prefixIcon: Icon(Icons.person),
              ),
              value: _selectedHost,
              onChanged: (Host? newValue) {
                setState(() {
                  _selectedHost = newValue;
                });
              },
              items: _hosts.map((Host host) {
                return DropdownMenuItem<Host>(
                  value: host,
                  child: Text(host.name),
                );
              }).toList(),
            ),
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
                // Handle next action
              },
              child: Text('Next'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // Background color
                foregroundColor: Colors.white, // Text color
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ],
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
