import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class VisitorLog {
  final String visitorPhoto;
  final String visitorName;
  final String visitorPhone;
  final String visitorEmail;
  final String inviteType;
  final String purposeOfVisit;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String? rejectionReason;

  VisitorLog({
    required this.visitorPhoto,
    required this.visitorName,
    required this.visitorPhone,
    required this.visitorEmail,
    required this.inviteType,
    required this.purposeOfVisit,
    this.checkIn,
    this.checkOut,
    this.rejectionReason,
  });
}

class VisitorLogPage extends StatefulWidget {
  final String? hostId;

  VisitorLogPage({this.hostId, required List VisitorLogPage, required List visitorLog});

  @override
  _VisitorLogPageState createState() => _VisitorLogPageState();
}

class _VisitorLogPageState extends State<VisitorLogPage> {
  List<VisitorLog> logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchVisitorLogs();
  }

  Future<void> fetchVisitorLogs() async {
  final walkinUrl =
      'http://192.168.1.100:3001/api/visitors/host/${widget.hostId}';
  final scheduledUrl =
      'http://192.168.1.100:3001/api/scheduledvisitors/host/${widget.hostId}';

  print('Fetching Walkin data from URL: $walkinUrl');
  print('Fetching Scheduled data from URL: $scheduledUrl');

  try {
    final walkinResponse = await http.get(Uri.parse(walkinUrl));
    final scheduledResponse = await http.get(Uri.parse(scheduledUrl));

    if (walkinResponse.statusCode == 200 &&
        scheduledResponse.statusCode == 200) {
      final List<dynamic> walkinData =
          json.decode(walkinResponse.body)['results'] ?? [];
      final List<dynamic> scheduledData =
          json.decode(scheduledResponse.body)['results'] ?? [];

      setState(() {
        logs = [
          ...walkinData.map((data) => VisitorLog(
                visitorPhoto: _decodeBase64(data['visitor_photo'] ?? ''),
                visitorName: data['visitor_name'] ?? '',
                visitorPhone: data['visitor_phone'] ?? '',
                visitorEmail: data['visitor_email'] ?? '',
                inviteType: 'Walkin',
                purposeOfVisit: data['purpose_of_visit'] ?? '',
                checkIn: _parseDateTime(data['check_in']),
                checkOut: _parseDateTime(data['check_out']),
                rejectionReason: data['host_reject_reason'] ?? 'No reason provided',
              )),
          ...scheduledData.map((data) => VisitorLog(
                visitorPhoto: _decodeBase64(data['visitor_photo'] ?? ''),
                visitorName: data['visitor_name'] ?? '',
                visitorPhone: data['visitor_phone'] ?? '',
                visitorEmail: data['visitor_email'] ?? '',
                inviteType: 'Scheduled',
                purposeOfVisit: data['purpose_of_visit'] ?? '',
                checkIn: _parseDateTime(data['check_in']),
                checkOut: _parseDateTime(data['check_out']),
                rejectionReason: data['rejected_reason'] ?? 'No reason provided',
              )),
        ];

        // Sort logs by checkIn date in descending order
        logs.sort((a, b) => (b.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(a.checkIn ?? DateTime.fromMillisecondsSinceEpoch(0)));

        _isLoading = false;
      });
    } else {
      print('Failed to load data: ${walkinResponse.statusCode}, ${scheduledResponse.statusCode}');
      setState(() {
        _isLoading = false;
      });
    }
  } catch (e) {
    print('Error fetching data: $e');
    setState(() {
      _isLoading = false;
    });
  }
}

  DateTime? _parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null;
    } else {
      try {
        return DateTime.parse(dateTimeString);
      } catch (e) {
        print('Error parsing date time: $e');
        return null;
      }
    }
  }

  String _decodeBase64(String base64String) {
    try {
      if (base64String.startsWith('data:image')) {
        base64String = base64String.split(',')[1];
      }
      base64String = base64String.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      base64String = _addPadding(base64String);
      Uint8List bytes = base64Decode(base64String);
      return base64String;
    } catch (error) {
      print('Error decoding base64 string: $error');
      throw error;
    }
  }

  String _addPadding(String base64String) {
    int missingPadding = (4 - base64String.length % 4) % 4;
    return base64String.padRight(base64String.length + missingPadding, '=');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300],
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Visitor Log'),
            Row(
              children: [
                Icon(Icons.notifications),
                SizedBox(width: 20),
                Image.asset(
                  'assets/LOGO_Refex.png', // Update the path as necessary
                  height: 40,
                ),
              ],
            ),
          ],
        ),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: Colors.grey[400],
                  padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text('Visitor Name',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          child: Text('Invite Type',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          child: Text('Purpose of Visit',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          child: Text('Check-in Time & Date',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          child: Text('Check-Out Time & Date',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(
                          child: Text('Rejection Reason',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return VisitorLogRow(log: log);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class VisitorLogRow extends StatelessWidget {
  final VisitorLog log;

  VisitorLogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    bool hasRejectionReason = log.rejectionReason != 'No reason provided';

    return Container(
      color: hasRejectionReason ? Colors.red[100] : log.inviteType == 'Scheduled' ? Colors.green[100] : Colors.orange[100],
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<Image>(
                    future: _decodePhoto(log.visitorPhoto),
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
                          width: 50,
                          height: 50,
                          child: CircleAvatar(
                            backgroundImage: snapshot.data!.image,
                          ),
                        );
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  Text(
                    log.visitorName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(log.visitorPhone),
                  Text(log.visitorEmail),
                ],
              ),
            ),
            Expanded(child: Text(log.inviteType)),
            Expanded(
              child: Text(
                log.purposeOfVisit.isNotEmpty ? log.purposeOfVisit : 'Not Available',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(
                log.checkIn != null ? _formatDateTime(log.checkIn!) : 'Not Available',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(
                log.checkOut != null ? _formatDateTime(log.checkOut!) : 'Not Available',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(
                log.rejectionReason ?? 'No reason provided',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: hasRejectionReason ? Colors.red : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Image> _decodePhoto(String base64Photo) async {
    try {
      if (base64Photo.startsWith('data:image')) {
        base64Photo = base64Photo.split(',')[1];
      }

      base64Photo = base64Photo.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      base64Photo = _addPadding(base64Photo);
      Uint8List bytes = base64Decode(base64Photo);
      return Image.memory(bytes);
    } catch (error) {
      print('Error decoding base64 string: $error');
      throw error;
    }
  }

  String _addPadding(String base64String) {
    int missingPadding = (4 - base64String.length % 4) % 4;
    return base64String.padRight(base64String.length + missingPadding, '=');
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}, ${_formatTime(dateTime)}';
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}';
  }
}

