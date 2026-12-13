class ItineraryItem {
  const ItineraryItem({
    required this.id,
    required this.tripId,
    required this.title,
    required this.date,
    required this.startTime,
    this.endTime,
    this.note = '',
  });

  final int id;
  final int tripId;
  final String title;
  final DateTime date;
  final String startTime;
  final String? endTime;
  final String note;

  String get timeRange => endTime == null ? startTime : '$startTime – $endTime';

  ItineraryItem copyWith({
    String? title,
    DateTime? date,
    String? startTime,
    String? endTime,
    bool clearEndTime = false,
    String? note,
  }) {
    return ItineraryItem(
      id: id,
      tripId: tripId,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: clearEndTime ? null : (endTime ?? this.endTime),
      note: note ?? this.note,
    );
  }

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    return ItineraryItem(
      id: json['id'] as int,
      tripId: json['tripId'] as int,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: json['startTime'] as String? ?? '09:00',
      endTime: json['endTime'] as String?,
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'tripId': tripId,
    'title': title,
    'date': date.toIso8601String(),
    'startTime': startTime,
    'endTime': endTime,
    'note': note,
  };
}
