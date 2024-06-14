
import 'package:flutter/material.dart';


class ApprovedVisitorsPage extends StatelessWidget {
  final List<String> approvedVisitors = ['Alice', 'David'];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Approved Visitors'),
      ),
      body: ListView(
        children: approvedVisitors.map((visitor) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text(visitor),
            ),
          );
        }).toList(),
      ),
    );
  }
}


