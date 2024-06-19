import 'package:flutter/material.dart';

class CreateAppointmentPage extends StatefulWidget {
  @override
  _CreateAppointmentPageState createState() => _CreateAppointmentPageState();
}

class _CreateAppointmentPageState extends State<CreateAppointmentPage> {
  DateTime? _appointmentDate;
  DateTime? _validTillDate;
  TimeOfDay? _appointmentTime;
  String? _selectedPurpose;
  bool _isVip = false;

  TextEditingController _visitorNameController = TextEditingController();
  TextEditingController _companyController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _visitorEmailController = TextEditingController();
  TextEditingController _cityController = TextEditingController();

  Future<void> _selectDate(BuildContext context, DateTime? initialDate, ValueChanged<DateTime?> onDateSelected) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2000),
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
              Container(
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
                    TextField(
                      controller: _visitorNameController,
                      decoration: InputDecoration(labelText: 'Visitor Name'),
                      onChanged: (value) {
                        // Implement validation or save logic if needed
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _companyController,
                      decoration: InputDecoration(labelText: 'Company'),
                      onChanged: (value) {
                        // Implement validation or save logic if needed
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(labelText: 'Phone'),
                      onChanged: (value) {
                        // Implement validation or save logic if needed
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _visitorEmailController,
                      decoration: InputDecoration(labelText: 'Visitor Email'),
                      onChanged: (value) {
                        // Implement validation or save logic if needed
                      },
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _cityController,
                      decoration: InputDecoration(labelText: 'City'),
                      onChanged: (value) {
                        // Implement validation or save logic if needed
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
                  ],
                ),
              ),
              SizedBox(height: 20),
              Container(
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
                            text: _appointmentTime == null
                                ? ''
                                : _appointmentTime!.format(context),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedPurpose,
                      decoration: InputDecoration(labelText: 'Purpose'),
                      items: <String>['Interview', 'Meeting', 'Other']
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
                  ],
                ),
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
    );
  }

  void _saveAppointment(BuildContext context) {
    if (_appointmentDate != null &&
        _validTillDate != null &&
        _appointmentTime != null &&
        _selectedPurpose != null) {
      Map<String, dynamic> appointmentData = {
        'visitorName': _visitorNameController.text,
        'company': _companyController.text,
        'phone': _phoneController.text,
        'visitorEmail': _visitorEmailController.text,
        'city': _cityController.text,
        'appointmentDate': _appointmentDate,
        'validTillDate': _validTillDate,
        'appointmentTime': _appointmentTime,
        'purpose': _selectedPurpose,
        'isVip': _isVip,
      };

      Navigator.pop(context, appointmentData); // Navigate back and pass data
    } else {
      // Show error or validation message if needed
    }
  }
}
