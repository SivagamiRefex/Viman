import 'package:flutter/material.dart';

class IdGenerationPage extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> Function() fetchVisitors;

  IdGenerationPage({required this.fetchVisitors});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ID Card Generation Page'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchVisitors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No visitors found.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var visitor = snapshot.data![index];
                return VisitorCard(visitor: visitor);
              },
            );
          }
        },
      ),
    );
  }
}

class VisitorCard extends StatelessWidget {
  final Map<String, dynamic> visitor;

  VisitorCard({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(visitor['photo'] ?? 'https://via.placeholder.com/150'), // Placeholder image
                ),
                SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(visitor['name'], style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(visitor['email'], style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                    Text(visitor['phone'], style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Company: ${visitor['company']}', style: TextStyle(fontSize: 16)),
            Text('Location: ${visitor['location']}', style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Handle ID card generation logic here
                },
                child: Text('Generate ID Card'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
