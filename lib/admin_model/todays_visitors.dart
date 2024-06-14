import 'package:flutter/material.dart';


class TodaysVisitorsPage extends StatelessWidget {
  final List<String> todaysVisitors = ['Alice', 'Bob', 'Charlie'];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Today\'s Visitors'),
      ),
      body: ListView(
        children: todaysVisitors.map((visitor) {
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




