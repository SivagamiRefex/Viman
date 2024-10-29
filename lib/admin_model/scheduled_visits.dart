import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:random_string/random_string.dart';

class ScheduledVisitsPage extends StatefulWidget {
  @override
  _ScheduledVisitsPageState createState() => _ScheduledVisitsPageState();
}

class _ScheduledVisitsPageState extends State<ScheduledVisitsPage> {
  List<Map<String, dynamic>> appointments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchScheduledVisits();
  }

  Future<void> fetchScheduledVisits() async {
    final url =
        'https://viman.refex.group/api/today_scheduled_visitors/wating_for_approved';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          setState(() {
  appointments = List<Map<String, dynamic>>.from(data['results'].map(
    (appointment) {
      return {
        'id': appointment['id'],
        'sv_id': appointment['sv_id'],
        'host': {
          'name': appointment['Host_name'],
          'email': appointment['Host_email'],
          'phone': appointment['Host_phone'],
        },
        'visitor': {
          'name': appointment['visitor_name'],
          'email': appointment['visitor_email'],
          'phone': appointment['visitor_phone'],
        },
        'appointmentDate': appointment['appointment_date'],
        'validTill': appointment['valid_till'],
        'appointmentTime': appointment['appointment_time'],
        'is_admin_approved': appointment['is_admin_approved'],
      };
    },
  ));

  // Sort appointments in descending order based on appointmentDate
  appointments.sort((a, b) => b['appointmentDate'].compareTo(a['appointmentDate']));

  isLoading = false;
});

          // Print ids in terminal
          appointments.forEach((appointment) {
            print('ID: ${appointment['id']}, SV ID: ${appointment['sv_id']}');
          });
        }
      } else {
        throw Exception('Failed to load scheduled visits');
      }
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatDate(String dateStr) {
    DateTime date = DateTime.parse(dateStr);
    return DateFormat('yyyy-MM-dd').format(date);
  }

String formatTime(String timeStr) {
  try {
    final parsedTime = DateFormat('HH:mm:ss').parse(timeStr); // Parse the time string
    return DateFormat('h:mm a').format(parsedTime); // Format to 12-hour format with AM/PM
  } catch (e) {
    print('Error formatting time: $e');
    return 'Invalid time';
  }
}


  Future<void> updateAppointment(int id, String visitorEmail) async {
    try {
      // Generate a random 6-digit numeric code for visitor_token
      String visitorToken = randomNumeric(6);

      final url = 'https://viman.refex.group/api/update/sv-approval/$id';
      final response = await http.put(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "is_admin_approved": 1,
          "visitor_token": visitorToken,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          appointments.removeWhere((appointment) => appointment['id'] == id);
        });
        print('Appointment with ID $id updated successfully');
      } else {
        throw Exception('Failed to update appointment with ID $id');
      }
    } catch (e) {
      print('Error updating appointment: $e');
    }
  }

  Future<void> rejectAppointment(int id, String rejectionReason) async {
    try {
      final url = 'https://viman.refex.group/api/update/sv-rejection/$id';
      final response = await http.put(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "is_rejected_by_admin": 1,
          "rejection_reason": rejectionReason,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          appointments.removeWhere((appointment) => appointment['id'] == id);
        });
        print('Appointment with ID $id rejected successfully');
      } else {
        throw Exception('Failed to reject appointment with ID $id');
      }
    } catch (e) {
      print('Error rejecting appointment: $e');
    }
  }

  void showRejectionReasonPopup(int id) {
    TextEditingController rejectionReasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Reject Invite'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Please provide a reason for rejecting the invite:'),
              TextField(
                controller: rejectionReasonController,
                decoration: InputDecoration(
                  hintText: 'Enter rejection reason',
                ),
                minLines: 1,
                maxLines: 3,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Reject'),
              onPressed: () {
                String rejectionReason = rejectionReasonController.text.trim();
                if (rejectionReason.split(' ').length >= 5) {
                  Navigator.of(context).pop();
                  rejectAppointment(id, rejectionReason);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Rejection reason must be at least 5 words long')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scheduled Visit Approval'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : appointments.isEmpty
              ? Center(child: Text('No scheduled visits available'))
              : ListView.builder(
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final appointment = appointments[index];
                    final host = appointment['host'];
                    final visitor = appointment['visitor'];
                    return Card(
                      margin: EdgeInsets.all(10.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      elevation: 5.0,
                      child: Padding(
                        padding: EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHostSectionTitle('Host Details'),
                            _buildHostDetailRow('Name', host['name'], Icons.person),
                            _buildHostDetailRow('Email', host['email'], Icons.email),
                            _buildHostDetailRow('Phone', host['phone'], Icons.phone),
                            SizedBox(height: 10.0),
                            _buildVisitorSectionTitle('Visitor Details'),
                            _buildVisitorDetailRow('Name', visitor['name'], Icons.person_outline),
                            _buildVisitorDetailRow('Email', visitor['email'], Icons.email_outlined),
                            _buildVisitorDetailRow('Phone', visitor['phone'], Icons.phone_outlined),
                            SizedBox(height: 10.0),
                            _buildAppointmentSectionTitle('Appointment Details'),
                            _buildAppointmentDetailRow('Appointment Date', formatDate(appointment['appointmentDate']), Icons.date_range),
                            _buildAppointmentDetailRow('Appointment Time', formatTime(appointment['appointmentTime']), Icons.access_time),
                            _buildAppointmentDetailRow('Appointment Valid Till', formatDate(appointment['validTill']), Icons.access_time),
                            SizedBox(height: 10.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Send Invite'),
                                          content: Text('Are you sure you want to send an invite to ${visitor['name']}?'),
                                          actions: <Widget>[
                                            TextButton(
                                              child: Text('Cancel'),
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                            ),
                                            TextButton(
                                              child: Text('Send'),
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                updateAppointment(appointment['id'], visitor['email']);
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  child: Text('Send Invite'),
                                ),
                                SizedBox(width: 10.0),
                                ElevatedButton(
                                  onPressed: () {
                                    showRejectionReasonPopup(appointment['id']);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: Text('Cancel Invite'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildHostSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: Colors.pink[900],
        ),
      ),
    );
  }

  Widget _buildHostDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          SizedBox(width: 10.0),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 5.0),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.0, top: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: Colors.blue[900],
        ),
      ),
    );
  }

  Widget _buildVisitorDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          SizedBox(width: 10.0),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 5.0),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.0, top: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: Colors.green[900],
        ),
      ),
    );
  }

  Widget _buildAppointmentDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          SizedBox(width: 10.0),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 5.0),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
