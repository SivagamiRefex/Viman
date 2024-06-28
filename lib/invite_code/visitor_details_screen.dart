import 'package:flutter/material.dart';

class VisitorDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> visitorDetails;

  VisitorDetailsScreen({required this.visitorDetails});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Card(
          margin: EdgeInsets.all(10.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          elevation: 5.0,
          child: Padding(
            padding: EdgeInsets.all(15.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('assets/visit.jpg'), // Replace with actual image asset
                ),
                SizedBox(height: 20),
                _buildDetailRow('Visitor Name', visitorDetails['visitor_name'], Icons.person),
                _buildDetailRow('Visitor Email', visitorDetails['visitor_email'], Icons.email),
                _buildDetailRow('Visitor Phone', visitorDetails['visitor_phone'], Icons.phone),
                _buildDetailRow('Host Name', visitorDetails['Host_name'], Icons.person_outline),
                _buildDetailRow('Host Email', visitorDetails['Host_email'], Icons.email_outlined),
                _buildDetailRow('Purpose of Visit', visitorDetails['purpose_of_visit'], Icons.info),
                _buildDetailRow('Appointment Date', visitorDetails['appointment_date'], Icons.date_range),
                _buildDetailRow('Appointment Time', visitorDetails['appointment_time'], Icons.access_time),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    // Define proceed logic here
                  },
                  child: Text('Proceed'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent),
          SizedBox(width: 10.0),
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
