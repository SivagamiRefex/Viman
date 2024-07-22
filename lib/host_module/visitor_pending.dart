import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class VisitorPendingPage extends StatefulWidget {
  final String? hostId;

  VisitorPendingPage({required this.hostId});

  @override
  _VisitorPendingPageState createState() => _VisitorPendingPageState();
}

class _VisitorPendingPageState extends State<VisitorPendingPage> {
  List<dynamic> _visitors = [];
  late Timer _timer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPendingVisitors();
    _startTimer();
  }

  @override
  void dispose() {
    super.dispose();
    _stopTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 45), (timer) {
      _fetchPendingVisitors();
    });
  }

  void _stopTimer() {
    _timer.cancel();
  }

Future<void> _fetchPendingVisitors() async {
  final String url = 'http://192.168.1.100:3001/api/scheduled-visitors/pending/${widget.hostId}';
  print('Fetching data from URL: $url');
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    try {
      final responseData = json.decode(response.body);
      
      // If the response is a map, extract the relevant data
      if (responseData is Map<String, dynamic> && responseData.containsKey('results')) {
        setState(() {
          // Reverse the order to display new entries first
          _visitors = List.from(responseData['results']).reversed.toList();
          _isLoading = false;
        });
      } else if (responseData is List) {
        setState(() {
          // Reverse the order to display new entries first
          _visitors = List.from(responseData).reversed.toList();
          _isLoading = false;
        });
      } else {
        print('Unexpected JSON format: $responseData');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error decoding response: $e');
      setState(() {
        _isLoading = false;
      });
    }
  } else {
    print('Failed to load data: ${response.statusCode}');
    setState(() {
      _isLoading = false;
    });
  }
}




@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Pending Visitors'),
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : _visitors.isEmpty
            ? Center(child: Text('No pending visitors'))
            : ListView.builder(
                itemCount: _visitors.length,
                itemBuilder: (context, index) {
                  final visitor = _visitors[index];
                  DateTime appointmentDate = DateTime.parse(visitor['appointment_date']);
                  DateTime validTillDate = DateTime.parse(visitor['valid_till']);
                  
                  // Parse the time in 24-hour format from the appointment data
                  DateTime appointmentTime = DateFormat('HH:mm:ss').parse(visitor['appointment_time']);

                  DateFormat dateFormat = DateFormat('MMM dd, yyyy');
                  DateFormat timeFormat = DateFormat('h:mm a'); // Use 12-hour format with AM/PM

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8), // Adjusted horizontal padding
                    child: Card(
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0), // Adjusted inner padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'SV ID: ${visitor['id']}',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Icon(Icons.pending, color: Colors.orange),
                              ],
                            ),
                            SizedBox(height: 6), // Reduced space between elements
                            Text(
                              'Visitor Name: ${visitor['visitor_name']}',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appointment Date:',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        dateFormat.format(appointmentDate),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16), // Reduced space between columns
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Valid Till Date:',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        dateFormat.format(validTillDate),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16), // Reduced space between columns
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appointment Time:',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        timeFormat.format(appointmentTime), // Display formatted time
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
  );
}

}
