
import 'package:flutter/material.dart';
import 'walk_in_visits.dart';
import 'scheduled_visits.dart';
import 'admin_dashboard.dart';
import '../new_visitor/emailscreen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';


class WelcomeAdminHome extends StatefulWidget {
  @override
  _WelcomeAdminHomeState createState() => _WelcomeAdminHomeState();
}


class _WelcomeAdminHomeState extends State<WelcomeAdminHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Row(
          children: [
            SizedBox(width: 8.0),
            Image.asset(
              'assets/LOGO_Refex.png',
              height: 40,
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Text(
                'Navigation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
            ),
            ListTile(
              title: Text('Walk-in Visits'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
                );
              },
            ),
            ListTile(
              title: Text('Scheduled Visits'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ScheduledVisitsPage()),
                );
              },
            ),
            ListTile(
              title: Text('Dashboard'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard()),
                );
              },
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return Center(
              child: Container(
                width: 5.75 * 37.795275591, // 5.75 cm to pixels
                height: 5.75 * 37.795275591, // 5.75 cm to pixels
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _buildButtons(context, true),
                ),
              ),
            );
          } else {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _buildButtons(context, false),
            );
          }
        },
      ),
    );
  }


  List<Widget> _buildButtons(BuildContext context, bool isVertical) {
    return [
      _buildButton(context, 'Create New Visitor', Colors.redAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EmailScreen()),
        );
      }),
      SizedBox(width: isVertical ? 0 : 16.0, height: isVertical ? 16.0 : 0),
      _buildButton(context, 'Create Returning Visitor', Colors.greenAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ReturningVisitorScreen()),
        );
      }),
      SizedBox(width: isVertical ? 0 : 16.0, height: isVertical ? 16.0 : 0),
      _buildButton(context, 'CheckOut', Colors.blueAccent, () {
      }),
    ];
  }


  Widget _buildButton(BuildContext context, String text, Color color, Function() onTap) {
    double buttonHeight = MediaQuery.of(context).size.width < 600 ? 80.0 : 100.0;


    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          color: color,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Container(
            height: buttonHeight,
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
