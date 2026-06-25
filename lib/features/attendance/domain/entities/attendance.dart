enum AttendanceType {check_in, check_out}

class Attendance {
  final DateTime time;
  final double latitude;
  final double longitude;
  final String loction;

  const Attendance({
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.loction
  });
}