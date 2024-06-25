import 'package:flutter/material.dart';
import 'visitor.dart';

class VisitorStatusList extends StatelessWidget {
  final List<Visitor> visitors;

  VisitorStatusList({required this.visitors});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: visitors.length,
      itemBuilder: (context, index) {
        Visitor visitor = visitors[index];
        Color statusColor;

        if (visitor.isApproved) {
          statusColor = Colors.green;
        } else if (visitor.isApproved == false) {
          statusColor = Colors.red;
        } else {
          statusColor = Colors.orange;
        }

        return Card(
          color: statusColor,
          margin: EdgeInsets.all(10.0),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visitor.name,
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                Text('Check-in Time: ${visitor.checkInTime}'),
              ],
            ),
          ),
        );
      },
    );
  }
}
