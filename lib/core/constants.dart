/// Product limits. The server enforces the same values; these are for display.
class K {
  static const freeViewLimit = 5;
  static const geofenceMeters = 100.0;
  static const maxGpsAccuracy = 50.0;
  static const visitMinutes = 15;
  static const stampsForCoupon = 4;
  static const couponPercent = 25;
  static const ratingWindowDays = 14;
  static const holdToCloseMs = 2000;
  static const region = 'asia-northeast1';
  static const androidStoreUrl = 'https://play.google.com/store/apps/details?id=com.tabetaiapp.app';
  // TODO: set after the App Store listing exists (see TODO_FOR_YOU.md).
  static const iosStoreUrl = 'https://apps.apple.com/';
  // Placeholders. Real prices come from the store (product.price).
  static const monthlyProductId = 'tabetai_monthly';
  static const yearlyProductId = 'tabetai_yearly';
  // Restaurant Premium (create both in Google Play and App Store Connect).
  static const restaurantMonthlyProductId = 'tabetai_restaurant_monthly';
  static const restaurantYearlyProductId = 'tabetai_restaurant_yearly';
}
