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

  static const String dummyJsonBaseUrl = 'https://dummyjson.com';
  static const Duration requestTimeout = Duration(seconds: 12);

  static const List<String> travelProductCategories = <String>[
    'sunglasses',
    'womens-bags',
    'mobile-accessories',
    'skin-care',
  ];

  static const double usdToKzt = 500;

  static const List<String> deepLinkSchemes = <String>['tripplanner', 'narxoz'];

  static const Duration searchDebounce = Duration(milliseconds: 400);
}
