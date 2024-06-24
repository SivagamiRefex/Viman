import 'package:flutter/material.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = (constraints.maxWidth - 54) / 4; // 3 spacers * 18px + 4 cards
                return Wrap(
                  spacing: 18.0,
                  runSpacing: 18.0,
                  children: [
                    _buildStatisticCard('Checked-in Visitors', '24', Icons.person, Colors.blue, cardWidth),
                    _buildStatisticCard('Total Visitors', '598', Icons.group, Colors.teal, cardWidth),
                    _buildStatisticCard('Checked-out Visitors', '424', Icons.check_circle, Colors.green, cardWidth),
                    _buildStatisticCard('Invited Visitors', '84%', Icons.mail, Colors.cyan, cardWidth),
                  ],
                );
              },
            ),
            SizedBox(height: 20),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildVisitorsTable(
                      'Checked-in',
                      ['Chris Carter', 'Andrew Miller', 'Neeta Sharma', 'Jason Clarke', 'Jeremy Hill', 'Rahul Kumar'],
                      Colors.blue[50]!,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildVisitorsTable(
                      'Checked-out',
                      ['Rachel Parker', 'Matt Lee', 'Sumit Goel', 'Mike Stills', 'Nancy Smith', 'Tony McCain'],
                      Colors.orange[50]!,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildVisitorsTable(
                      'Scheduled Visitors',
                      ['Mary Harris', 'Khaled Hamad', 'Tyler Green', 'Eric Wood', 'Venkat Raju', 'Jessica Williams'],
                      Colors.cyan[50]!,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticCard(String title, String count, IconData icon, Color color, double width) {
    return Container(
      width: width,
      child: Card(
        color: color,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 40),
              SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 5),
              Text(
                count,
                style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitorsTable(String title, List<String> visitors, Color color) {
    return Card(
      elevation: 2,
      child: Column(
        children: [
          Container(
            color: color,
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.person, color: Colors.black54),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: visitors.map((visitor) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: AssetImage('assets/default_profile.png'), // Replace with actual profile image
                      ),
                      SizedBox(width: 10),
                      Expanded(child: Text(visitor)),
                      Text('10:00 AM'), // Replace with actual check-in/check-out time
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
