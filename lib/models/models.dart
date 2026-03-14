class User {
  final String empId;
  final String role;

  User({required this.empId, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      empId: json['emp_id'],
      role: json['role'],
    );
  }
}

class InternDetails {
  final String empId;
  final String name;
  final String role;
  final String email;
  final String mobile;
  final String emergencyMobile;
  final String address;
  final String? photo;

  InternDetails({
    required this.empId,
    required this.name,
    required this.role,
    required this.email,
    required this.mobile,
    required this.emergencyMobile,
    required this.address,
    this.photo,
  });

  factory InternDetails.fromJson(Map<String, dynamic> json) {
    return InternDetails(
      empId: json['emp_id'] ?? '',
      name: json['name'] ?? 'N/A',
      role: json['role'] ?? 'N/A',
      email: json['email_id'] ?? 'N/A',
      mobile: json['mobile_number'] ?? 'N/A',
      emergencyMobile: json['emergency_number'] ?? 'N/A',
      address: json['address'] ?? 'N/A',
      photo: json['photo'],
    );
  }
}

class AttendanceRecord {
  final String empId;
  final String name;
  final String type;
  final String timestamp;

  AttendanceRecord({
    required this.empId,
    required this.name,
    required this.type,
    required this.timestamp,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      empId: json['emp_id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class DateAttendance {
  final String empId;
  final String name;
  final String status;
  final String loginHours;
  final bool isActive; // Added field to support "LIVE" tracking

  DateAttendance({
    required this.empId,
    required this.name,
    required this.status,
    required this.loginHours,
    required this.isActive,
  });

  factory DateAttendance.fromJson(Map<String, dynamic> json) {
    return DateAttendance(
      empId: json['emp_id'] ?? '',
      name: json['name'] ?? 'N/A',
      status: json['status'] ?? 'Absent',
      loginHours: json['login_hours'].toString(),
      isActive: json['is_active'] ?? false, // Parsing from updated PHP response
    );
  }
}