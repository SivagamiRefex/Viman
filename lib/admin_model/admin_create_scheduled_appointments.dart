import 'dart:convert';
import 'dart:math';




import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'admin_dashboard.dart';




class AdminCreateScheduledAppointments extends StatefulWidget {
  final String userEmail;




  AdminCreateScheduledAppointments({required this.userEmail});




  @override
  _AdminCreateScheduledAppointmentsState createState() => _AdminCreateScheduledAppointmentsState();
}




class _AdminCreateScheduledAppointmentsState extends State<AdminCreateScheduledAppointments> {
  String? creatorHostId;
  DateTime? _appointmentDate;
  DateTime? _validTillDate;
  TimeOfDay? _appointmentTime;
  String? _selectedPurpose;
  bool _isVip = false;
  bool _visitorDetailsSubmitted = false;
  int? _svId;
  String? _selectedHostId;








  TextEditingController _visitorNameController = TextEditingController();
  TextEditingController _companyController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _visitorEmailController = TextEditingController();
  TextEditingController _cityController = TextEditingController();




  // Form key
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();




  List<Map<String, dynamic>> _hosts = [];




  @override
  void initState() {
    super.initState();
    _fetchHostId();
    _fetchHosts();
  }




  Future<void> _fetchHostId() async {
  final originalUrl = 'https://viman.refex.group/api/host_name/${widget.userEmail}';
  final fallbackUrl = 'https://viman.refex.group/api/host_name/frontdesk@refex.co.in';

  // Print the original fetching URL
  print('Fetching URL: $originalUrl');

  try {
    var response = await http.get(Uri.parse(originalUrl));

    // If the original URL returns a 404, use the fallback URL
    if (response.statusCode == 404) {
      print('Error fetching data: 404. Trying fallback URL: $fallbackUrl');
      response = await http.get(Uri.parse(fallbackUrl));
    }

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == true) {
        final hostId = data['results']['host']['host_id'];
        setState(() {
          creatorHostId = hostId.toString();
        });
        print('Creator Host ID: $creatorHostId');
      } else {
        print('Error: ${data['message']}');
      }
    } else {
      print('Error fetching data: ${response.statusCode}');
    }
  } catch (e) {
    print('Error fetching host_id: $e');
  }
}




  Future<void> _fetchHosts() async {
    final url = 'https://viman.refex.group/api/gethost/dropdown';
   
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);




        if (data['status'] == true) {
          setState(() {
            _hosts = List<Map<String, dynamic>>.from(data['results']);
          });
        } else {
          print('Error: ${data['message']}');
        }
      } else {
        print('Error fetching data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching hosts: $e');
    }
  }




  Future<void> _selectDate(BuildContext context, DateTime? initialDate, ValueChanged<DateTime?> onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != initialDate) {
      onDateSelected(picked);
    }
  }




  Future<void> _selectTime(BuildContext context, TimeOfDay? initialTime, ValueChanged<TimeOfDay?> onTimeSelected) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != initialTime) {
      onTimeSelected(picked);
    }
  }




  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }




  String _generateToken(int length) {
    Random rnd = Random();
    int min = 100000;
    int max = 999999;
    int randomNumber = min + rnd.nextInt(max - min);
    return randomNumber.toString();
  }




void _submitVisitorDetails() async {
  // Generate random token
  String token = _generateToken(6);




  // Prepare data to send to API for insertion
  String apiUrl = 'https://viman.refex.group/api/sv_masters';




  Map<String, dynamic> postData = {
    'name': _visitorNameController.text,
    'email': _visitorEmailController.text,
    'phone': _phoneController.text,
    'company_name': _companyController.text,
    'company_location': _cityController.text,
    'is_vip': _isVip ? 1 : 0,
    'token': token,
  };




  // Send POST request to insert visitor details
  var response = await http.post(
    Uri.parse(apiUrl),
    headers: {
      'Content-Type': 'application/json',
    },
    body: json.encode(postData),
  );




  // Check response status
  if (response.statusCode == 200) {
    // Visitor details inserted successfully
    print('Visitor details saved successfully');




    // Update UI to show Appointment Details section
    setState(() {
      _visitorDetailsSubmitted = true;
    });




   String fetchUrl = 'https://viman.refex.group/api/sv_masters/token/$token';




    var fetchResponse = await http.get(Uri.parse(fetchUrl));




    // Check fetch response status
    if (fetchResponse.statusCode == 200) {
      // Parse the response JSON
      var responseData = json.decode(fetchResponse.body);




      // Extract sv_id and other required data
      _svId = responseData['results']['sv_id'];
      String visitorName = responseData['results']['name'];
      String visitorToken = responseData['results']['token'];
      String visitorEmail = responseData['results']['email'];
      String visitorPhone = responseData['results']['phone'];




      // Print fetched details
      print('Visitor Details:');
      print('SV ID: $_svId'); // Print or store sv_id
      print('Name: $visitorName');
      print('Token: $visitorToken');
      print('Email: $visitorEmail');
      print('Phone: $visitorPhone');
    } else {
      // Handle fetch errors
      print('Failed to fetch visitor details');
    }
  } else {
 // Visitor details inserted successfully
    print('Visitor details saved successfully');




    // Update UI to show Appointment Details section
    setState(() {
      _visitorDetailsSubmitted = true;
    });




    String fetchUrl = 'https://viman.refex.group/api/sv_masters/token/$token';




    var fetchResponse = await http.get(Uri.parse(fetchUrl));




    // Check fetch response status
    if (fetchResponse.statusCode == 200) {
      // Parse the response JSON
      var responseData = json.decode(fetchResponse.body);




      // Extract sv_id and other required data
      _svId = responseData['results']['sv_id'];
      String visitorName = responseData['results']['name'];
      String visitorToken = responseData['results']['token'];
      String visitorEmail = responseData['results']['email'];
      String visitorPhone = responseData['results']['phone'];




      // Print fetched details
      print('Visitor Details:');
      print('SV ID: $_svId'); // Print or store sv_id
      print('Name: $visitorName');
      print('Token: $visitorToken');
      print('Email: $visitorEmail');
      print('Phone: $visitorPhone');
    } else {
      // Handle fetch errors
      print('Failed to fetch visitor details');
    }
  }
}


void _saveAppointment(BuildContext context) async {
  // Ensure all fields are not null
  if (_appointmentDate != null &&
      _validTillDate != null &&
      _appointmentTime != null &&
      _selectedPurpose != null &&
      _selectedHostId != null &&
      creatorHostId != null &&
      _svId != null) {


    // Generate a 6-digit numeric token
    String generateSixDigitToken() {
      final random = Random();
      return (random.nextInt(900000) + 100000).toString();
    }


    String visitorToken = generateSixDigitToken();


    // Prepare data to send to API
    String apiUrl = 'https://viman.refex.group/api/create/scheduledvisitors';


    // Construct appointment data
    Map<String, dynamic> postData = {
      'sv_id': _svId!,
      'host_id': int.parse(_selectedHostId!),
      'scheduled_visit_created_by': int.parse(creatorHostId!),
      'floor': null,
      'visitor_card_no': null,
      'purpose_of_visit': _selectedPurpose,
      'comment': null,
      'status': null,
      'visitor_token': visitorToken, // Insert generated token here
      'visitor_pass': null,
      'date': DateTime.now().toString(),
      'appointment_date': _appointmentDate!.toString(),
      'valid_till': _validTillDate!.toString(),
      'appointment_time': _formatTime(_appointmentTime!),
      'check_in': null,
      'check_out': null,
      'send_for_approval': 1,
      'is_admin_approved': 1,
      'is_rejected_by_admin': 0,
      'rejected_reason': null,
      'is_admin_created': 1,
      'admin_sent_invite': 1,
      'cancel_after_send_invite': 0,
    };


    try {
      // Send POST request
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(postData),
      );


      // Print response for debugging
      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');


      // Check response status
      if (response.statusCode == 201) {
        // Navigate to AdminDashboard
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => AdminDashboard(userEmail: '',)),
          (route) => false, // Remove all previous routes
        );
      } else {
        // Handle errors
        print('Failed to save appointment');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save appointment: ${response.body}')),
        );
      }
    } catch (e) {
      // Handle network or other errors
      print('Error occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  } else {
    print('Please fill all required fields.');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please fill all required fields.')),
    );
  }
}


@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Create Scheduled Appointment'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_visitorDetailsSubmitted)
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextFormField(
                      controller: _visitorNameController,
                      label: 'Visitor Name',
                      validator: (value) => value == null || value.isEmpty ? 'Please enter visitor name' : null,
                    ),
                    _buildTextFormField(
                      controller: _visitorEmailController,
                      label: 'Visitor Email',
                      validator: (value) => value == null || value.isEmpty || !RegExp(r'\S+@\S+\.\S+').hasMatch(value) ? 'Please enter a valid email' : null,
                    ),
                    _buildTextFormField(
                      controller: _phoneController,
                      label: 'Phone',
                      validator: (value) => value == null || value.isEmpty ? 'Please enter phone number' : null,
                    ),
                    _buildTextFormField(
                      controller: _companyController,
                      label: 'Company Name',
                      validator: (value) => value == null || value.isEmpty ? 'Please enter company name' : null,
                    ),
                    _buildTextFormField(
                      controller: _cityController,
                      label: 'City',
                      validator: (value) => value == null || value.isEmpty ? 'Please enter city' : null,
                    ),
                    CheckboxListTile(
                      title: Text('VIP'),
                      value: _isVip,
                      onChanged: (bool? value) {
                        setState(() {
                          _isVip = value ?? false;
                        });
                      },
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          _submitVisitorDetails();
                        }
                      },
                      icon: Icon(Icons.send, size: 20),
                      label: Text('Submit Visitor Details'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            if (_visitorDetailsSubmitted)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDropdownFormField(
                    value: _selectedHostId,
                    label: 'Select Host',
                    items: _hosts.map((host) {
                      return DropdownMenuItem<String>(
                        value: host['host_id'].toString(),
                        child: Text(host['email']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedHostId = value;
                      });
                    },
                  ),
                  _buildDropdownFormField(
                    value: _selectedPurpose,
                    label: 'Purpose of Visit',
                    items: <String>['Visitor', 'Vendor', 'Government Official / VIP']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedPurpose = newValue;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  _buildDateTimeButton(
                    label: 'Select Appointment Date',
                    selectedDate: _appointmentDate,
                    isDate: true,
                    icon: Icons.calendar_today,
                    onPressed: () => _selectDate(context, _appointmentDate, (pickedDate) {
                      setState(() {
                        _appointmentDate = pickedDate;
                      });
                    }),
                  ),
                  _buildDateTimeButton(
                    label: 'Select Valid Till Date',
                    selectedDate: _validTillDate,
                    isDate: true,
                    icon: Icons.calendar_today,
                    onPressed: () => _selectDate(context, _validTillDate, (pickedDate) {
                      setState(() {
                        _validTillDate = pickedDate;
                      });
                    }),
                  ),
                  _buildDateTimeButton(
                    label: 'Select Appointment Time',
                    selectedDate: _appointmentTime,
                    isDate: false,
                    icon: Icons.access_time,
                    onPressed: () => _selectTime(context, _appointmentTime, (pickedTime) {
                      setState(() {
                        _appointmentTime = pickedTime;
                      });
                    }),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      _saveAppointment(context);
                    },
                    icon: Icon(Icons.save, size: 20),
                    label: Text('Save Appointment'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}




Widget _buildTextFormField({
  required TextEditingController controller,
  required String label,
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      validator: validator,
    ),
  );
}




Widget _buildDropdownFormField({
  required String? value,
  required String label,
  required List<DropdownMenuItem<String>> items,
  required void Function(String?) onChanged,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      items: items,
      onChanged: onChanged,
    ),
  );
}




Widget _buildDateTimeButton({
  required String label,
  required dynamic selectedDate,
  required bool isDate,
  required IconData icon,
  required void Function() onPressed,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(
        selectedDate == null
            ? label
            : isDate
                ? '$label: ${DateFormat('yyyy-MM-dd').format(selectedDate as DateTime)}'
                : '$label: ${selectedDate.format(context)}',
      ),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 15),
        textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
}
