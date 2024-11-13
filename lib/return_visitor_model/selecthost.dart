import 'dart:convert';
import 'dart:math';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


import 'returning_visitor_nda.dart';


class Host {
  final int id;
  final String name;
  final String department;


  Host({
    required this.id,
    required this.name,
    required this.department,
  });


  factory Host.fromJson(Map<String, dynamic> json) {
    return Host(
      id: json['host_id'],
      name: json['name'],
      department: json['department'],
    );
  }
}


class SelectHostPage extends StatefulWidget {
  final int visitorId;
  final String phone;


  SelectHostPage({required this.visitorId, required this.phone});


  @override
  _SelectHostPageState createState() => _SelectHostPageState();
}


class _SelectHostPageState extends State<SelectHostPage> {
  List<Host> hosts = [];
  List<Host> filteredHosts = [];


  @override
  void initState() {
    super.initState();
    fetchData();
  }


  Future<void> fetchData() async {
    final response = await http.get(Uri.parse('https://viman.refex.group/api/hosts'));


    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body)['results'];
      setState(() {
        hosts = data.map((json) => Host.fromJson(json)).toList();
      });
    } else {
      throw Exception('Failed to load data');
    }
  }


  void filterHosts(String query) {
    if (query.length >= 3) {
      setState(() {
        filteredHosts = hosts.where((host) => host.name.toLowerCase().contains(query.toLowerCase())).toList();
      });
    } else {
      setState(() {
        filteredHosts.clear();
      });
    }
  }


  void showConfirmationDialog(BuildContext context, Host host) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmation'),
        content: Text('Confirm you came here to visit ${host.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close confirmation dialog
              await showPurposeOfVisitDialog(context, host);
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }


  Future<void> showPurposeOfVisitDialog(BuildContext context, Host host) async {
    String? selectedPurpose;


    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Purpose of Visit'),
        content: DropdownButtonFormField<String>(
          value: selectedPurpose,
          onChanged: (value) {
            selectedPurpose = value;
          },
          items: [
            DropdownMenuItem(value: 'Visitor', child: Text('Visitor')),
            DropdownMenuItem(value: 'Vendor', child: Text('Vendor')),
            DropdownMenuItem(value: 'Government Official / VIP', child: Text('Government Official / VIP')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (selectedPurpose != null) {
                Navigator.of(context).pop(); // Close purpose of visit dialog
                _showLoadingDialog(context); // Show loading dialog
                insertVisitor(host.id, selectedPurpose!); // Start insertion
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please select a purpose of visit')),
                );
              }
            },
            child: Text('Proceed'),
          ),
        ],
      ),
    );
  }


  Future<void> insertVisitor(int hostId, String purposeOfVisit) async {
    String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String visitorProcessStart = DateFormat('HH:mm:ss').format(DateTime.now());
    int randomToken = _generateRandomToken();


    final response = await http.post(
      Uri.parse('https://viman.refex.group/api/visitors'),
      body: {
        'host_id': hostId.toString(),
        'visitor_id': widget.visitorId.toString(),
        'is_approved': '1',
        'token': randomToken.toString(),
        'host_reject': '0',
        'check_in': DateTime.now().toLocal().toString().split('.')[0],
        'date': currentDate,
        'purpose_of_visit': purposeOfVisit,
        'visitor_process_start': visitorProcessStart,
      },
    );


    Navigator.of(context).pop(); // Close loading dialog


    if (response.statusCode == 201) {
      print('Visitor inserted successfully.');
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => NDAFormPage(phone: widget.phone, token: randomToken),
      ));
    } else {
      print('Failed to insert visitor.');
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => NDAFormPage(phone: widget.phone, token: randomToken),
      ));
    }
  }


  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text("Creating Visitor Entry..."),
          ],
        ),
      ),
    );
  }


  int _generateRandomToken() {
    final random = Random();
    return random.nextInt(900000) + 100000; // Generates a 6-digit random number
  }


  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/Enter-Email.jpg',
              fit: BoxFit.cover,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: isLargeScreen ? Alignment.centerRight : Alignment.center,
                child: Padding(
                  padding: EdgeInsets.only(top: isLargeScreen ? 200.0 : 100.0, right: isLargeScreen ? 100.0 : 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: constraints.maxWidth < 800 ? double.infinity : 400,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: TextField(
                          onChanged: filterHosts,
                          decoration: InputDecoration(
                            hintText: 'Search by name (min 3 characters)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.0),
                              borderSide: BorderSide(color: Colors.grey, width: 1.0),
                            ),
                            prefixIcon: Icon(Icons.search, color: Colors.grey),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Expanded(
                        child: filteredHosts.isEmpty
                            ? Center(
                                child: Text('Enter at least 3 characters to search'),
                              )
                            : ListView.builder(
                                itemCount: filteredHosts.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () => showConfirmationDialog(context, filteredHosts[index]),
                                    child: Container(
                                      padding: EdgeInsets.all(8.0),
                                      margin: EdgeInsets.symmetric(vertical: 4.0),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        borderRadius: BorderRadius.circular(8.0),
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                      child: constraints.maxWidth >= 600
                                          ? Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  'Name: ${filteredHosts[index].name}',
                                                  style: TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                Text('Department: ${filteredHosts[index].department}'),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Name: ${filteredHosts[index].name}',
                                                  style: TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                SizedBox(height: 4),
                                                Text('Department: ${filteredHosts[index].department}'),
                                              ],
                                            ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
