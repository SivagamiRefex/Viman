import 'package:flutter/material.dart';
import '../host_module/visitor_log_page.dart';



class VisitorLog {
  final String name;
  final String company;
  final String inviteType;
  final String purpose;
  final String checkInTime;
  final String checkOutTime;
  final String visitorType;

  VisitorLog({
    required this.name,
    required this.company,
    required this.inviteType,
    required this.purpose,
    required this.checkInTime,
    required this.checkOutTime,
    required this.visitorType,
  });
}

class VisitorLogPage extends StatelessWidget {
  final List<VisitorLog> logs = [
    VisitorLog(
        name: "Praveena M",
        company: "TCS",
        inviteType: "Scheduled",
        purpose: "Interview",
        checkInTime: "09:00 AM",
        checkOutTime: "10:00 AM",
        visitorType: "Scheduled"),
    VisitorLog(
        name: "Pavithra S",
        company: "Refex",
        inviteType: "Walk-in",
        purpose: "Meeting",
        checkInTime: "09:00 AM",
        checkOutTime: "N/A",
        visitorType: "Walk-in"),
    VisitorLog(
        name: "Dhinesh",
        company: "Refex",
        inviteType: "Walk-in",
        purpose: "VVIP",
        checkInTime: "09:00 AM",
        checkOutTime: "N/A",
        visitorType: "Walk-in"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300],
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Visitor Log'),
            Row(
              children: [
                Icon(Icons.notifications),
                SizedBox(width: 20),
                Image.asset(
                  'assets/LOGO_Refex.png', // Update the path as necessary
                  height: 40,
                ),
              ],
            ),
          ],
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.grey[400],
            padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Row(
              children: [
                Checkbox(
                  value: false,
                  onChanged: (bool? value) {},
                ),
                Expanded(
                    child: Text('Visitor Name',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    child: Text('Invite Type',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    child: Text('Purpose of Visit',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    child: Text('Check-in Time',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(
                    child: Text('Check-Out Time',
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final rowColor = log.visitorType == 'Scheduled'
                    ? Colors.green[100]
                    : Colors.orange[100];
                return VisitorLogRow(log: log, rowColor: rowColor!);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class VisitorLogRow extends StatelessWidget {
  final VisitorLog log;
  final Color rowColor;

  VisitorLogRow({required this.log, required this.rowColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: rowColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          children: [
            Checkbox(
              value: false,
              onChanged: (bool? value) {},
            ),
            Expanded(
              child: Row(
                children: [
                  CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.name,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(log.company),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: Text(log.inviteType)),
            Expanded(child: Text(log.purpose)),
            Expanded(child: Text(log.checkInTime)),
            Expanded(child: Text(log.checkOutTime)),
          ],
        ),
      ),
    );
  }
}
