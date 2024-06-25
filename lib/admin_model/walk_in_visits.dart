import 'package:flutter/material.dart';
import 'visitor.dart';
import 'visitor_card.dart';
import 'visitor_status_list.dart';

class WalkInVisitsPage extends StatelessWidget {
  final List<Visitor> visitors = [
    Visitor(
      name: 'John Doe',
      checkInTime: '10:00 AM',
      phone: '123-456-7890',
      hostName: 'Alice Johnson',
      hostEmail: 'alice.johnson@example.com',
      isApproved: true,
    ),
    Visitor(
      name: 'Jane Smith',
      checkInTime: '10:30 AM',
      phone: '987-654-3210',
      hostName: 'Bob Brown',
      hostEmail: 'bob.brown@example.com',
    ),
    Visitor(
      name: 'Sam Brown',
      checkInTime: '11:00 AM',
      phone: '555-666-7777',
      hostName: 'Charlie Davis',
      hostEmail: 'charlie.davis@example.com',
      isApproved: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Walk-in Visits'),
      ),
      body: Row(
        children: [
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(10.0),
                  child: Text(
                    'Approval Status',
                    style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: VisitorStatusList(visitors: visitors),
                ),
              ],
            ),
          ),
          VerticalDivider(width: 1.0),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(10.0),
                  child: Text(
                    'Approve/Reject Visitors',
                    style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: visitors.length,
                    itemBuilder: (context, index) {
                      return VisitorCard(visitor: visitors[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

