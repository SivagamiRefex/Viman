import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';

class VisitorRequest {
  final String photo;
  final String name;
  final String phone;
  final String email;
  final String companyName;
  final String date;
  final String checkInTime;
  final String walkinId;

  VisitorRequest({
    required this.photo,
    required this.name,
    required this.phone,
    required this.email,
    required this.companyName,
    required this.date,
    required this.checkInTime,
    required this.walkinId,
  });

  factory VisitorRequest.fromJson(Map<String, dynamic> json) {
    return VisitorRequest(
      photo: json['visitor_photo'] ?? '',
      name: json['visitor_name'] ?? '',
      phone: json['visitor_phone'] ?? '',
      email: json['visitor_email'] ?? '',
      companyName: json['visitor_company_name'] ?? '',
      date: _formatDate(json['date'] ?? ''),
      checkInTime: _formatDateTime(json['check_in'] ?? ''),
      walkinId: json['id'].toString(),
    );
  }

  static String _formatDate(String date) {
    try {
      DateTime dateTime = DateTime.parse(date);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return date;
    }
  }

static String _formatDateTime(String dateTime) {
    try {
      DateTime dt = DateTime.parse(dateTime);
      String formattedTime = DateFormat('dd-MM-yyyy hh:mm a').format(dt);
      return formattedTime;
    } catch (e) {
      return dateTime;
    }
  }
}

class VisitorRequestsPage extends StatefulWidget {
  final String? hostId;

  VisitorRequestsPage({this.hostId, required List VisitorRequestsPage, required List visitorRequests});

  @override
  _VisitorRequestsPageState createState() => _VisitorRequestsPageState();
}

class _VisitorRequestsPageState extends State<VisitorRequestsPage> {
  List<VisitorRequest> requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchVisitorRequests();
  }

  Future<void> _fetchVisitorRequests() async {
    final String url =
        'https://viman.refex.group/api/visitors/waiting-for-approval/${widget.hostId}';
    print('Fetching data from URL: $url');
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData.containsKey('results') &&
            responseData['results'] != null) {
          final List<dynamic> visitorList = responseData['results'];
          setState(() {
            // Add new requests to the beginning of the list
            requests = visitorList
                .map((data) => VisitorRequest.fromJson(data))
                .toList()
                .reversed
                .toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } catch (e) {
        print('Error decoding response: $e');
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      print('Failed to load data: ${response.statusCode}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> updateVisitorApproval(String walkinId) async {
    final String url =
        'https://viman.refex.group/api/update/visitors/approval/$walkinId';
         print('Fetching data from URL: $url');

    try {
      String randomToken = _generateRandomToken();

      final response = await http.put(Uri.parse(url), body: {
        'is_approved': '1',
        'token': randomToken,
      });

      if (response.statusCode == 200) {
        setState(() {
          requests.removeWhere((request) => request.walkinId == walkinId);
        });
        Fluttertoast.showToast(
          msg: "Approval has been sent to the admin",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } else {
        print('Failed to update visitor approval');
      }
    } catch (e) {
      print('Error updating visitor approval: $e');
    }
  }

  String _generateRandomToken() {
    const chars = '0123456789';

    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)])
        .join();
  }

  Future<void> showRejectReasonDialog(String walkinId) async {
    String rejectionReason = '';

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Reject Visitor Request'),
              content: TextField(
                maxLines: 3,
                onChanged: (value) {
                  setState(() {
                    rejectionReason = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Enter reason for rejection (at least 5 letters)',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel'),
                ),
                if (rejectionReason.trim().length >= 5)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(rejectionReason);
                    },
                    child: Text('Next'),
                  ),
              ],
            );
          },
        );
      },
    );

    if (rejectionReason.trim().length >= 5) {
      await updateVisitorRejection(walkinId, rejectionReason);
    }
  }

  Future<void> updateVisitorRejection(String walkinId, String reason) async {
    setState(() {
      _isLoading = true; // Show loading indicator
    });

    final String url = 'https://viman.refex.group/api/update/visitors/rejection/$walkinId';
     print('Fetching data from URL: $url');

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'host_reject': 1,
          'host_reject_reason': reason,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          requests.removeWhere((request) => request.walkinId == walkinId);
          _isLoading = false; // Hide loading indicator
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Visitor request rejected'),
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        print('Failed to update visitor rejection. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        setState(() {
          _isLoading = false; // Hide loading indicator on error
        });
      }
    } catch (e) {
      print('Error updating visitor rejection: $e');
      setState(() {
        _isLoading = false; // Hide loading indicator on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300],
        title: Text('Visitor Requests'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              // Handle notifications
            },
          ),
        ],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? Center(child: Text('No pending visitor requests'))
              : ListView.builder(
                  padding: EdgeInsets.all(10),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    return VisitorRequestCard(
                      request: requests[index],
                      onApprove: () =>
                          updateVisitorApproval(requests[index].walkinId),
                      onReject: () =>
                          showRejectReasonDialog(requests[index].walkinId),
                    );
                  },
                ),
    );
  }
}

class VisitorRequestCard extends StatelessWidget {
  final VisitorRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  VisitorRequestCard({
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FutureBuilder<Image?>(
                  future: _decodePhoto(request.photo),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: CircularProgressIndicator(),
                      );
                    } else if (snapshot.hasError || !snapshot.hasData) {
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                      );
                    } else {
                      return SizedBox(
                        width: 100,
                        height: 100,
                        child: CircleAvatar(
                          backgroundImage: snapshot.data!.image,
                        ),
                      );
                    }
                  },
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Name: ${request.name}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Phone: ${request.phone}'),
                      Text('Email: ${request.email}'),
                      Text('Company: ${request.companyName}'),
                      Text('Date: ${request.date}'),
                      Text('Check-in Time: ${request.checkInTime}'),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ButtonStyle(
                      padding: MaterialStateProperty.all(
                          EdgeInsets.symmetric(vertical: 12, horizontal: 8)),
                      minimumSize: MaterialStateProperty.all(
                          Size(double.infinity, 40)),
                      backgroundColor: MaterialStateProperty.all(Colors.green),
                      foregroundColor: MaterialStateProperty.all(Colors.white),
                    ),
                    onPressed: onApprove,
                    child: Text("Approve"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ButtonStyle(
                      padding: MaterialStateProperty.all(
                          EdgeInsets.symmetric(vertical: 12, horizontal: 8)),
                      minimumSize: MaterialStateProperty.all(
                          Size(double.infinity, 40)),
                      backgroundColor: MaterialStateProperty.all(Colors.red),
                      foregroundColor: MaterialStateProperty.all(Colors.white),
                    ),
                    onPressed: onReject,
                    child: Text("Reject"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<Image?> _decodePhoto(String base64String) async {
    if (base64String.isEmpty) {
      return null;
    }
    try {
      Uint8List bytes = base64.decode(base64String);
      return Image.memory(bytes);
    } catch (e) {
      print('Error decoding base64 image: $e');
      return null;
    }
  }
}
