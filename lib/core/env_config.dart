/// Environment configuration using --dart-define flags.
///
/// Usage:
///   flutter run --dart-define=NAVER_CLIENT_ID=xxx --dart-define=NAVER_CLIENT_SECRET=yyy
///
/// Or for Google Books API (free, no key needed):
///   flutter run --dart-define=USE_GOOGLE_BOOKS=true
class EnvConfig {
  static const String naverClientId =
      String.fromEnvironment('NAVER_CLIENT_ID', defaultValue: '');
  static const String naverClientSecret =
      String.fromEnvironment('NAVER_CLIENT_SECRET', defaultValue: '');
  static const bool useGoogleBooks =
      bool.fromEnvironment('USE_GOOGLE_BOOKS', defaultValue: true);
}
