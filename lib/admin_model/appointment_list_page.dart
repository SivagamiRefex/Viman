
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'admin_dashboard.dart';
import 'package:intl/intl.dart';


class AppointmentListPage extends StatefulWidget {
  @override
  _AppointmentListPageState createState() => _AppointmentListPageState();
}


class _AppointmentListPageState extends State<AppointmentListPage> {
  List<dynamic> appointments = [];


  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }


  Future<void> _fetchAppointments() async {
    final response = await http.get(Uri.parse(
        'https://viman.refex.group/api/Scheduled_visitors_listview_createdbyadmin'));


    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status']) {
        setState(() {
          appointments = data['results'];
        });
      } else {
        print('Failed to load appointments: ${data['message']}');
      }
    } else {
      print('Failed to load appointments');
    }
  }


  String _formatDateTime(String dateTimeStr) {
    DateTime dateTime = DateTime.parse(dateTimeStr);
    return DateFormat('yyyy-MM-dd').format(dateTime);
  }


  String _formatTime(String timeStr) {
    DateTime time = DateFormat('HH:mm:ss').parse(timeStr);
    return DateFormat('h:mm a').format(time);
  }


  Future<bool> _onWillPop() async {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => AdminDashboard(userEmail: '',)),
      (route) => false,
    );
    return false;
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Appointments List'),
        ),
        body: appointments.isEmpty
            ? Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];
                  return Card(
                    margin: EdgeInsets.all(8.0),
                    child: ListTile(
                      title: Text('Visitor: ${appointment['visitor_name']}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Phone: ${appointment['visitor_phone']}'),
                          Text('Host: ${appointment['Host_name']}'),
                          Text('Host Email: ${appointment['Host_email']}'),
                          SizedBox(height: 8),
                          Text('Appointment Date: ${_formatDateTime(appointment['appointment_date'])}'),
                          Text('Valid Till: ${_formatDateTime(appointment['valid_till'])}'),
                          Text('Appointment Time: ${_formatTime(appointment['appointment_time'])}'),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.cancel),
                        onPressed: () => _confirmCancelAppointment(appointment['id'].toString()),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }


  void _confirmCancelAppointment(String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Cancel Appointment"),
          content: Text("Are you sure you want to cancel this appointment?"),
          actions: <Widget>[
            TextButton(
              child: Text("No"),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: Text("Yes"),
              onPressed: () {
                Navigator.of(context).pop(); // Close the confirmation dialog
                _showRejectionReasonDialog(id); // Proceed to the rejection reason dialog
              },
            ),
          ],
        );
      },
    );
  }


  void _showRejectionReasonDialog(String id) {
    TextEditingController _reasonController = TextEditingController();


    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Rejection Reason"),
          content: TextField(
            controller: _reasonController,
            decoration: InputDecoration(hintText: "Enter the reason for rejection"),
            maxLength: 100,
            minLines: 1,
            maxLines: 3,
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: Text("Proceed"),
              onPressed: () {
                if (_reasonController.text.length >= 5) {
                  _cancelAppointment(id, _reasonController.text);
                  Navigator.of(context).pop(); // Close the dialog
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reason must be at least 5 characters long.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }


  void _cancelAppointment(String id, String reason) async {
    final response = await http.put(
      Uri.parse('https://viman.refex.group/api/scheduled-visitors/update-cancel-after-send-invite/$id'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "cancel_after_send_invite": 1,
        "is_rejected_by_admin": 1,
        "rejected_reason": reason
      }),
    );


    if (response.statusCode == 200) {
      setState(() {
        appointments.removeWhere((appointment) => appointment['id'].toString() == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment $id canceled successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel appointment.')),
      );
    }
  }
}


