# Assets Images

Place your image assets here.

## Logo

Add your logo file as `logo.png` (40x40 pixels recommended) in this directory.

The logo will be displayed on the login screen. If the logo is not found, a fallback blue "D" shape will be displayed instead.

## Usage

The logo is referenced in the code as:
```dart
Image.asset('assets/images/logo.png', width: 40, height: 40)
```

Make sure to run `flutter pub get` after adding new assets.

