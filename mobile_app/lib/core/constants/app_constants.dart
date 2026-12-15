class AppConstants {
  AppConstants._();

  static const String brandName = 'NEXORA GAMING';
  static const String tagline = 'LEVEL UP YOUR GAME.';
  static const String webHeroHeadline = 'GEAR UP. GAME ON. DOMINATE.';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://kisfbwallzfyenqpzhjy.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtpc2Zid2FsbHpmeWVucXB6aGp5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTcyOTI4ODUsImV4cCI6MjExMjg2ODg4NX0.Vo02pViSHW8FMntnrIS1DVDegbtkgCVINU9-m9rI5To',
  );
  static const String razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_placeholder',
  );

  static const double freeShippingThreshold = 2999.0;
  static const double standardDeliveryCharge = 149.0;
  static const int maxComparisonProducts = 4;
}
