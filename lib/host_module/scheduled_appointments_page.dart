import 'package:flutter/material.dart';

class ScheduledAppointmentsPage extends StatelessWidget {
  final List<Map<String, dynamic>> scheduledAppointments;
  final String? hostId;

  ScheduledAppointmentsPage({
    required this.scheduledAppointments,
    this.hostId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scheduled Appointments'),
      ),
      body: ListView.builder(
        itemCount: scheduledAppointments.length,
        itemBuilder: (context, index) {
          Map<String, dynamic> appointment = scheduledAppointments[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: ListTile(
              title: Text(appointment['visitorName'] ?? ''),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date: ${appointment['appointment_date'] ?? ''}'),
                  Text('Time: ${appointment['appointment_time'] ?? ''}'),
                  Text('Purpose: ${appointment['purpose_of_visit'] ?? ''}'),
                  appointment['is_vip'] ? Text('VIP Appointment') : SizedBox.shrink(),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      // Handle send action
                      print('Send button pressed for appointment: $index');
                    },
                    child: Text('Send'),
                  ),
                  SizedBox(width: 8.0),
                  ElevatedButton(
                    onPressed: () {
                      // Handle cancel action
                      print('Cancel button pressed for appointment: $index');
                    },
                    child: Text('Cancel'),
                    
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
