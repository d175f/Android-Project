import 'package:flutter_test/flutter_test.dart';
import 'package:tripplanner/models/expense.dart';
import 'package:tripplanner/models/itinerary_item.dart';
import 'package:tripplanner/models/product.dart';
import 'package:tripplanner/models/trip.dart';
import 'package:tripplanner/models/user.dart';
import 'package:tripplanner/utils/formatters.dart';
import 'package:tripplanner/utils/validators.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Trip trip = Trip(
    id: 5,
    name: 'Istanbul city break',
    destination: 'Istanbul, Türkiye',
    startDate: DateTime(2027, 3, 1),
    endDate: DateTime(2027, 3, 4),
    budget: 450000,
  );

  test('Trip toJson / fromJson keep every field', () {
    final Trip copy = Trip.fromJson(trip.toJson());
    expect(copy.id, 5);
    expect(copy.name, trip.name);
    expect(copy.destination, trip.destination);
    expect(copy.startDate, trip.startDate);
    expect(copy.endDate, trip.endDate);
    expect(copy.budget, 450000);
  });

  test('Trip days and status are calculated from dates', () {
    expect(trip.days, 4);
    expect(trip.statusOn(DateTime(2027, 2, 28)), TripStatus.upcoming);
    expect(trip.statusOn(DateTime(2027, 3, 2, 18)), TripStatus.ongoing);
    expect(trip.statusOn(DateTime(2027, 3, 5)), TripStatus.completed);
  });

  test('Expense and ItineraryItem round trip', () {
    final Expense e = Expense(
      id: 1,
      tripId: 5,
      title: 'Ferry',
      category: ExpenseCategory.transport,
      amount: 25,
      date: DateTime(2027, 3, 2),
      note: 'Bosphorus',
    );
    final Expense copy = Expense.fromJson(e.toJson());
    expect(copy.tripId, 5);
    expect(copy.category, ExpenseCategory.transport);
    expect(copy.note, 'Bosphorus');

    final ItineraryItem item = ItineraryItem(
      id: 2,
      tripId: 5,
      title: 'Galata Tower',
      date: DateTime(2027, 3, 2),
      startTime: '10:00',
      endTime: '11:30',
    );
    final ItineraryItem itemCopy = ItineraryItem.fromJson(item.toJson());
    expect(itemCopy.title, 'Galata Tower');
    expect(itemCopy.startTime, '10:00');
    expect(itemCopy.endTime, '11:30');
    expect(itemCopy.timeRange, '10:00 – 11:30');
    expect(item.copyWith(clearEndTime: true).timeRange, '10:00');
  });

  test('Product.fromJson converts an int price to double', () {
    final Product p = Product.fromJson(<String, dynamic>{
      'id': 12,
      'title': 'Sunglasses',
      'price': 20,
      'category': 'sunglasses',
      'rating': 4,
      'stock': 7,
      'thumbnail': '',
    });
    expect(p.price, 20.0);
    expect(p.price, isA<double>());
    expect(p.rating, 4.0);
    expect(p.priceKzt, 10000);
    expect(p.brand, 'No brand');
    expect(p.images, isEmpty);
  });

  test('User round trip and initials', () {
    const User user = User(name: 'Daniyar Traveller');
    expect(User.fromJson(user.toJson()).name, user.name);
    expect(user.initials, 'DT');
    expect(User.empty.displayName, 'traveller');
  });

  test('money is formatted in tenge', () {
    expect(Formatters.money(950000), '950 000 ₸');
    expect(Formatters.money(0), '0 ₸');
    expect(Formatters.money(-1500), '−1 500 ₸');
  });

  test('time range validation', () {
    expect(Validators.timeRange('10:00', null), isNull);
    expect(Validators.timeRange('10:00', '12:00'), isNull);
    expect(Validators.timeRange('10:00', '10:00'), isNotNull);
    expect(Validators.timeRange('14:00', '09:30'), isNotNull);
  });
}
