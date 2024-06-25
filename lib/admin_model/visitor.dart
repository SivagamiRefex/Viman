class Visitor {
  final String name;
  final String checkInTime;
  final String phone;
  final String hostName;
  final String hostEmail;
  String? floorNumber;
  String? idCardNumber;
  bool isApproved;

  Visitor({
    required this.name,
    required this.checkInTime,
    required this.phone,
    required this.hostName,
    required this.hostEmail,
    this.floorNumber,
    this.idCardNumber,
    this.isApproved = false,
  });
}
