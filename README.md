# TripPlanner

TripPlanner is a Flutter app for planning personal trips and keeping track of travel expenses. You create a trip with a destination, dates and a budget in tenge, then add expenses and a day-by-day plan with times. The app calculates how much of the budget has been spent and how much is left.

A new user starts with an empty list of trips. There are no demo trips or sample bookings, and everything you create is stored as JSON files on the device.

<p>
  <img src="docs/screenshots/empty.jpg" width="200" alt="Home for a new user">
  <img src="docs/screenshots/home.jpg" width="200" alt="Home">
  <img src="docs/screenshots/trips.jpg" width="200" alt="My Trips">
  <img src="docs/screenshots/details.jpg" width="200" alt="Trip details">
</p>
<p>
  <img src="docs/screenshots/expenses.jpg" width="200" alt="Expenses">
  <img src="docs/screenshots/itinerary.jpg" width="200" alt="Itinerary">
  <img src="docs/screenshots/budget.jpg" width="200" alt="Budget">
  <img src="docs/screenshots/profile.jpg" width="200" alt="Profile in dark mode">
</p>
<p>
  <img src="docs/screenshots/essentials.jpg" width="200" alt="Travel essentials">
  <img src="docs/screenshots/product.jpg" width="200" alt="Product details">
</p>

## Features

- **Home**: a greeting with your name, the number of trips, total expenses, the next trip, a button to plan a new one and a link to Travel essentials.
- **My Trips**: create, open, edit and delete trips, and search them by name or destination. Each trip gets a status of Upcoming, Ongoing or Completed, worked out from its dates.
- **Trip form**: name, destination, start and end dates and a budget in tenge (₸), with validation.
- **Trip details**: the budget, the amount spent and the amount remaining, a progress bar, expenses by category and a short itinerary.
- **Expenses**: add, edit and delete expenses in seven categories (Flights, Accommodation, Transport, Food, Activities, Shopping, Other), with a category filter.
- **Automatic budget**: spent, remaining and progress are calculated from the trip's expenses and are never stored.
- **Budget tab**: the total across all trips, a summary for each trip and every expense with the name of its trip.
- **Itinerary**: activities with a date, a start time and an optional end time, grouped by day and sorted by time.
- **Travel essentials**: a product catalog loaded from the DummyJSON API, with category filters, pull to refresh, loading and error states with Retry, and a product page with a photo gallery.
- **Profile**: an editable name, a dark mode switch and an optional 4-digit PIN kept in secure storage.
- **Deep links**: `tripplanner://trip/<id>` and `narxoz://store/product/<id>`.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter, Dart 3.13+ |
| State management | Provider with ChangeNotifier (`TripProvider`, `BudgetProvider`, `ProductProvider`, `ThemeProvider`) |
| Navigation | GoRouter with `StatefulShellRoute` for the four tabs |
| Local storage | JSON files in the app documents folder (`path_provider`) |
| Network | `http` |
| Secure data | `flutter_secure_storage` for the PIN |
| Formatting | `intl` |
| Branding | `flutter_launcher_icons`, `flutter_native_splash` |

## Project structure

```
lib/
  main.dart                 loads saved data, then calls runApp
  app.dart                  providers, theme and router
  models/                   Trip, Expense, ItineraryItem, Product, User
  providers/                TripProvider, BudgetProvider, ProductProvider, ThemeProvider
  services/                 JSON storage, DummyJSON API, PIN
  screens/                  one file per screen
  widgets/                  reusable cards and states
  utils/                    router, theme, colors, formatters, validators, debouncer, deep links
assets/
  fonts/                    Lora (SIL Open Font License)
  branding/                 app icon and splash images
test/                       unit and widget tests
```

## Data storage

The app saves five files in `tripplanner_data/` inside the app documents folder:

| File | Contents |
| --- | --- |
| `trips.json` | trips |
| `expenses.json` | expenses, each with a `tripId` |
| `itinerary.json` | activities, each with a `tripId` and times |
| `user.json` | the profile name |
| `settings.json` | the theme mode |

The files are read before `runApp`, so the saved theme and data appear on the first frame. When a trip is deleted, its expenses and activities are deleted too. The PIN is not kept in these files; it is stored with `flutter_secure_storage`.

## REST API

Travel essentials uses the public [DummyJSON](https://dummyjson.com) API:

- `GET https://dummyjson.com/products/category/{category}` for the sunglasses, womens-bags, mobile-accessories and skin-care categories
- `GET https://dummyjson.com/products/{id}` for one product

`ProductApiService` checks the status code, decodes the JSON and turns network errors, timeouts and bad responses into short messages. `ProductProvider` keeps the list and its state, and the screen shows loading, the product grid or an error with a Retry button. Prices are shown in tenge at a fixed demo rate. The products are demo data and cannot be bought.

## Running the project (Android Studio on Windows)

1. Install Flutter and Android Studio with the Flutter and Dart plugins.
2. Clone the repository:
   ```
   git clone https://github.com/d175f/Android-Project.git
   ```
3. Open the `Android-Project` folder in Android Studio.
4. In the terminal, run:
   ```
   flutter pub get
   ```
5. Start an Android emulator from Device Manager, pick it in the device list and press **Run**. Or run `flutter run` in the terminal.

## Testing deep links

With the app installed on a running emulator:

```
adb shell am start -a android.intent.action.VIEW -d "tripplanner://trip/1" kz.narxoz.tripplanner
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/12" kz.narxoz.tripplanner
```

The first command opens the trip with id 1, or a "Trip not found" page if there is no such trip. The second opens product 12 from DummyJSON.

## Tests

```
flutter test
```

The tests cover JSON serialization of the models, trip, expense and itinerary operations, sorting activities by date and time, budget calculations, trip search, API success and error handling, and app flows: empty first launch, creating a trip through the form, form and time validation, expenses updating the budget, deleting a trip with its expenses, search with debounce, Retry in Travel essentials, saving the theme and name, the PIN, deep links and layout on a small screen with large text.

## Credits

- Product data: [DummyJSON](https://dummyjson.com)
- Font: [Lora](https://fonts.google.com/specimen/Lora), SIL Open Font License
