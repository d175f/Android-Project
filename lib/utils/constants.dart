class AppConstants {
  AppConstants._();

  static const String appName = 'TripPlanner';
  static const String appVersion = '1.0.0';

  static const String dataFolder = 'tripplanner_data';
  static const String tripsFile = 'trips.json';
  static const String expensesFile = 'expenses.json';
  static const String itineraryFile = 'itinerary.json';
  static const String userFile = 'user.json';
  static const String settingsFile = 'settings.json';

  static const Duration searchDebounce = Duration(milliseconds: 400);
}
