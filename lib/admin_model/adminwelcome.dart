
import 'package:flutter/material.dart';
import 'todays_visitors.dart';
import 'approved_visitors.dart';
import 'pending_visitors.dart';


void main() {
  runApp(WelcomeAdminApp());
}


class WelcomeAdminApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: WelcomeAdminHome(),
    );
  }
}


class WelcomeAdminHome extends StatefulWidget {
  @override
  _WelcomeAdminHomeState createState() => _WelcomeAdminHomeState();
}


class _WelcomeAdminHomeState extends State<WelcomeAdminHome> {
  // State variable to track selected view
  String _selectedView = 'Today\'s Visitors';


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome Admin'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Radio buttons to switch views
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Today\'s Visitors'),
                      leading: Radio<String>(
                        value: 'Today\'s Visitors',
                        groupValue: _selectedView,
                        onChanged: (value) {
                          setState(() {
                            _selectedView = value!;
                          });
                          _navigateToPage(context);
                        },
                      ),
                    ),
                    ListTile(
                      title: const Text('Approved Visitors'),
                      leading: Radio<String>(
                        value: 'Approved Visitors',
                        groupValue: _selectedView,
                        onChanged: (value) {
                          setState(() {
                            _selectedView = value!;
                          });
                          _navigateToPage(context);
                        },
                      ),
                    ),
                    ListTile(
                      title: const Text('Pending Visitors'),
                      leading: Radio<String>(
                        value: 'Pending Visitors',
                        groupValue: _selectedView,
                        onChanged: (value) {
                          setState(() {
                            _selectedView = value!;
                          });
                          _navigateToPage(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // Method to navigate to the selected page
  void _navigateToPage(BuildContext context) {
    Widget page;
    switch (_selectedView) {
      case 'Approved Visitors':
        page = ApprovedVisitorsPage();
        break;
      case 'Pending Visitors':
        page = PendingVisitorsPage();
        break;
      case 'Today\'s Visitors':
      default:
        page = TodaysVisitorsPage();
        break;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }
}


