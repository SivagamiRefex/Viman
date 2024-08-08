import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ScheduledAppointmentsPage extends StatefulWidget {
  final String? hostId;

  ScheduledAppointmentsPage({this.hostId, required List scheduledAppointments});

  @override
  _ScheduledAppointmentsPageState createState() =>
      _ScheduledAppointmentsPageState();
}

class _ScheduledAppointmentsPageState
    extends State<ScheduledAppointmentsPage> {
  List<dynamic> _appointments = [];
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _fetchPendingApprovalVisitors();
    _startTimer();
  }

  @override
  void dispose() {
    super.dispose();
    _stopTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 45), (timer) {
      _fetchPendingApprovalVisitors();
    });
  }

  void _stopTimer() {
    _timer.cancel();
  }


Future<void> _fetchPendingApprovalVisitors() async {
  final String url =
      'https://viman.refex.group/api/scheduled-visitors/sendfor-approval/${widget.hostId}';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    // Parse the response data
    List<dynamic> fetchedAppointments = json.decode(response.body)['results'];

    // Reverse the fetched appointments to display newest first
    fetchedAppointments = fetchedAppointments.reversed.toList();

    setState(() {
      _appointments = fetchedAppointments;
    });
  } else {
    print('Failed to load data');
  }
}


  Future<void> _sendForApproval(String svId) async {
    final String url =
        'https://viman.refex.group/api/update/sendforapproval/scheduledvisitors/$svId';
    final Map<String, dynamic> body = {
      'send_for_approval': 1,
    };

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        _fetchPendingApprovalVisitors();
      } else {
        print('Failed to update status. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Exception during update request: $e');
    }
  }

  Future<void> _cancelAppointment(String svId) async {
    final String url =
        'https://viman.refex.group/api/delete/scheduledvisitors/$svId';

    try {
      final response = await http.delete(Uri.parse(url));

      if (response.statusCode == 200) {
        _fetchPendingApprovalVisitors();
      } else {
        print('Failed to delete appointment. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Exception during delete request: $e');
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Send For Approval Visitors'),
    ),
    body: _appointments.isEmpty
        ? Center(
            child: Text(
              'No scheduled appointments',
              style: TextStyle(fontSize: 18),
            ),
          )
        : ListView.builder(
            itemCount: _appointments.length,
            itemBuilder: (context, index) {
              final appointment = _appointments[index];
              DateTime appointmentDate = DateTime.parse(appointment['appointment_date']);
              DateTime validTillDate = DateTime.parse(appointment['valid_till']);
              
              // Parse the time in 24-hour format from the appointment data
              DateTime appointmentTime = DateFormat('HH:mm:ss').parse(appointment['appointment_time']);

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
                        Text(
                          'SV ID: ${appointment['id']}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 6), // Reduced space between elements
                        Text(
                          'Visitor Name: ${appointment['visitor_name']}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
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
                            SizedBox(width: 16),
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
                            SizedBox(width: 16),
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
                        SizedBox(height: 12), // Reduced space before buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _sendForApproval(appointment['id'].toString());
                              },
                              style: ButtonStyle(
                                backgroundColor:
                                    MaterialStateProperty.all<Color>(Colors.green),
                                foregroundColor:
                                    MaterialStateProperty.all<Color>(Colors.white),
                              ),
                              child: Text(
                                'Send for Approval',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            SizedBox(width: 8), // Reduced space between buttons
                            ElevatedButton(
                              onPressed: () {
                                _cancelAppointment(appointment['id'].toString());
                              },
                              style: ButtonStyle(
                                backgroundColor:
                                    MaterialStateProperty.all<Color>(Colors.red),
                                foregroundColor:
                                    MaterialStateProperty.all<Color>(Colors.white),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(color: Colors.white),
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
