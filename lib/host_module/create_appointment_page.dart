import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'scheduled_appointments_page.dart';

class CreateAppointmentPage extends StatefulWidget {
  final String? hostId;
  final String? hostName;
  

  CreateAppointmentPage({this.hostId, this.hostName});

  @override
  _CreateAppointmentPageState createState() => _CreateAppointmentPageState();
}

class _CreateAppointmentPageState extends State<CreateAppointmentPage> {
  DateTime? _appointmentDate;
  DateTime? _validTillDate;
  TimeOfDay? _appointmentTime;
  String? _selectedPurpose;
  bool _isVip = false;
  bool _visitorDetailsSubmitted = false;
  int? _svId;


  TextEditingController _visitorNameController = TextEditingController();
  TextEditingController _companyController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _visitorEmailController = TextEditingController();
  TextEditingController _cityController = TextEditingController();

  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

Future<void> _selectDate(
    BuildContext context, DateTime? initialDate, ValueChanged<DateTime?> onDateSelected) async {
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: initialDate ?? DateTime.now(),
    firstDate: DateTime.now(), // Restrict to today's date or future dates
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


  @override
  void initState() {
    super.initState();
    print('Data get form HostDashbaord Page');
    print('Host ID: ${widget.hostId}');
    print('Host Name: ${widget.hostName}');
  }
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Create Appointment'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visitor Details Container
            Form(
              key: _formKey,
              child: Container(
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Visitor Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _visitorNameController,
                      decoration: InputDecoration(labelText: 'Visitor Name'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter visitor name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _companyController,
                      decoration: InputDecoration(labelText: 'Company'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter company name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(labelText: 'Phone'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        if (value.length > 10) {
                          return 'Phone number cannot be more than 10 characters';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _visitorEmailController,
                      decoration: InputDecoration(labelText: 'Visitor Email'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter visitor email';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(labelText: 'City'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter city';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Checkbox(
                          value: _isVip,
                          onChanged: (bool? value) {
                            setState(() {
                              _isVip = value ?? false;
                            });
                          },
                        ),
                        Text('VIP'),
                      ],
                    ),
                    SizedBox(height: 10),
                    Visibility(
                      visible: !_visitorDetailsSubmitted,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _submitVisitorDetails();
                          }
                        },
                        child: Text('Next'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Appointment Details Container (Initially hidden)
            Visibility(
              visible: _visitorDetailsSubmitted,
              child: Container(
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointment Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectDate(context, _appointmentDate, (date) {
                              setState(() {
                                _appointmentDate = date;
                              });
                            }),
                            child: AbsorbPointer(
                              child: TextField(
                                decoration: InputDecoration(
                                  labelText: 'Appointment Date',
                                  suffixIcon: Icon(Icons.calendar_today),
                                ),
                                controller: TextEditingController(
                                  text: _appointmentDate == null
                                      ? ''
                                      : "${_appointmentDate!.day}/${_appointmentDate!.month}/${_appointmentDate!.year}",
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectDate(context, _validTillDate, (date) {
                              setState(() {
                                _validTillDate = date;
                              });
                            }),
                            child: AbsorbPointer(
                              child: TextField(
                                decoration: InputDecoration(
                                  labelText: 'Valid Till',
                                  suffixIcon: Icon(Icons.calendar_today),
                                ),
                                controller: TextEditingController(
                                  text: _validTillDate == null
                                      ? ''
                                      : "${_validTillDate!.day}/${_validTillDate!.month}/${_validTillDate!.year}",
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _selectTime(context, _appointmentTime, (time) {
                        setState(() {
                          _appointmentTime = time;
                        });
                      }),
                      child: AbsorbPointer(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Appointment Time',
                            suffixIcon: Icon(Icons.access_time),
                          ),
                          controller: TextEditingController(
                            text: _appointmentTime == null ? '' : _appointmentTime!.format(context),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedPurpose,
                      decoration: InputDecoration(labelText: 'Purpose'),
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
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            _saveAppointment(context);
                          },
                          child: Text('Save'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(150, 50),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _appointmentDate = null;
                              _validTillDate = null;
                              _appointmentTime = null;
                              _selectedPurpose = null;
                              _isVip = false;
                              _visitorDetailsSubmitted = false; // Reset submission state
                            });
                          },
                          child: Text('Clear'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            minimumSize: Size(150, 50),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


void _submitVisitorDetails() async {
  // Generate random token
  String token = _generateToken(6);

  // Prepare data to send to API for insertion
  String apiUrl = 'http://192.168.1.100:3001/api/sv_masters';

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

   String fetchUrl = 'http://192.168.1.100:3001/api/sv_masters/token/$token';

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

    String fetchUrl = 'http://192.168.1.100:3001/api/sv_masters/token/$token';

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
  // Validate form fields
  if (_appointmentDate != null &&
      _validTillDate != null &&
      _appointmentTime != null &&
      _selectedPurpose != null) {

    // Prepare data to send to API
    String apiUrl = 'http://192.168.1.100:3001/api/create/scheduledvisitors';

    // Construct appointment data
    Map<String, dynamic> postData = {
      'sv_id': _svId, // Assuming _svId is already fetched or available
      'host_id': int.parse(widget.hostId!), // Convert hostId to int if necessary
      'floor': null, // Update as per your requirement
      'visitor_card_no': null, // Update as per your requirement
      'purpose_of_visit': _selectedPurpose,
      'comment': null, // Update as per your requirement
      'status': null, // Update as per your requirement
      'visitor_token': null, // Update as per your requirement
      'visitor_pass': null, // Update as per your requirement
      'date': DateTime.now().toString(), // Date of scheduling
      'appointment_date': _appointmentDate!.toString(), // Appointment Date
      'valid_till': _validTillDate!.toString(), // Valid Till Date
      'appointment_time': _formatTime(_appointmentTime!), // Appointment Time
      'check_in': null, // Update as per your requirement
      'check_out': null, // Update as per your requirement
      'send_for_approval': 0, // Default value
      'is_admin_approved': 0, // Default value
      'is_rejected_by_admin': 0, // Default value
      'rejected_reason': null, // Update as per your requirement
    };

    // Send POST request
    var response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(postData),
    );

    // Check response status
    if (response.statusCode == 200) {
      // Appointment saved successfully, navigate to scheduled_appointments_page.dart
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ScheduledAppointmentsPage(
            scheduledAppointments: [],
            hostId: widget.hostId,
          ),
        ),
      );

      // Reset form fields after navigation
      setState(() {
        _appointmentDate = null;
        _validTillDate = null;
        _appointmentTime = null;
        _selectedPurpose = null;
        _isVip = false;
        _visitorDetailsSubmitted = false;
        _visitorNameController.clear();
        _companyController.clear();
        _phoneController.clear();
        _visitorEmailController.clear();
        _cityController.clear();
      });
    } else {
      // Show error message if failed to save
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ScheduledAppointmentsPage(
            scheduledAppointments: [],
            hostId: widget.hostId,
          ),
        ),
      );

      // Reset form fields after navigation
      setState(() {
        _appointmentDate = null;
        _validTillDate = null;
        _appointmentTime = null;
        _selectedPurpose = null;
        _isVip = false;
        _visitorDetailsSubmitted = false;
        _visitorNameController.clear();
        _companyController.clear();
        _phoneController.clear();
        _visitorEmailController.clear();
        _cityController.clear();
      });
    }
  } else {
    // Show error or validation message if needed
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Please fill all required fields')),
    );
  }
}



String _formatTime(TimeOfDay time) {
  // Format TimeOfDay to HH:mm:ss
  return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
}

String _generateToken(int length) {
  Random rnd = Random();
  // Generate random integer token with 6 digits
  int min = 100000; // Minimum 6-digit number
  int max = 999999; // Maximum 6-digit number
  int randomNumber = min + rnd.nextInt(max - min);
  return randomNumber.toString();
}

}
