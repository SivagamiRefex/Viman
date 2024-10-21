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
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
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
        final Map<String, dynamic> scheduledDataJson =
            json.decode(scheduledResponse.body);
        final List<dynamic> scheduledData = scheduledDataJson['results'] ?? [];
        setState(() {
          _visitorData.addAll(scheduledData.map((data) {
            final visitor = data as Map<String, dynamic>;
            return {...visitor, 'Visitor_type': 'Invited-Visitor'};
          }).toList());
        });
      }


      if (walkinResponse.statusCode == 200) {
        final Map<String, dynamic> walkinDataJson =
            json.decode(walkinResponse.body);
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
        if (scheduledResponse.statusCode != 200 &&
            walkinResponse.statusCode != 200) {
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
      final isInDateRange = visitorDate.isAfter(
              _selectedDateRange.start.subtract(Duration(days: 1))) &&
          visitorDate.isBefore(_selectedDateRange.end.add(Duration(days: 1)));


      if (_selectedVisitorType == 'All') {
        return isInDateRange && _applyFilters(visitor);
      } else {
        return isInDateRange &&
            visitor['Visitor_type'] == _selectedVisitorType &&
            _applyFilters(visitor);
      }
    }).toList();
  }


  bool _applyFilters(Map<String, dynamic> visitor) {
    for (String key in _filters.keys) {
      if (!_filters[key]!.isEmpty &&
          visitor[key] != null &&
          !visitor[key]!.toString().contains(_filters[key]!)) {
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
      'Date',
      'Visitor Name',
      'Visitor Email',
      'Visitor Phone',
      'Company Name',
      'Company Location',
      'Host Name',
      'Host Email',
      'Department',
      'Office Name',
      'Floor',
      'Visitor Card No',
      'Purpose of Visit',
      'Check-in',
      'Check-out',
      'Visitor Entry created In',
      'Id Card Generated In',
    ];


    final Map<String, String> headerToKey = {
      'Date': 'date',
      'Visitor Name': 'visitor_name',
      'Visitor Email': 'visitor_email',
      'Visitor Phone': 'visitor_phone',
      'Company Name': 'company_name',
      'Company Location': 'company_location',
      'Host Name': 'host_name',
      'Host Email': 'host_email',
      'Department': 'department',
      'Office Name': 'office_name',
      'Floor': 'floor',
      'Visitor Card No': 'visitor_card_no',
      'Purpose of Visit': 'purpose_of_visit',
      'Check-in': 'check_in',
      'Check-out': 'check_out',
      'Visitor Entry Created In': 'visitor_process_interval',
      'Id Card Generated In': 'admin_process_interval',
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
            sheet
                .getRangeByIndex(row + 2, col + 1)
                .setText(_formatDate(visitor[key]));
          } else if (header == 'Check-in' || header == 'Check-out') {
            sheet
                .getRangeByIndex(row + 2, col + 1)
                .setText(_formatDateTime(visitor[key]));
          } else {
            sheet
                .getRangeByIndex(row + 2, col + 1)
                .setText(visitor[key] ?? 'N/A');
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
            final downloadsDirectory =
                io.Directory('/storage/emulated/0/Download');


            if (!await downloadsDirectory.exists()) {
              await downloadsDirectory.create(recursive: true);
            }


            // Create a unique file name by appending a timestamp
            final fileName =
                'VisitorReport_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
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
          }
        } else if (io.Platform.isIOS) {
          final directory = await getApplicationDocumentsDirectory();
          final file = io.File('${directory.path}/VisitorReport.xlsx');
          await file.writeAsBytes(bytes);


          Fluttertoast.showToast(
            msg: "Excel file saved to Documents",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.black,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      } catch (e) {
        print('Error downloading file on mobile: $e');
        Fluttertoast.showToast(
          msg: "Error downloading file",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    }
  }


  Future<void> _requestPermissions() async {
    if (await Permission.storage.request().isGranted) {
      return;
    }
    if (await Permission.storage.request().isDenied) {
      Fluttertoast.showToast(
        msg: "Storage permission denied",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }


  String _formatDate(dynamic value) {
    if (value == null) return 'N/A';
    final date = DateTime.parse(value);
    return DateFormat('yyyy-MM-dd').format(date);
  }


  String _formatDateTime(dynamic value) {
    if (value == null) return 'N/A';
    final dateTime = DateTime.parse(value);
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }


  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );


    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
        _filteredVisitorData = _filterData(_visitorData);
      });
    }
  }




void _showFiltersDialog() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Set Filters'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
                        TextFormField(
              initialValue: _filters['visitor_name'] ?? '',
              decoration: InputDecoration(labelText: 'Visitor Name'),
              onChanged: (value) => setState(() {
                _filters['visitor_name'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
                                    TextFormField(
              initialValue: _filters['visitor_email'] ?? '',
              decoration: InputDecoration(labelText: 'Visitor Email'),
              onChanged: (value) => setState(() {
                _filters['visitor_email'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
                                    TextFormField(
              initialValue: _filters['visitor_phone'] ?? '',
              decoration: InputDecoration(labelText: 'Visitor Phone Number'),
              onChanged: (value) => setState(() {
                _filters['visitor_Phone'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
            TextFormField(
              initialValue: _filters['host_name'] ?? '',
              decoration: InputDecoration(labelText: 'Host Name'),
              onChanged: (value) => setState(() {
                _filters['host_name'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
            TextFormField(
              initialValue: _filters['host_email'] ?? '',
              decoration: InputDecoration(labelText: 'Host Email'),
              onChanged: (value) => setState(() {
                _filters['host_email'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
                        TextFormField(
              initialValue: _filters['department'] ?? '',
              decoration: InputDecoration(labelText: 'Host Department'),
              onChanged: (value) => setState(() {
                _filters['department'] = value;
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
            DropdownButtonFormField<String>(
              value: _filters['office_name'],
              items: [
                DropdownMenuItem(value: '', child: Text('Select Office')),
                DropdownMenuItem(value: 'Refex Tower', child: Text('Refex Tower')),
                DropdownMenuItem(value: 'Refex HO', child: Text('Refex HO')),
                // DropdownMenuItem(value: 'Aj Incubation', child: Text('Aj Incubation')),
                // DropdownMenuItem(value: 'Refrigerant Gas', child: Text('Refrigerant Gas')),
              ],
              decoration: InputDecoration(labelText: 'Office Name'),
              onChanged: (value) => setState(() {
                _filters['office_name'] = value ?? '';
                _filteredVisitorData = _filterData(_visitorData);
              }),
            ),
            // Add more filters as needed
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _filters.clear();
                _filteredVisitorData = _filterData(_visitorData);
              });
              Navigator.pop(context);
            },
            child: Text('Clear Filters'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _filteredVisitorData = _filterData(_visitorData);
              });
            },
            child: Text('Apply Filters'),
          ),
        ],
      );
    },
  );
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Visitor Report'),
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list),
          onPressed: _showFiltersDialog,
        ),
        IconButton(
          icon: Icon(Icons.download),
          onPressed: _downloadExcel,
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: _selectDateRange,
                child: Text(
                  'Select Date Range: ${DateFormat('yyyy-MM-dd').format(_selectedDateRange.start)} - ${DateFormat('yyyy-MM-dd').format(_selectedDateRange.end)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 16),
              // Check if screen width is greater than a threshold (e.g., 600 pixels) to determine if it's a mobile screen
              if (MediaQuery.of(context).size.width > 600)
                ElevatedButton(
                  onPressed: _downloadExcel,
                  child: Text('Download Report'),
                ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(8.0), // Container padding
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey), // Optional border
              borderRadius: BorderRadius.circular(8.0), // Optional rounded corners
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, // Enables horizontal scrolling
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical, // Enables vertical scrolling
                child: DataTable(
                  columns: [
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
                    DataColumn(label: Text('Visitor Entry Created In')),
                    DataColumn(label: Text('Id Card Generated In')),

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
                        DataCell(Text(visitor['visitor_process_interval'] ?? 'N/A')),
                        DataCell(Text(visitor['admin_process_interval'] ?? 'N/A')),

                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        if (_isLoading) CircularProgressIndicator(),
      ],
    ),
  );
}
}
