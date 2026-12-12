import '../utils/formatters.dart';

enum TripStatus { upcoming, ongoing, completed }

extension TripStatusLabel on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.upcoming:
        return 'Upcoming';
      case TripStatus.ongoing:
        return 'Ongoing';
      case TripStatus.completed:
        return 'Completed';
    }
  }
}

class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
  });

  final int id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;

  int get days => endDate.difference(startDate).inDays + 1;

  TripStatus statusOn(DateTime day) {
    final DateTime today = Formatters.dateOnly(day);
    if (today.isBefore(startDate)) return TripStatus.upcoming;
    if (today.isAfter(endDate)) return TripStatus.completed;
    return TripStatus.ongoing;
  }

  TripStatus get status => statusOn(DateTime.now());

  Trip copyWith({
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
  }) {
    return Trip(
      id: id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
    );
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as int,
      name: json['name'] as String,
      destination: json['destination'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      budget: (json['budget'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'destination': destination,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
  };
}
