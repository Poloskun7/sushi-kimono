# Sushi Kimono

Flutter prototype for Sushi Kimono in Yerevan. The app includes an offline catalog,
cart, checkout with pickup or delivery, local phone sign-in, order history and
reordering. Prototype orders and account sessions stay on the device.

## Catalog and identity

The bundled catalog contains 229 entries in 12 categories from the
[Kimono menu](https://kimono.am/menu), with official product photography, current
prices at import time, and Armenian, English and Russian names. The menu snapshot
was imported on December 17, 2026. The [official Instagram](https://www.instagram.com/sushi.kimono_/)
informed the visual adaptation. The restaurant's logo and food photos retain
their original ownership.

## Development

Use Flutter 3.50.3 and bundled Dart 3.14.3.

```sh
flutter pub get --enforce-lockfile
flutter run
dart format --output=none --set-exit-if-changed lib test testing
flutter analyze --fatal-infos --no-pub
flutter test --no-pub
```

`main` tracks releases. Create `feature/*` or `fix/*` branches from `develop`,
run local checks, and merge with `--no-ff`. A push to `develop` runs Flutter CI
and builds the Android debug APK.
