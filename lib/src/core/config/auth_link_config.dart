class AuthLinkConfig {
  static const String emailSignInUrl =
      'https://cycle-app-e532e.firebaseapp.com';

  /// Optional: set to your custom link domain if you configured one.
  /// Example: 'cycle-app-e532e.page.link'
  static const String? linkDomain = null;

  static const String androidPackageName = 'com.example.cycleapp';
  static const String androidMinimumVersion = '23';
  static const bool androidInstallApp = true;

  static const String iosBundleId = 'com.example.cycleapp';
}
