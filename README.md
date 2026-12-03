# FoodFinder Covilhã

Flutter app for the Mobile Application Development course at UBI, theme 9 FoodFinder.
It shows today's menus of canteens and restaurants near you in Covilhã.

Made by Muhammed Ant Keskin, 59153. Profile: IWMC.

Figma: https://www.figma.com/design/xBgRzXc0lt7IqbBl4dJHnE/food-finder-covilha?node-id=0-1

## Features

- Map and list of places with distance, rating and the cheapest dish
- Filters: All, Closest to me, Vegan, Lunch, Dinner
- Detail page with the lunch and dinner menu, prices, directions and call
- Favourites and preferences are saved on the phone
- You can give your own stars and a note to each place
- Loading, empty and error screens, and it still works offline with the saved data

## How to run

1. Install Flutter (I used 3.41) and start an Android emulator or connect a phone.
2. Run `flutter pub get`.
3. Start the app with the menu URL:

   ```
   flutter run --dart-define=MENU_API_URL=https://raw.githubusercontent.com/4-yerime/foodfinder-data/main/restaurants.json
   ```

   Don't forget the `--dart-define` part. Without it the app still opens, but it only uses the data that is inside the app.
4. Tests: `flutter test`. Analyzer: `flutter analyze`.
5. For the release APK use the same URL:

   ```
   flutter build apk --release --dart-define=MENU_API_URL=https://raw.githubusercontent.com/4-yerime/foodfinder-data/main/restaurants.json
   ```

## How it works

- `lib/screens` and `lib/widgets`: the UI
- `lib/controllers`: app state with ChangeNotifier
- `lib/repositories`: gets the menus from the server, the saved copy or the app
- `lib/services`: HTTP, location and local storage
- `lib/models`: restaurant, meal, review and preferences

The menu data is `restaurants.json` in the root of this repo. The app downloads it with a GET request,
saves a copy, and shows that copy when there is no internet. If there is no copy either, it uses
`assets/restaurants.json`. A timeout of 8 seconds, 404, 5xx and broken JSON are handled.

## Packages

http, shared_preferences, geolocator, flutter_map, latlong2, url_launcher

## Permissions

- Location: only to show how far each place is. If you say no, the distances are from the UBI campus.
- Internet: for the menus and the map.

The location is not saved anywhere. There are no accounts, passwords or API keys.

## Known problems

- Menus, prices and ratings are made up for the demo
- Only today's menu, there is no date picker
- Your reviews stay on your phone
- The map needs internet
- Not tested on iOS because I don't have a Mac
- The APK is signed with the debug key
