import 'package:flutter/material.dart';


class PendingVisitorsPage extends StatelessWidget {
  final List<String> pendingVisitors = ['Charlie', 'Eve'];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pending Visitors'),
      ),
      body: ListView(
        children: pendingVisitors.map((visitor) {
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


