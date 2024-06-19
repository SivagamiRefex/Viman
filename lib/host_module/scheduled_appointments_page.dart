import 'package:flutter/material.dart';

class ScheduledAppointmentsPage extends StatelessWidget {
  final List<Map<String, dynamic>> scheduledAppointments;

  ScheduledAppointmentsPage({required this.scheduledAppointments});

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
              title: Text(appointment['visitorName']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date: ${appointment['appointmentDate']!.day}/${appointment['appointmentDate']!.month}/${appointment['appointmentDate']!.year}'),
                  Text('Time: ${appointment['appointmentTime']!.format(context)}'),
                  Text('Purpose: ${appointment['purpose']}'),
                  appointment['isVip'] ? Text('VIP Appointment') : SizedBox.shrink(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
