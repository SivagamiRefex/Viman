import 'package:flutter/material.dart';
import 'visitor.dart';

class VisitorCard extends StatefulWidget {
  final Visitor visitor;

  VisitorCard({required this.visitor});

  @override
  _VisitorCardState createState() => _VisitorCardState();
}

class _VisitorCardState extends State<VisitorCard> {
  void _approveVisitor() {
    setState(() {
      widget.visitor.isApproved = true;
    });
  }

  void _rejectVisitor() {
    setState(() {
      widget.visitor.isApproved = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10.0),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.visitor.name,
              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
            ),
            Text('Check-in Time: ${widget.visitor.checkInTime}'),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _approveVisitor,
                  child: Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.visitor.isApproved ? Colors.green : Colors.grey,
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _rejectVisitor,
                  child: Text('Reject'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !widget.visitor.isApproved ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
