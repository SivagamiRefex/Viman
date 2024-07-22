import 'dart:convert';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:universal_html/html.dart' as html;

class VisitorReportScreen extends StatefulWidget {
  @override
  _VisitorReportScreenState createState() => _VisitorReportScreenState();
}

class _VisitorReportScreenState extends State<VisitorReportScreen> {
  List<Map<String, dynamic>> _visitorData = [];
  List<Map<String, dynamic>> _filteredVisitorData = [];
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(Duration(days: 30)),
    end: DateTime.now(),
  );
  String _selectedVisitorType = 'All';
  int _currentPage = 1;
  bool _hasMoreData = true;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  // Customizable filters
  Map<String, String> _filters = {};

  @override
  void initState() {
    super.initState();
    _fetchData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _loadMore();
      }
    });
  }

  Future<void> _fetchData({int page = 1}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final scheduledVisitorsUrl =
        'http://192.168.1.100:3001/api/get/Scheduled-visitorslist/MIS?page=$page&limit=20';
    final walkinVisitorsUrl =
        'http://192.168.1.100:3001/api/get/Walkin-visitorslist/forMIS?page=$page&limit=20';

    try {
      final scheduledResponse = await http.get(Uri.parse(scheduledVisitorsUrl));
      final walkinResponse = await http.get(Uri.parse(walkinVisitorsUrl));

      if (scheduledResponse.statusCode == 200) {
        final Map<String, dynamic> scheduledDataJson = json.decode(scheduledResponse.body);
        final List<dynamic> scheduledData = scheduledDataJson['results'] ?? [];
        setState(() {
          _visitorData.addAll(scheduledData.map((data) {
            final visitor = data as Map<String, dynamic>;
            return {...visitor, 'Visitor_type': 'Invited-Visitor'};
          }).toList());
        });
      }

      if (walkinResponse.statusCode == 200) {
        final Map<String, dynamic> walkinDataJson = json.decode(walkinResponse.body);
        final List<dynamic> walkinData = walkinDataJson['data'] ?? [];
        setState(() {
          _visitorData.addAll(walkinData.map((data) {
            final visitor = data as Map<String, dynamic>;
            return {...visitor, 'Visitor_type': 'Walkin-Visitor'};
          }).toList());
        });
      }

      setState(() {
        _filteredVisitorData = _filterData(_visitorData);
        if (scheduledResponse.statusCode != 200 && walkinResponse.statusCode != 200) {
          _hasMoreData = false;
        } else {
          _currentPage++;
        }
      });
    } catch (e) {
      print('Error fetching data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _filterData(List<Map<String, dynamic>> data) {
    return data.where((visitor) {
      final visitorDate = DateTime.parse(visitor['date']);
      final isInDateRange = visitorDate.isAfter(_selectedDateRange.start.subtract(Duration(days: 1))) &&
          visitorDate.isBefore(_selectedDateRange.end.add(Duration(days: 1)));

      if (_selectedVisitorType == 'All') {
        return isInDateRange && _applyFilters(visitor);
      } else {
        return isInDateRange && visitor['Visitor_type'] == _selectedVisitorType && _applyFilters(visitor);
      }
    }).toList();
  }

  bool _applyFilters(Map<String, dynamic> visitor) {
    for (String key in _filters.keys) {
      if (!_filters[key]!.isEmpty && visitor[key] != null && !visitor[key]!.toString().contains(_filters[key]!)) {
        return false;
      }
    }
    return true;
  }

  void _loadMore() {
    if (_hasMoreData && !_isLoading) {
      _fetchData(page: _currentPage);
    }
  }

Future<void> _downloadExcel() async {
  final xlsio.Workbook workbook = xlsio.Workbook();
  final xlsio.Worksheet sheet = workbook.worksheets[0];

  final List<String> headers = [
    'Date', 'Visitor Name', 'Visitor Email', 'Visitor Phone',
    'Company Name', 'Company Location', 'Host Name', 'Host Email',
    'Department', 'Office Name', 'Floor', 'Visitor Card No',
    'Purpose of Visit', 'Check-in', 'Check-out',
  ];

  final Map<String, String> headerToKey = {
    'Date': 'date', 'Visitor Name': 'visitor_name', 'Visitor Email': 'visitor_email',
    'Visitor Phone': 'visitor_phone', 'Company Name': 'company_name',
    'Company Location': 'company_location', 'Host Name': 'host_name',
    'Host Email': 'host_email', 'Department': 'department', 'Office Name': 'office_name',
    'Floor': 'floor', 'Visitor Card No': 'visitor_card_no',
    'Purpose of Visit': 'purpose_of_visit', 'Check-in': 'check_in', 'Check-out': 'check_out',
  };

  for (int i = 0; i < headers.length; i++) {
    sheet.getRangeByIndex(1, i + 1).setText(headers[i]);
  }

  for (int row = 0; row < _filteredVisitorData.length; row++) {
    final visitor = _filteredVisitorData[row];
    for (int col = 0; col < headers.length; col++) {
      final header = headers[col];
      final key = headerToKey[header] ?? '';

      if (key.isEmpty) {
        sheet.getRangeByIndex(row + 2, col + 1).setText('N/A');
      } else {
        if (header == 'Date') {
          sheet.getRangeByIndex(row + 2, col + 1).setText(_formatDate(visitor[key]));
        } else if (header == 'Check-in' || header == 'Check-out') {
          sheet.getRangeByIndex(row + 2, col + 1).setText(_formatDateTime(visitor[key]));
        } else {
          sheet.getRangeByIndex(row + 2, col + 1).setText(visitor[key] ?? 'N/A');
        }
      }
    }
  }

  final List<int> bytes = workbook.saveAsStream();
  workbook.dispose();

  if (kIsWeb) {
    try {
      final blob = html.Blob([Uint8List.fromList(bytes)]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'VisitorReport.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);

      html.window.alert("Excel file downloaded");
    } catch (e) {
      print('Error downloading file on web: $e');
      html.window.alert("Error downloading file");
    }
  } else {
    try {
      await _requestPermissions();

      if (io.Platform.isAndroid) {
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          final downloadsDirectory = io.Directory('/storage/emulated/0/Download');

          if (!await downloadsDirectory.exists()) {
            await downloadsDirectory.create(recursive: true);
          }

          // Create a unique file name by appending a timestamp
          final fileName = 'VisitorReport_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
          final file = io.File('${downloadsDirectory.path}/$fileName');
          await file.writeAsBytes(bytes);

          Fluttertoast.showToast(
            msg: "Excel file saved to Downloads",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.black,
            textColor: Colors.white,
            fontSize: 16.0,
          );

          print('File saved to ${file.path}');
        } else {
          print('Failed to get directory.');
        }
      } else {
        // Handle other platforms if necessary
      }
    } catch (e) {
      print('Error saving file: $e');
      Fluttertoast.showToast(
        msg: "Error saving file",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }
}

Future<void> _requestPermissions() async {
  final status = await Permission.storage.request();
  if (!status.isGranted) {
    print('Storage permission is required to save files.');
  }
}



  String _formatDate(String? dateStr) {
        if (dateStr == null || dateStr.isEmpty) return 'N/A';
    final DateTime date = DateTime.parse(dateStr);
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return 'N/A';
    final DateTime dateTime = DateTime.parse(dateTimeStr);
    return DateFormat('yyyy-MM-dd hh:mm a').format(dateTime);
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
        _currentPage = 1;
        _hasMoreData = true;
        _visitorData.clear();
        _fetchData();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Report'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Selected Date Range: ${DateFormat('yyyy-MM-dd').format(_selectedDateRange.start)} - ${DateFormat('yyyy-MM-dd').format(_selectedDateRange.end)}',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _selectDateRange(context),
                  child: Text('Select Date Range'),
                ),
                SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedVisitorType,
                  items: ['All', 'Walkin-Visitor', 'Invited-Visitor'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedVisitorType = newValue!;
                      _filteredVisitorData = _filterData(_visitorData);
                    });
                  },
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _showFilterDialog,
                  child: Text('Customize Filters'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredVisitorData.isEmpty
                ? Center(child: Text('No data available'))
                : SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    controller: _scrollController,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Date')),
                          DataColumn(label: Text('Visitor Name')),
                          DataColumn(label: Text('Visitor Email')),
                          DataColumn(label: Text('Visitor Phone')),
                          DataColumn(label: Text('Company Name')),
                          DataColumn(label: Text('Company Location')),
                          DataColumn(label: Text('Host Name')),
                          DataColumn(label: Text('Host Email')),
                          DataColumn(label: Text('Department')),
                          DataColumn(label: Text('Office Name')),
                          DataColumn(label: Text('Floor')),
                          DataColumn(label: Text('Visitor Card No')),
                          DataColumn(label: Text('Purpose of Visit')),
                          DataColumn(label: Text('Check-in')),
                          DataColumn(label: Text('Check-out')),
                          DataColumn(label: Text('Visitor Type')),
                        ],
                        rows: _filteredVisitorData.map((visitor) {
                          return DataRow(
                            cells: [
                              DataCell(Text(_formatDate(visitor['date']))),
                              DataCell(Text(visitor['visitor_name'] ?? 'N/A')),
                              DataCell(Text(visitor['visitor_email'] ?? 'N/A')),
                              DataCell(Text(visitor['visitor_phone'] ?? 'N/A')),
                              DataCell(Text(visitor['company_name'] ?? 'N/A')),
                              DataCell(Text(visitor['company_location'] ?? 'N/A')),
                              DataCell(Text(visitor['host_name'] ?? 'N/A')),
                              DataCell(Text(visitor['host_email'] ?? 'N/A')),
                              DataCell(Text(visitor['department'] ?? 'N/A')),
                              DataCell(Text(visitor['office_name'] ?? 'N/A')),
                              DataCell(Text(visitor['floor'] ?? 'N/A')),
                              DataCell(Text(visitor['visitor_card_no'] ?? 'N/A')),
                              DataCell(Text(visitor['purpose_of_visit'] ?? 'N/A')),
                              DataCell(Text(_formatDateTime(visitor['check_in']))),
                              DataCell(Text(_formatDateTime(visitor['check_out']))),
                              DataCell(Text(visitor['Visitor_type'] ?? 'N/A')),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _downloadExcel,
              child: Text('Download Excel Report'),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Customize Filters'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ..._buildFilterFields(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _filteredVisitorData = _filterData(_visitorData);
                });
              },
              child: Text('Apply'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _filters.clear();
                  _filteredVisitorData = _filterData(_visitorData);
                });
                Navigator.of(context).pop();
              },
              child: Text('Clear Filters'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildFilterFields() {
    List<Widget> filterFields = [];

    final headers = [
      'Date', 'Visitor Name', 'Visitor Email', 'Visitor Phone', 
      'Company Name', 'Company Location', 'Host Name', 'Host Email', 
      'Department', 'Office Name', 'Floor', 'Visitor Card No', 
      'Purpose of Visit', 'Check-in', 'Check-out',
    ];

    for (String header in headers) {
      filterFields.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: TextField(
          decoration: InputDecoration(
            labelText: header,
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              _filters[headerToKey[header]!] = value;
            });
          },
        ),
      ));
    }

    return filterFields;
  }

  Map<String, String> headerToKey = {
    'Date': 'date', 'Visitor Name': 'visitor_name', 'Visitor Email': 'visitor_email', 
    'Visitor Phone': 'visitor_phone', 'Company Name': 'company_name', 
    'Company Location': 'company_location', 'Host Name': 'host_name', 
    'Host Email': 'host_email', 'Department': 'department', 'Office Name': 'office_name', 
    'Floor': 'floor', 'Visitor Card No': 'visitor_card_no', 
    'Purpose of Visit': 'purpose_of_visit', 'Check-in': 'check_in', 'Check-out': 'check_out',
  };
}

