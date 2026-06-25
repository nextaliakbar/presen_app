enum HistoryType { full, partial }

class HistoryCalendar {
  final HistoryType type;
  final DateTime dateTime;

  const HistoryCalendar({required this.type, required this.dateTime});
}

class History {
  final bool isCheckInDone;
  final bool isCheckOutDone;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final String? checkInLocation;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final String? checkOutLocation;

  const History({
    required this.isCheckInDone,
    required this.isCheckOutDone,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkInLocation,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutLocation
  });
}
