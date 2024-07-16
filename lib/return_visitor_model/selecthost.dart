import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../new_visitor/nda_form.dart';


class Host {
  final int id;
  final String name;
  final String email;
  final String department;


  Host({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });


  factory Host.fromJson(Map<String, dynamic> json) {
    return Host(
      id: json['host_id'],
      name: json['name'],
      email: json['email'],
      department: json['department'],
    );
  }
}


class SelectHostPage extends StatefulWidget {
  final int visitorId;


  SelectHostPage({required this.visitorId});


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
    final response = await http.get(Uri.parse('http://192.168.1.100:3001/api/hosts'));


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
          DropdownMenuItem(value: 'Interview', child: Text('Interview')),
          DropdownMenuItem(value: 'Discussion', child: Text('Discussion')),
          DropdownMenuItem(value: 'Vendor', child: Text('Vendor')),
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
              insertVisitor(host.id, host.email, selectedPurpose!);
              Navigator.of(context).pop(); // Close purpose of visit dialog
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

Future<void> insertVisitor(int hostId, String hostEmail, String purposeOfVisit) async {
  String currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  final response = await http.post(
    Uri.parse('http://192.168.1.100:3001/api/visitors'),
    body: {
      'host_id': hostId.toString(),
      'visitor_id': widget.visitorId.toString(),
      'is_approved': '0',
      'host_reject': '0',
      'check_in': DateTime.now().toLocal().toString().split('.')[0],
      'date': currentDate,
      'purpose_of_visit': purposeOfVisit, // Insert purpose of visit here
    },
  );

  if (response.statusCode == 200) {
    print('Visitor inserted successfully.');
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => NDAFormPage(email: hostEmail),
    ));
  } else {
    print('Failed to insert visitor.');
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => NDAFormPage(email: hostEmail),
    ));
  }
}


  @override
  Widget build(BuildContext context) {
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
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                                              Text('Email: ${filteredHosts[index].email}'),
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
                                              Text('Email: ${filteredHosts[index].email}'),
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
              );
            },
          ),
        ],
      ),
    );
  }
}



