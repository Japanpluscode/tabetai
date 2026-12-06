import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Tabetai'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Eat more, pay less'**
  String get tagline;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get tabRestaurants;

  /// No description provided for @tabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// No description provided for @tabStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get tabStamps;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'Discounts on chosen days'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Each restaurant picks two days a week with a fixed discount.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Scan at the restaurant'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'Scan the table QR code when you are at the restaurant.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Photograph the bill'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'Take a live photo of your bill. Gallery photos are not accepted.'**
  String get onb3Body;

  /// No description provided for @onb4Title.
  ///
  /// In en, this message translates to:
  /// **'Collect stamps'**
  String get onb4Title;

  /// No description provided for @onb4Body.
  ///
  /// In en, this message translates to:
  /// **'Every valid visit earns a stamp at that restaurant.'**
  String get onb4Body;

  /// No description provided for @onb5Title.
  ///
  /// In en, this message translates to:
  /// **'Get a 25% coupon'**
  String get onb5Title;

  /// No description provided for @onb5Body.
  ///
  /// In en, this message translates to:
  /// **'Four stamps at one restaurant in a month unlock a 25% coupon.'**
  String get onb5Body;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile phone number'**
  String get phoneLabel;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {s}s'**
  String resendIn(int s);

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailLabel;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms and Privacy Policy'**
  String get acceptTerms;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'The code is not correct.'**
  String get errWrongCode;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get errTooMany;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet.'**
  String get errNetwork;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errGeneric;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @todaysDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Today\'s discounts'**
  String get todaysDiscounts;

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @noRestaurants.
  ///
  /// In en, this message translates to:
  /// **'No restaurants in this area yet'**
  String get noRestaurants;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants'**
  String get search;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @sortDiscount.
  ///
  /// In en, this message translates to:
  /// **'Highest discount'**
  String get sortDiscount;

  /// No description provided for @sortRated.
  ///
  /// In en, this message translates to:
  /// **'Best rated'**
  String get sortRated;

  /// No description provided for @openToday.
  ///
  /// In en, this message translates to:
  /// **'Discount today'**
  String get openToday;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'{p}% off'**
  String discountPercent(int p);

  /// No description provided for @discountDays.
  ///
  /// In en, this message translates to:
  /// **'Discount days'**
  String get discountDays;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @ratings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratings;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @scanHere.
  ///
  /// In en, this message translates to:
  /// **'Scan here'**
  String get scanHere;

  /// No description provided for @yourStamps.
  ///
  /// In en, this message translates to:
  /// **'Your stamps: {n} of 4'**
  String yourStamps(int n);

  /// No description provided for @days_0.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get days_0;

  /// No description provided for @days_1.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get days_1;

  /// No description provided for @days_2.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get days_2;

  /// No description provided for @days_3.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get days_3;

  /// No description provided for @days_4.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get days_4;

  /// No description provided for @days_5.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get days_5;

  /// No description provided for @days_6.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get days_6;

  /// No description provided for @wrongDay.
  ///
  /// In en, this message translates to:
  /// **'{name} gives its discount on {days}. Come back then.'**
  String wrongDay(String name, String days);

  /// No description provided for @useMyCoupon.
  ///
  /// In en, this message translates to:
  /// **'Use my coupon'**
  String get useMyCoupon;

  /// No description provided for @errTooFar.
  ///
  /// In en, this message translates to:
  /// **'You are not at a Tabetai restaurant.'**
  String get errTooFar;

  /// No description provided for @errWeakGps.
  ///
  /// In en, this message translates to:
  /// **'We can\'t confirm where you are. Move outdoors and retry.'**
  String get errWeakGps;

  /// No description provided for @errClosed.
  ///
  /// In en, this message translates to:
  /// **'This restaurant is closed right now.'**
  String get errClosed;

  /// No description provided for @errAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'You already used your discount here today. Come back on your next discount day.'**
  String get errAlreadyUsed;

  /// No description provided for @errQrExpired.
  ///
  /// In en, this message translates to:
  /// **'This QR is out of date. Ask staff to refresh it.'**
  String get errQrExpired;

  /// No description provided for @errQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a Tabetai QR code.'**
  String get errQrInvalid;

  /// No description provided for @errBillDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This bill photo was already used.'**
  String get errBillDuplicate;

  /// No description provided for @errSuspended.
  ///
  /// In en, this message translates to:
  /// **'Scanning is paused for your account.'**
  String get errSuspended;

  /// No description provided for @errSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to keep using Tabetai.'**
  String get errSubscription;

  /// No description provided for @errMock.
  ///
  /// In en, this message translates to:
  /// **'Mock locations are not allowed.'**
  String get errMock;

  /// No description provided for @locTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get locTitle;

  /// No description provided for @locBody.
  ///
  /// In en, this message translates to:
  /// **'Tabetai uses your location only when you scan, to confirm you are at the restaurant.'**
  String get locBody;

  /// No description provided for @locAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get locAllow;

  /// No description provided for @checkLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get checkLocation;

  /// No description provided for @checkDay.
  ///
  /// In en, this message translates to:
  /// **'Discount day'**
  String get checkDay;

  /// No description provided for @checkRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get checkRestaurant;

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the restaurant QR'**
  String get scanQrHint;

  /// No description provided for @takeBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the bill'**
  String get takeBillPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get usePhoto;

  /// No description provided for @billAmount.
  ///
  /// In en, this message translates to:
  /// **'Bill amount'**
  String get billAmount;

  /// No description provided for @youSave.
  ///
  /// In en, this message translates to:
  /// **'You save'**
  String get youSave;

  /// No description provided for @youPay.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get youPay;

  /// No description provided for @billBefore.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billBefore;

  /// No description provided for @cancelVisitQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this visit?'**
  String get cancelVisitQ;

  /// No description provided for @showCashier.
  ///
  /// In en, this message translates to:
  /// **'Show to the cashier'**
  String get showCashier;

  /// No description provided for @holdToClose.
  ///
  /// In en, this message translates to:
  /// **'Hold to close'**
  String get holdToClose;

  /// No description provided for @closeWarning.
  ///
  /// In en, this message translates to:
  /// **'Closing now may stop the cashier from seeing this.'**
  String get closeWarning;

  /// No description provided for @stampEarned.
  ///
  /// In en, this message translates to:
  /// **'Stamp collected!'**
  String get stampEarned;

  /// No description provided for @couponUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Coupon unlocked!'**
  String get couponUnlocked;

  /// No description provided for @couponUnlockedBody.
  ///
  /// In en, this message translates to:
  /// **'25% off at {name}.'**
  String couponUnlockedBody(String name);

  /// No description provided for @stampsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get stampsTitle;

  /// No description provided for @stampsLeft.
  ///
  /// In en, this message translates to:
  /// **'{d} days left this month'**
  String stampsLeft(int d);

  /// No description provided for @noStamps.
  ///
  /// In en, this message translates to:
  /// **'No stamps this month'**
  String get noStamps;

  /// No description provided for @findRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Find a restaurant'**
  String get findRestaurant;

  /// No description provided for @receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receipts;

  /// No description provided for @noReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get noReceipts;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @rated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get rated;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get statusEdited;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @editHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get editHistory;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get rateTitle;

  /// No description provided for @rateComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get rateComment;

  /// No description provided for @thanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thanks;

  /// No description provided for @coupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get coupons;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get used;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {d}'**
  String validUntil(String d);

  /// No description provided for @useCoupon.
  ///
  /// In en, this message translates to:
  /// **'Use coupon'**
  String get useCoupon;

  /// No description provided for @noCoupons.
  ///
  /// In en, this message translates to:
  /// **'No coupons here'**
  String get noCoupons;

  /// No description provided for @couponRules.
  ///
  /// In en, this message translates to:
  /// **'One use. Not combined with the daily discount. Earns no stamp.'**
  String get couponRules;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges & Discounts'**
  String get badgesTitle;

  /// No description provided for @savedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Saved this month'**
  String get savedThisMonth;

  /// No description provided for @savedTotal.
  ///
  /// In en, this message translates to:
  /// **'Saved in total'**
  String get savedTotal;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restore;

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @stamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get stamps;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageJa.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJa;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @pushSettings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get pushSettings;

  /// No description provided for @prefs.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get prefs;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @downloadData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get downloadData;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faq;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @reportCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reportCategory;

  /// No description provided for @reportWrongAmount.
  ///
  /// In en, this message translates to:
  /// **'Wrong amount'**
  String get reportWrongAmount;

  /// No description provided for @reportRefused.
  ///
  /// In en, this message translates to:
  /// **'Restaurant refused the discount'**
  String get reportRefused;

  /// No description provided for @reportBill.
  ///
  /// In en, this message translates to:
  /// **'Bill problem'**
  String get reportBill;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportOther;

  /// No description provided for @reportText.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get reportText;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Reference {ref}'**
  String reportSent(String ref);

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Eat more, pay less'**
  String get paywallTitle;

  /// No description provided for @paywallB1.
  ///
  /// In en, this message translates to:
  /// **'Discounts on your restaurant\'s chosen days'**
  String get paywallB1;

  /// No description provided for @paywallB2.
  ///
  /// In en, this message translates to:
  /// **'Stamps and 25% coupons'**
  String get paywallB2;

  /// No description provided for @paywallB3.
  ///
  /// In en, this message translates to:
  /// **'Receipts and ratings'**
  String get paywallB3;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @renewalText.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel anytime in your store settings.'**
  String get renewalText;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offline;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Pause discounts'**
  String get paused;

  /// No description provided for @minPurchase.
  ///
  /// In en, this message translates to:
  /// **'Minimum {amount}'**
  String minPurchase(String amount);

  /// No description provided for @minPurchaseLong.
  ///
  /// In en, this message translates to:
  /// **'Minimum purchase {amount} per visit, same on both discount days. Below it there is no discount and no stamp.'**
  String minPurchaseLong(String amount);

  /// No description provided for @belowMinTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill is below the minimum'**
  String get belowMinTitle;

  /// No description provided for @belowMinBody.
  ///
  /// In en, this message translates to:
  /// **'We read your bill as {bill}. {name} needs at least {min} to give the discount and a stamp.'**
  String belowMinBody(String bill, String name, String min);

  /// No description provided for @belowMinNote.
  ///
  /// In en, this message translates to:
  /// **'No discount was applied and no stamp was added. This visit did not use up your discount for today.'**
  String get belowMinNote;

  /// No description provided for @belowMinWarn.
  ///
  /// In en, this message translates to:
  /// **'Below the minimum of {min}. No discount or stamp for this bill.'**
  String belowMinWarn(String min);

  /// No description provided for @belowMinRetake.
  ///
  /// In en, this message translates to:
  /// **'The amount is wrong? Retake the photo'**
  String get belowMinRetake;

  /// No description provided for @errBelowMin.
  ///
  /// In en, this message translates to:
  /// **'The bill is below the restaurant\'s minimum purchase.'**
  String get errBelowMin;

  /// No description provided for @minPurchaseSetting.
  ///
  /// In en, this message translates to:
  /// **'Minimum purchase'**
  String get minPurchaseSetting;

  /// No description provided for @deleteWarn.
  ///
  /// In en, this message translates to:
  /// **'Your account and personal data will be removed. This cannot be undone.'**
  String get deleteWarn;

  /// No description provided for @deleteSubNote.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account does not cancel your store subscription. Manage it in your App Store or Google Play settings.'**
  String get deleteSubNote;

  /// No description provided for @deleteSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send SMS code'**
  String get deleteSendCode;

  /// No description provided for @deleteEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to confirm.'**
  String get deleteEnterCode;

  /// No description provided for @deleteConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteConfirmBtn;

  /// No description provided for @avatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get avatarTitle;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSaved;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailInvalid;

  /// No description provided for @phoneReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone number cannot be changed'**
  String get phoneReadOnly;

  /// No description provided for @legalPending.
  ///
  /// In en, this message translates to:
  /// **'This text will be published before launch.'**
  String get legalPending;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'How does the discount work?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'Each restaurant gives a fixed discount on 2 days of the week. Scan the restaurant QR, photograph your bill and show the result to the cashier.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'What is the minimum purchase?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'Each restaurant sets a minimum of ¥500 or ¥1,000. Below it there is no discount and no stamp, and you can try again the same day.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'How do stamps and coupons work?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'You get 1 stamp per discount visit. 4 stamps at one restaurant in a month give you a 25% coupon valid for 30 days.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In en, this message translates to:
  /// **'Can I use a photo from my gallery?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In en, this message translates to:
  /// **'No. The bill must be photographed live with the camera.'**
  String get faqA4;

  /// No description provided for @faqQ5.
  ///
  /// In en, this message translates to:
  /// **'Why can I not scan?'**
  String get faqQ5;

  /// No description provided for @faqA5.
  ///
  /// In en, this message translates to:
  /// **'You must be within 50 m of the restaurant, on one of its discount days, while it is open.'**
  String get faqA5;

  /// No description provided for @faqQ6.
  ///
  /// In en, this message translates to:
  /// **'How do I rate a visit?'**
  String get faqQ6;

  /// No description provided for @faqA6.
  ///
  /// In en, this message translates to:
  /// **'Open the receipt and tap Rate within 14 days.'**
  String get faqA6;

  /// No description provided for @ownerTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get ownerTitle;

  /// No description provided for @ownerOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get ownerOverview;

  /// No description provided for @ownerMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get ownerMenu;

  /// No description provided for @ownerDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get ownerDiscount;

  /// No description provided for @ownerTx.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get ownerTx;

  /// No description provided for @ownerReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get ownerReviews;

  /// No description provided for @visitsToday.
  ///
  /// In en, this message translates to:
  /// **'Visits today'**
  String get visitsToday;

  /// No description provided for @discountGiven.
  ///
  /// In en, this message translates to:
  /// **'Discount given'**
  String get discountGiven;

  /// No description provided for @flaggedLabel.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get flaggedLabel;

  /// No description provided for @visitsLatest.
  ///
  /// In en, this message translates to:
  /// **'Visits (latest 200)'**
  String get visitsLatest;

  /// No description provided for @showQr.
  ///
  /// In en, this message translates to:
  /// **'QR code & poster'**
  String get showQr;

  /// No description provided for @qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant QR'**
  String get qrTitle;

  /// No description provided for @qrHint.
  ///
  /// In en, this message translates to:
  /// **'Your permanent QR code. Print the poster and display it at your counter.'**
  String get qrHint;

  /// No description provided for @addDish.
  ///
  /// In en, this message translates to:
  /// **'Add dish'**
  String get addDish;

  /// No description provided for @editDish.
  ///
  /// In en, this message translates to:
  /// **'Edit dish'**
  String get editDish;

  /// No description provided for @dishName.
  ///
  /// In en, this message translates to:
  /// **'Dish name'**
  String get dishName;

  /// No description provided for @dishPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (¥, optional)'**
  String get dishPrice;

  /// No description provided for @dishHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get dishHidden;

  /// No description provided for @dishLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Free plan limit reached'**
  String get dishLimitTitle;

  /// No description provided for @dishLimitBody.
  ///
  /// In en, this message translates to:
  /// **'The free plan allows up to 6 dishes. Upgrade to Premium for unlimited dishes.'**
  String get dishLimitBody;

  /// No description provided for @discountDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount days (choose exactly 2)'**
  String get discountDaysLabel;

  /// No description provided for @percentLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount percentage'**
  String get percentLabel;

  /// No description provided for @scheduleChange.
  ///
  /// In en, this message translates to:
  /// **'Schedule change'**
  String get scheduleChange;

  /// No description provided for @pendingChangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending change'**
  String get pendingChangeLabel;

  /// No description provided for @changeRule.
  ///
  /// In en, this message translates to:
  /// **'A change is allowed once every 2 months and starts on the 1st of a month.'**
  String get changeRule;

  /// No description provided for @editAmount.
  ///
  /// In en, this message translates to:
  /// **'Edit amount'**
  String get editAmount;

  /// No description provided for @cancelVisit.
  ///
  /// In en, this message translates to:
  /// **'Cancel visit'**
  String get cancelVisit;

  /// No description provided for @newAmount.
  ///
  /// In en, this message translates to:
  /// **'Correct bill total (¥)'**
  String get newAmount;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get reasonLabel;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done. The customer was notified.'**
  String get actionDone;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get noItems;

  /// No description provided for @ownerNoRestaurant.
  ///
  /// In en, this message translates to:
  /// **'No restaurant found for this account.'**
  String get ownerNoRestaurant;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Please update Tabetai to keep using it.'**
  String get forceUpdateBody;

  /// No description provided for @forceUpdateBtn.
  ///
  /// In en, this message translates to:
  /// **'Open store'**
  String get forceUpdateBtn;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBanner;

  /// No description provided for @changeScheduled.
  ///
  /// In en, this message translates to:
  /// **'Change scheduled. It starts on {date}.'**
  String changeScheduled(String date);

  /// No description provided for @minPurchaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum purchase (¥500 or ¥1,000)'**
  String get minPurchaseLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @errChangeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'You can change the discount again on {date}.'**
  String errChangeTooSoon(String date);

  /// No description provided for @addedDishFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first dish'**
  String get addedDishFirst;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @errDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit of 3 discounts today.'**
  String get errDailyLimit;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get errRateLimited;

  /// No description provided for @errVisitOpen.
  ///
  /// In en, this message translates to:
  /// **'You already have a visit in progress. Finish or cancel it first.'**
  String get errVisitOpen;

  /// No description provided for @errSelfScan.
  ///
  /// In en, this message translates to:
  /// **'Restaurant owners cannot use discounts at their own restaurant.'**
  String get errSelfScan;

  /// No description provided for @errVisitExpired.
  ///
  /// In en, this message translates to:
  /// **'This visit has expired. Please scan again.'**
  String get errVisitExpired;

  /// No description provided for @errBillInvalid.
  ///
  /// In en, this message translates to:
  /// **'We could not accept this photo. Please take a new photo of your bill.'**
  String get errBillInvalid;

  /// No description provided for @errBillUnreadable.
  ///
  /// In en, this message translates to:
  /// **'We could not read the bill. Please retake the photo.'**
  String get errBillUnreadable;

  /// No description provided for @errAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid bill amount (¥300 or more).'**
  String get errAmountInvalid;

  /// No description provided for @errCouponInvalid.
  ///
  /// In en, this message translates to:
  /// **'This coupon cannot be used here.'**
  String get errCouponInvalid;

  /// No description provided for @errRatingClosed.
  ///
  /// In en, this message translates to:
  /// **'The rating period (14 days) has ended.'**
  String get errRatingClosed;

  /// No description provided for @errAlreadyRated.
  ///
  /// In en, this message translates to:
  /// **'You already rated this visit.'**
  String get errAlreadyRated;

  /// No description provided for @errReauth.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your phone number again.'**
  String get errReauth;

  /// No description provided for @ownerStart.
  ///
  /// In en, this message translates to:
  /// **'I own a restaurant'**
  String get ownerStart;

  /// No description provided for @regTitle.
  ///
  /// In en, this message translates to:
  /// **'Register your restaurant'**
  String get regTitle;

  /// No description provided for @regIntro.
  ///
  /// In en, this message translates to:
  /// **'Fill in the form. We review every restaurant before it appears in the app.'**
  String get regIntro;

  /// No description provided for @secInfo.
  ///
  /// In en, this message translates to:
  /// **'Restaurant info'**
  String get secInfo;

  /// No description provided for @secLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get secLocation;

  /// No description provided for @secHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get secHours;

  /// No description provided for @secDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get secDiscount;

  /// No description provided for @secPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get secPhotos;

  /// No description provided for @secLicense.
  ///
  /// In en, this message translates to:
  /// **'Business license'**
  String get secLicense;

  /// No description provided for @nameJaLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (Japanese)'**
  String get nameJaLabel;

  /// No description provided for @nameEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (English, optional)'**
  String get nameEnLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @phoneShopLabel.
  ///
  /// In en, this message translates to:
  /// **'Restaurant phone (optional)'**
  String get phoneShopLabel;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location (be at the restaurant)'**
  String get useMyLocation;

  /// No description provided for @locationSet.
  ///
  /// In en, this message translates to:
  /// **'Location saved'**
  String get locationSet;

  /// No description provided for @locationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Set the location first'**
  String get locationNeeded;

  /// No description provided for @radiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan radius (m)'**
  String get radiusLabel;

  /// No description provided for @closedDay.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedDay;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get closesAt;

  /// No description provided for @twoDaysNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose exactly 2 discount days'**
  String get twoDaysNeeded;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'The first photo is the cover (up to 6)'**
  String get coverPhoto;

  /// No description provided for @licenseHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo of your business license. It is only seen by our team.'**
  String get licenseHint;

  /// No description provided for @licenseNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add the license photo'**
  String get licenseNeeded;

  /// No description provided for @licenseAdded.
  ///
  /// In en, this message translates to:
  /// **'License photo added'**
  String get licenseAdded;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get submitApplication;

  /// No description provided for @applicationSent.
  ///
  /// In en, this message translates to:
  /// **'Application sent. We will tell you when it is reviewed.'**
  String get applicationSent;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Under review. Your restaurant is hidden until it is approved.'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get statusRejected;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Discounts are paused'**
  String get statusPaused;

  /// No description provided for @statusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant is suspended. Contact support.'**
  String get statusSuspended;

  /// No description provided for @pauseDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Pause discounts'**
  String get pauseDiscounts;

  /// No description provided for @pauseHint.
  ///
  /// In en, this message translates to:
  /// **'While paused, customers cannot scan (shown as closed).'**
  String get pauseHint;

  /// No description provided for @restProfile.
  ///
  /// In en, this message translates to:
  /// **'Restaurant profile'**
  String get restProfile;

  /// No description provided for @staffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff & access'**
  String get staffTitle;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan & billing'**
  String get planTitle;

  /// No description provided for @menuMore.
  ///
  /// In en, this message translates to:
  /// **'Restaurant menu'**
  String get menuMore;

  /// No description provided for @inviteStaff.
  ///
  /// In en, this message translates to:
  /// **'Invite staff'**
  String get inviteStaff;

  /// No description provided for @staffPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number (+81...)'**
  String get staffPhone;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff (view only)'**
  String get roleStaff;

  /// No description provided for @staffAdded.
  ///
  /// In en, this message translates to:
  /// **'Staff added'**
  String get staffAdded;

  /// No description provided for @staffInvited.
  ///
  /// In en, this message translates to:
  /// **'Invite saved. It starts when they sign up.'**
  String get staffInvited;

  /// No description provided for @staffRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get staffRemove;

  /// No description provided for @staffNone.
  ///
  /// In en, this message translates to:
  /// **'No staff yet (max 5)'**
  String get staffNone;

  /// No description provided for @staffLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached 5 staff.'**
  String get staffLimit;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// No description provided for @planPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get planPremium;

  /// No description provided for @planCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planCurrent;

  /// No description provided for @planFreeBody.
  ///
  /// In en, this message translates to:
  /// **'Up to 6 dishes. No commission.'**
  String get planFreeBody;

  /// No description provided for @planPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'Unlimited dishes and extra analytics. Price to be announced.'**
  String get planPremiumBody;

  /// No description provided for @planSoon.
  ///
  /// In en, this message translates to:
  /// **'Premium is coming soon'**
  String get planSoon;

  /// No description provided for @replyReview.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyReview;

  /// No description provided for @replyHint.
  ///
  /// In en, this message translates to:
  /// **'Your reply (max 200 characters, once)'**
  String get replyHint;

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get yourReply;

  /// No description provided for @reportReview.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportReview;

  /// No description provided for @reportReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Why is this review abusive?'**
  String get reportReviewHint;

  /// No description provided for @reportReviewSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent to our team.'**
  String get reportReviewSent;

  /// No description provided for @errStaffLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit of 5 staff.'**
  String get errStaffLimit;

  /// No description provided for @errAlreadyReplied.
  ///
  /// In en, this message translates to:
  /// **'You already replied to this review.'**
  String get errAlreadyReplied;

  /// No description provided for @errAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This is already registered.'**
  String get errAlreadyRegistered;

  /// No description provided for @catSushi.
  ///
  /// In en, this message translates to:
  /// **'Sushi'**
  String get catSushi;

  /// No description provided for @catRamen.
  ///
  /// In en, this message translates to:
  /// **'Ramen'**
  String get catRamen;

  /// No description provided for @catIzakaya.
  ///
  /// In en, this message translates to:
  /// **'Izakaya'**
  String get catIzakaya;

  /// No description provided for @catCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get catCafe;

  /// No description provided for @catYakiniku.
  ///
  /// In en, this message translates to:
  /// **'Yakiniku'**
  String get catYakiniku;

  /// No description provided for @catNoodles.
  ///
  /// In en, this message translates to:
  /// **'Udon / Soba'**
  String get catNoodles;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'Use the phone number of your account.'**
  String get signInBody;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get verifyPhoneTitle;

  /// No description provided for @verifyPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Please verify your phone number to start using your discounts. One phone number can only be used for one account.'**
  String get verifyPhoneBody;

  /// No description provided for @verifyPhoneBodyScan.
  ///
  /// In en, this message translates to:
  /// **'To scan at a restaurant, verify your phone number first. One phone number can only be used for one account.'**
  String get verifyPhoneBodyScan;

  /// No description provided for @verifyPhoneRow.
  ///
  /// In en, this message translates to:
  /// **'Verify phone number'**
  String get verifyPhoneRow;

  /// No description provided for @existingAccountFound.
  ///
  /// In en, this message translates to:
  /// **'We found your existing account and signed you in. Restoring your subscription…'**
  String get existingAccountFound;

  /// No description provided for @errPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number to continue.'**
  String get errPhoneRequired;

  /// No description provided for @errPhoneInUse.
  ///
  /// In en, this message translates to:
  /// **'This phone number already belongs to another account.'**
  String get errPhoneInUse;

  /// No description provided for @phoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Phone verified'**
  String get phoneVerified;

  /// No description provided for @deleteNoPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and personal data will be removed. This cannot be undone.'**
  String get deleteNoPhoneBody;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @continueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueApple;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get signInEmail;

  /// No description provided for @signInPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone number'**
  String get signInPhoneTitle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, we sent a link to reset the password.'**
  String get resetSent;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first.'**
  String get enterEmailFirst;

  /// No description provided for @errWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errWrongLogin;

  /// No description provided for @errAccountExistsOther.
  ///
  /// In en, this message translates to:
  /// **'This email is already used with another sign-in method. Use that method.'**
  String get errAccountExistsOther;

  /// No description provided for @signUpOr.
  ///
  /// In en, this message translates to:
  /// **'Or create your account with your details'**
  String get signUpOr;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters. You will use it to sign in with your email.'**
  String get passwordHint;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Use \"I already have an account\".'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password: at least 8 characters, a capital letter and a symbol.'**
  String get errWeakPassword;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailRequired;

  /// No description provided for @verifyDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this phone'**
  String get verifyDeviceTitle;

  /// No description provided for @verifyDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, we will send a code to your phone number {phone}. This is needed once on every new phone.'**
  String verifyDeviceBody(String phone);

  /// No description provided for @errDeviceNotTrusted.
  ///
  /// In en, this message translates to:
  /// **'Confirm this phone with an SMS code first.'**
  String get errDeviceNotTrusted;

  /// No description provided for @deviceConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This phone is confirmed'**
  String get deviceConfirmed;

  /// No description provided for @qrPrintBtn.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get qrPrintBtn;

  /// No description provided for @qrRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Create a new QR code'**
  String get qrRegenerate;

  /// No description provided for @qrRegenerateWarn.
  ///
  /// In en, this message translates to:
  /// **'The old printed QR code will stop working. Use this only if the code was copied or misused. Then print the new poster.'**
  String get qrRegenerateWarn;

  /// No description provided for @qrRegenerated.
  ///
  /// In en, this message translates to:
  /// **'New QR code created. Print the new poster.'**
  String get qrRegenerated;

  /// No description provided for @qrPrintTip.
  ///
  /// In en, this message translates to:
  /// **'Print this and put it at your counter. Customers must be at your restaurant to use it.'**
  String get qrPrintTip;

  /// No description provided for @tabNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get tabNearby;

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'MENU'**
  String get menuTitle;

  /// No description provided for @menuActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate Tabetai'**
  String get menuActivate;

  /// No description provided for @menuActivateSub.
  ///
  /// In en, this message translates to:
  /// **'Unlock discounts and stamps'**
  String get menuActivateSub;

  /// No description provided for @menuPlan.
  ///
  /// In en, this message translates to:
  /// **'Tabetai plan'**
  String get menuPlan;

  /// No description provided for @menuPlanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get menuPlanActive;

  /// No description provided for @menuUpgrade.
  ///
  /// In en, this message translates to:
  /// **'UPGRADE'**
  String get menuUpgrade;

  /// No description provided for @menuActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get menuActive;

  /// No description provided for @menuHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get menuHome;

  /// No description provided for @menuStamps.
  ///
  /// In en, this message translates to:
  /// **'My Stamps'**
  String get menuStamps;

  /// No description provided for @menuReceipts.
  ///
  /// In en, this message translates to:
  /// **'My Receipts'**
  String get menuReceipts;

  /// No description provided for @menuFavourites.
  ///
  /// In en, this message translates to:
  /// **'My Favourites'**
  String get menuFavourites;

  /// No description provided for @menuReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Report'**
  String get menuReport;

  /// No description provided for @menuNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get menuNew;

  /// No description provided for @menuRate.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get menuRate;

  /// No description provided for @menuShare.
  ///
  /// In en, this message translates to:
  /// **'Share the App'**
  String get menuShare;

  /// No description provided for @menuSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get menuSoon;

  /// No description provided for @homeMorning.
  ///
  /// In en, this message translates to:
  /// **'GOOD MORNING'**
  String get homeMorning;

  /// No description provided for @homeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'GOOD AFTERNOON'**
  String get homeAfternoon;

  /// No description provided for @homeEvening.
  ///
  /// In en, this message translates to:
  /// **'GOOD EVENING'**
  String get homeEvening;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get homeToday;

  /// No description provided for @homeTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'ALL TIME TOTAL SAVED'**
  String get homeTotalSaved;

  /// No description provided for @homeStampsProgress.
  ///
  /// In en, this message translates to:
  /// **'STAMP CARDS IN PROGRESS'**
  String get homeStampsProgress;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ›'**
  String get homeSeeAll;

  /// No description provided for @homeCouponsReady.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 coupon ready to use} other{{n} coupons ready to use}}'**
  String homeCouponsReady(num n);

  /// No description provided for @homeDiscountToday.
  ///
  /// In en, this message translates to:
  /// **'DISCOUNT TODAY'**
  String get homeDiscountToday;

  /// No description provided for @homeNearest.
  ///
  /// In en, this message translates to:
  /// **'NEAREST RESTAURANTS'**
  String get homeNearest;

  /// No description provided for @homeStampsAt.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 stamp} other{{n} stamps}}'**
  String homeStampsAt(num n);

  /// No description provided for @errLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load this ({code}). Try again.'**
  String errLoad(String code);

  /// No description provided for @stampsHeader.
  ///
  /// In en, this message translates to:
  /// **'MY STAMP CARDS'**
  String get stampsHeader;

  /// No description provided for @stampsRule.
  ///
  /// In en, this message translates to:
  /// **'4 stamps at the same restaurant = 25% coupon, valid 30 days'**
  String get stampsRule;

  /// No description provided for @stampsCounterCoupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get stampsCounterCoupons;

  /// No description provided for @stampsCounterProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stampsCounterProgress;

  /// No description provided for @stampsCounterRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get stampsCounterRestaurants;

  /// No description provided for @stampsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants...'**
  String get stampsSearch;

  /// No description provided for @stampsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get stampsAll;

  /// No description provided for @stampsCouponsReady.
  ///
  /// In en, this message translates to:
  /// **'COUPONS READY 🎉'**
  String get stampsCouponsReady;

  /// No description provided for @stampsInProgress.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get stampsInProgress;

  /// No description provided for @stampsCouponTag.
  ///
  /// In en, this message translates to:
  /// **'COUPON'**
  String get stampsCouponTag;

  /// No description provided for @stampsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'🎉 25% coupon unlocked'**
  String get stampsUnlocked;

  /// No description provided for @stampsMoreVisit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more visit this month for a 25% coupon} other{{n} more visits this month for a 25% coupon}}'**
  String stampsMoreVisit(num n);

  /// No description provided for @rstDiscountOnly.
  ///
  /// In en, this message translates to:
  /// **'Discount today only'**
  String get rstDiscountOnly;

  /// No description provided for @rstFilterByDay.
  ///
  /// In en, this message translates to:
  /// **'FILTER BY DAY'**
  String get rstFilterByDay;

  /// No description provided for @rstAll.
  ///
  /// In en, this message translates to:
  /// **'All Restaurants'**
  String get rstAll;

  /// No description provided for @rstOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Open today'**
  String get rstOpenToday;

  /// No description provided for @rstOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get rstOff;

  /// No description provided for @rstSearch.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants or cuisine'**
  String get rstSearch;

  /// No description provided for @rstTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 restaurant with discount today} other{{n} restaurants with discount today}}'**
  String rstTodayCount(num n);

  /// No description provided for @detNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {day}'**
  String detNext(Object day);

  /// No description provided for @detGoThere.
  ///
  /// In en, this message translates to:
  /// **'Go There'**
  String get detGoThere;

  /// No description provided for @detRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings & reviews'**
  String get detRatings;

  /// No description provided for @detVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified visits only'**
  String get detVerified;

  /// No description provided for @detRatingsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} ratings'**
  String detRatingsCount(Object n);

  /// No description provided for @detTodayBanner.
  ///
  /// In en, this message translates to:
  /// **'Discount today!'**
  String get detTodayBanner;

  /// No description provided for @detDiscountDays.
  ///
  /// In en, this message translates to:
  /// **'DISCOUNT DAYS'**
  String get detDiscountDays;

  /// No description provided for @nbDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get nbDistance;

  /// No description provided for @nbCount.
  ///
  /// In en, this message translates to:
  /// **'Restaurants ({n})'**
  String nbCount(Object n);

  /// No description provided for @nbKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String nbKm(Object km);

  /// No description provided for @rcptTitle.
  ///
  /// In en, this message translates to:
  /// **'My receipts'**
  String get rcptTitle;

  /// No description provided for @rcptSub.
  ///
  /// In en, this message translates to:
  /// **'Every discount you applied. Show a receipt to the restaurant if the amount needs fixing.'**
  String get rcptSub;

  /// No description provided for @rcptTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SAVED'**
  String get rcptTotalSaved;

  /// No description provided for @rcptVisits.
  ///
  /// In en, this message translates to:
  /// **'VISITS'**
  String get rcptVisits;

  /// No description provided for @rcptAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rcptAll;

  /// No description provided for @rcptToRate.
  ///
  /// In en, this message translates to:
  /// **'To rate'**
  String get rcptToRate;

  /// No description provided for @rcptPaid.
  ///
  /// In en, this message translates to:
  /// **'YOU PAID'**
  String get rcptPaid;

  /// No description provided for @rcptSavedLine.
  ///
  /// In en, this message translates to:
  /// **'saved'**
  String get rcptSavedLine;

  /// No description provided for @rcptBillTotal.
  ///
  /// In en, this message translates to:
  /// **'Bill total'**
  String get rcptBillTotal;

  /// No description provided for @rcptDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get rcptDiscount;

  /// No description provided for @rcptYourRating.
  ///
  /// In en, this message translates to:
  /// **'YOUR RATING'**
  String get rcptYourRating;

  /// No description provided for @notifSub.
  ///
  /// In en, this message translates to:
  /// **'You also get these as push notifications.'**
  String get notifSub;

  /// No description provided for @cpnTitle.
  ///
  /// In en, this message translates to:
  /// **'My coupons'**
  String get cpnTitle;

  /// No description provided for @cpnSub.
  ///
  /// In en, this message translates to:
  /// **'Earned with 4 stamps at the same restaurant.'**
  String get cpnSub;

  /// No description provided for @cpnReady.
  ///
  /// In en, this message translates to:
  /// **'READY TO USE'**
  String get cpnReady;

  /// No description provided for @cpnNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT TO EXPIRE'**
  String get cpnNext;

  /// No description provided for @cpnDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Today} =1{1 day left} other{{n} days left}}'**
  String cpnDaysLeft(num n);

  /// No description provided for @cpnIn.
  ///
  /// In en, this message translates to:
  /// **'in {n, plural, =1{1 day} other{{n} days}}'**
  String cpnIn(num n);

  /// No description provided for @cpnOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get cpnOff;

  /// No description provided for @cpnWholeBill.
  ///
  /// In en, this message translates to:
  /// **'off your whole bill'**
  String get cpnWholeBill;

  /// No description provided for @cpnHow.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get cpnHow;

  /// No description provided for @cpnStep1.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code'**
  String get cpnStep1;

  /// No description provided for @cpnStep2.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your bill'**
  String get cpnStep2;

  /// No description provided for @cpnStep3.
  ///
  /// In en, this message translates to:
  /// **'Check the total'**
  String get cpnStep3;

  /// No description provided for @cpnStep4.
  ///
  /// In en, this message translates to:
  /// **'Show the screen and pay'**
  String get cpnStep4;

  /// No description provided for @cpnNoStamp.
  ///
  /// In en, this message translates to:
  /// **'No new stamp with this coupon'**
  String get cpnNoStamp;

  /// No description provided for @bdgCurrent.
  ///
  /// In en, this message translates to:
  /// **'CURRENT BADGE'**
  String get bdgCurrent;

  /// No description provided for @bdgSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved'**
  String bdgSaved(Object amount);

  /// No description provided for @bdgNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT BADGE'**
  String get bdgNext;

  /// No description provided for @bdgToGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String bdgToGo(Object amount);

  /// No description provided for @bdgAll.
  ///
  /// In en, this message translates to:
  /// **'ALL 10 BADGES'**
  String get bdgAll;

  /// No description provided for @bdgEarned.
  ///
  /// In en, this message translates to:
  /// **'earned'**
  String get bdgEarned;

  /// No description provided for @bdgLocked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get bdgLocked;

  /// No description provided for @bdgTag.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get bdgTag;

  /// No description provided for @mrTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Report'**
  String get mrTitle;

  /// No description provided for @mrSub.
  ///
  /// In en, this message translates to:
  /// **'Your discount history'**
  String get mrSub;

  /// No description provided for @mrExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get mrExport;

  /// No description provided for @mrSavedMonth.
  ///
  /// In en, this message translates to:
  /// **'SAVED THIS MONTH'**
  String get mrSavedMonth;

  /// No description provided for @mrVisits.
  ///
  /// In en, this message translates to:
  /// **'VISITS'**
  String get mrVisits;

  /// No description provided for @mrDiscount.
  ///
  /// In en, this message translates to:
  /// **'discount'**
  String get mrDiscount;

  /// No description provided for @prfCouponsUsed.
  ///
  /// In en, this message translates to:
  /// **'COUPONS USED'**
  String get prfCouponsUsed;

  /// No description provided for @prfStampsTotal.
  ///
  /// In en, this message translates to:
  /// **'STAMPS TOTAL'**
  String get prfStampsTotal;

  /// No description provided for @prfRestaurants.
  ///
  /// In en, this message translates to:
  /// **'RESTAURANTS'**
  String get prfRestaurants;

  /// No description provided for @prfTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SAVED'**
  String get prfTotalSaved;

  /// No description provided for @prfNextBadge.
  ///
  /// In en, this message translates to:
  /// **'NEXT BADGE'**
  String get prfNextBadge;

  /// No description provided for @stNotifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get stNotifications;

  /// No description provided for @stDiscountAlerts.
  ///
  /// In en, this message translates to:
  /// **'Discount day alerts'**
  String get stDiscountAlerts;

  /// No description provided for @stDiscountAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'When a favourite restaurant has a discount today'**
  String get stDiscountAlertsSub;

  /// No description provided for @stCouponRem.
  ///
  /// In en, this message translates to:
  /// **'Coupon reminders'**
  String get stCouponRem;

  /// No description provided for @stCouponRemSub.
  ///
  /// In en, this message translates to:
  /// **'Before a coupon expires'**
  String get stCouponRemSub;

  /// No description provided for @stVisitsSub.
  ///
  /// In en, this message translates to:
  /// **'Receipts and ratings'**
  String get stVisitsSub;

  /// No description provided for @stPrefs.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get stPrefs;

  /// No description provided for @stPrivacy.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY'**
  String get stPrivacy;

  /// No description provided for @stAccount.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get stAccount;

  /// No description provided for @stSupport.
  ///
  /// In en, this message translates to:
  /// **'SUPPORT'**
  String get stSupport;

  /// No description provided for @stLegal.
  ///
  /// In en, this message translates to:
  /// **'LEGAL'**
  String get stLegal;

  /// No description provided for @pwKicker.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATE TABETAI'**
  String get pwKicker;

  /// No description provided for @pwHeadline.
  ///
  /// In en, this message translates to:
  /// **'Eat more, pay less'**
  String get pwHeadline;

  /// No description provided for @pwSub.
  ///
  /// In en, this message translates to:
  /// **'Sign-up is free. Activate before you go out to use discounts, stamps and coupons.'**
  String get pwSub;

  /// No description provided for @pwExample.
  ///
  /// In en, this message translates to:
  /// **'Example: a ¥3,200 bill at 25% off saves ¥800. One meal can pay for the month.'**
  String get pwExample;

  /// No description provided for @pwB1T.
  ///
  /// In en, this message translates to:
  /// **'Daily discounts at partner restaurants'**
  String get pwB1T;

  /// No description provided for @pwB1.
  ///
  /// In en, this message translates to:
  /// **'15% to 25% off on each restaurant\'s discount days. Check the days before you go.'**
  String get pwB1;

  /// No description provided for @pwB2T.
  ///
  /// In en, this message translates to:
  /// **'Stamps and 25% coupons'**
  String get pwB2T;

  /// No description provided for @pwB2.
  ///
  /// In en, this message translates to:
  /// **'Every real visit earns a stamp. Four stamps at one restaurant give a 25% coupon valid for 30 days.'**
  String get pwB2;

  /// No description provided for @pwB3T.
  ///
  /// In en, this message translates to:
  /// **'Badges and monthly report'**
  String get pwB3T;

  /// No description provided for @pwB3.
  ///
  /// In en, this message translates to:
  /// **'Track what you save, unlock badges and export your monthly savings report.'**
  String get pwB3;

  /// No description provided for @pwB4T.
  ///
  /// In en, this message translates to:
  /// **'Honest ratings'**
  String get pwB4T;

  /// No description provided for @pwB4.
  ///
  /// In en, this message translates to:
  /// **'Rate only the places you really visited, so every review can be trusted.'**
  String get pwB4;

  /// No description provided for @wlTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use Tabetai?'**
  String get wlTitle;

  /// No description provided for @wlSub.
  ///
  /// In en, this message translates to:
  /// **'Choose one to get started.'**
  String get wlSub;

  /// No description provided for @wlEat.
  ///
  /// In en, this message translates to:
  /// **'I want to eat'**
  String get wlEat;

  /// No description provided for @wlEatSub.
  ///
  /// In en, this message translates to:
  /// **'Find restaurants with daily discounts, collect stamps and earn coupons.'**
  String get wlEatSub;

  /// No description provided for @wlRest.
  ///
  /// In en, this message translates to:
  /// **'I am a restaurant'**
  String get wlRest;

  /// No description provided for @wlRestSub.
  ///
  /// In en, this message translates to:
  /// **'Join Tabetai and bring in new regulars. Free, no commission.'**
  String get wlRestSub;

  /// No description provided for @wlTagline.
  ///
  /// In en, this message translates to:
  /// **'eat more, pay less'**
  String get wlTagline;

  /// No description provided for @wlHave.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get wlHave;

  /// No description provided for @wlLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get wlLogin;

  /// No description provided for @wlAgree.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our'**
  String get wlAgree;

  /// No description provided for @wlAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get wlAnd;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {n} OF {total}'**
  String stepOf(int n, int total);

  /// No description provided for @stepTastes.
  ///
  /// In en, this message translates to:
  /// **'TASTES'**
  String get stepTastes;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'LOCATION'**
  String get stepLocation;

  /// No description provided for @stepAlerts.
  ///
  /// In en, this message translates to:
  /// **'ALERTS'**
  String get stepAlerts;

  /// No description provided for @stepHow.
  ///
  /// In en, this message translates to:
  /// **'HOW IT WORKS'**
  String get stepHow;

  /// No description provided for @tastesTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you love to eat?'**
  String get tastesTitle;

  /// No description provided for @tastesSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a few and we show those restaurants first. You can change this later.'**
  String get tastesSub;

  /// No description provided for @continueN.
  ///
  /// In en, this message translates to:
  /// **'Continue ({n})'**
  String continueN(int n);

  /// No description provided for @locTitle2.
  ///
  /// In en, this message translates to:
  /// **'Where are you eating?'**
  String get locTitle2;

  /// No description provided for @locSub.
  ///
  /// In en, this message translates to:
  /// **'We use your location to show restaurants and discounts near you.'**
  String get locSub;

  /// No description provided for @locUse.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get locUse;

  /// No description provided for @locSearch.
  ///
  /// In en, this message translates to:
  /// **'Search a city or prefecture'**
  String get locSearch;

  /// No description provided for @locContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with {city}'**
  String locContinue(String city);

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Never miss a discount'**
  String get alertsTitle;

  /// No description provided for @alertsSub.
  ///
  /// In en, this message translates to:
  /// **'Get a push notification and an in-app message for the things you care about.'**
  String get alertsSub;

  /// No description provided for @alertsOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get alertsOn;

  /// No description provided for @alertsLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get alertsLater;

  /// No description provided for @how1.
  ///
  /// In en, this message translates to:
  /// **'Scan the restaurant QR'**
  String get how1;

  /// No description provided for @how1b.
  ///
  /// In en, this message translates to:
  /// **'Scan the Tabetai QR code at the restaurant. Only guests who are at the restaurant can use a discount.'**
  String get how1b;

  /// No description provided for @how2.
  ///
  /// In en, this message translates to:
  /// **'Photograph your bill'**
  String get how2;

  /// No description provided for @how2b.
  ///
  /// In en, this message translates to:
  /// **'Take a live photo of the bill (no gallery photos). We read the total for you and you confirm it.'**
  String get how2b;

  /// No description provided for @how3.
  ///
  /// In en, this message translates to:
  /// **'Pay less, collect stamps'**
  String get how3;

  /// No description provided for @how3b.
  ///
  /// In en, this message translates to:
  /// **'The discount applies right away. Four stamps at one restaurant earn a 25% coupon, and your savings unlock badges.'**
  String get how3b;

  /// No description provided for @welcomeToast.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tabetai, {name}!'**
  String welcomeToast(String name);

  /// No description provided for @stepAccount.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get stepAccount;

  /// No description provided for @rdDashboard.
  ///
  /// In en, this message translates to:
  /// **'Restaurant dashboard'**
  String get rdDashboard;

  /// No description provided for @rdFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get rdFree;

  /// No description provided for @rdPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get rdPremium;

  /// No description provided for @rdAttention.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 transaction needs attention} other{{n} transactions need attention}}'**
  String rdAttention(int n);

  /// No description provided for @rdAttentionSub.
  ///
  /// In en, this message translates to:
  /// **'Check them and fix anything that is wrong'**
  String get rdAttentionSub;

  /// No description provided for @rdToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rdToday;

  /// No description provided for @rd7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get rd7;

  /// No description provided for @rd30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get rd30;

  /// No description provided for @rdCustomers.
  ///
  /// In en, this message translates to:
  /// **'Tabetai customers'**
  String get rdCustomers;

  /// No description provided for @rdRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue via Tabetai'**
  String get rdRevenue;

  /// No description provided for @rdAfterDisc.
  ///
  /// In en, this message translates to:
  /// **'After discounts'**
  String get rdAfterDisc;

  /// No description provided for @rdDiscGiven.
  ///
  /// In en, this message translates to:
  /// **'Discount given'**
  String get rdDiscGiven;

  /// No description provided for @rdCostOffer.
  ///
  /// In en, this message translates to:
  /// **'Cost of the offer'**
  String get rdCostOffer;

  /// No description provided for @rdAvgBill.
  ///
  /// In en, this message translates to:
  /// **'Average bill'**
  String get rdAvgBill;

  /// No description provided for @rdPerCustomer.
  ///
  /// In en, this message translates to:
  /// **'Per customer'**
  String get rdPerCustomer;

  /// No description provided for @rdVisitsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Visits per day'**
  String get rdVisitsPerDay;

  /// No description provided for @rdVisitsN.
  ///
  /// In en, this message translates to:
  /// **'{n} visits'**
  String rdVisitsN(int n);

  /// No description provided for @rdDiscDay.
  ///
  /// In en, this message translates to:
  /// **'Discount day'**
  String get rdDiscDay;

  /// No description provided for @rdOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get rdOtherDay;

  /// No description provided for @rdStampsCoupons.
  ///
  /// In en, this message translates to:
  /// **'Stamps & coupons'**
  String get rdStampsCoupons;

  /// No description provided for @rdCouponsUsed.
  ///
  /// In en, this message translates to:
  /// **'Coupons used'**
  String get rdCouponsUsed;

  /// No description provided for @rdVisitsCol.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get rdVisitsCol;

  /// No description provided for @rdLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get rdLogout;

  /// No description provided for @rdFooter.
  ///
  /// In en, this message translates to:
  /// **'Tabetai for Restaurants · v1.0.0'**
  String get rdFooter;

  /// No description provided for @rdProfile.
  ///
  /// In en, this message translates to:
  /// **'Restaurant profile'**
  String get rdProfile;

  /// No description provided for @rdQr.
  ///
  /// In en, this message translates to:
  /// **'Restaurant QR code'**
  String get rdQr;

  /// No description provided for @rdStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff & access'**
  String get rdStaff;

  /// No description provided for @rdPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan & billing'**
  String get rdPlan;

  /// No description provided for @rdHelp.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get rdHelp;

  /// No description provided for @rdContact.
  ///
  /// In en, this message translates to:
  /// **'Contact us / Report a problem'**
  String get rdContact;

  /// No description provided for @txTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txTitle;

  /// No description provided for @txSub.
  ///
  /// In en, this message translates to:
  /// **'Every visit paid with Tabetai. Tap one to fix something that is wrong.'**
  String get txSub;

  /// No description provided for @txAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txAll;

  /// No description provided for @txToCheck.
  ///
  /// In en, this message translates to:
  /// **'To check ({n})'**
  String txToCheck(String n);

  /// No description provided for @txFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get txFixed;

  /// No description provided for @txVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get txVerified;

  /// No description provided for @txReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get txReview;

  /// No description provided for @raHeadline.
  ///
  /// In en, this message translates to:
  /// **'More guests on your quiet days. Zero commission.'**
  String get raHeadline;

  /// No description provided for @raChip1.
  ///
  /// In en, this message translates to:
  /// **'0 yen to join'**
  String get raChip1;

  /// No description provided for @raChip2.
  ///
  /// In en, this message translates to:
  /// **'0% commission'**
  String get raChip2;

  /// No description provided for @raChip3.
  ///
  /// In en, this message translates to:
  /// **'2 discount days'**
  String get raChip3;

  /// No description provided for @stAppReceived.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get stAppReceived;

  /// No description provided for @stAppSub.
  ///
  /// In en, this message translates to:
  /// **'We review every restaurant before it appears in the app. This takes 1-3 business days.'**
  String get stAppSub;

  /// No description provided for @stStep1.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get stStep1;

  /// No description provided for @stStep2.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get stStep2;

  /// No description provided for @stStep3.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get stStep3;

  /// No description provided for @stStep4.
  ///
  /// In en, this message translates to:
  /// **'Go live'**
  String get stStep4;

  /// No description provided for @stNeedsChanges.
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get stNeedsChanges;

  /// No description provided for @mnDishesUsed.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} dishes'**
  String mnDishesUsed(int n, int max);

  /// No description provided for @mnGetPremium.
  ///
  /// In en, this message translates to:
  /// **'Get Premium: unlimited dishes'**
  String get mnGetPremium;

  /// No description provided for @dcCurrent.
  ///
  /// In en, this message translates to:
  /// **'CURRENT DISCOUNT'**
  String get dcCurrent;

  /// No description provided for @rvAverage.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get rvAverage;

  /// No description provided for @rvCount.
  ///
  /// In en, this message translates to:
  /// **'{n} reviews'**
  String rvCount(int n);

  /// No description provided for @txDetail.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get txDetail;

  /// No description provided for @txPaid.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER PAID'**
  String get txPaid;

  /// No description provided for @txBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get txBill;

  /// No description provided for @txDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get txDiscount;

  /// No description provided for @txStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get txStamp;

  /// No description provided for @txHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get txHistory;

  /// No description provided for @txCorrect.
  ///
  /// In en, this message translates to:
  /// **'The amount is correct'**
  String get txCorrect;

  /// No description provided for @mrTitle2.
  ///
  /// In en, this message translates to:
  /// **'Monthly report'**
  String get mrTitle2;

  /// No description provided for @mrOwnerSub.
  ///
  /// In en, this message translates to:
  /// **'How Tabetai worked for you this month'**
  String get mrOwnerSub;

  /// No description provided for @mrNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get mrNewCustomers;

  /// No description provided for @mrDiscountMonth.
  ///
  /// In en, this message translates to:
  /// **'Discount this month'**
  String get mrDiscountMonth;

  /// No description provided for @mrCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mrCancelled;

  /// No description provided for @mrCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get mrCorrected;

  /// No description provided for @favTitle.
  ///
  /// In en, this message translates to:
  /// **'My Favourites'**
  String get favTitle;

  /// No description provided for @favEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet'**
  String get favEmpty;

  /// No description provided for @favEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a restaurant to save it here.'**
  String get favEmptySub;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @rateAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Tabetai?'**
  String get rateAppTitle;

  /// No description provided for @rateAppSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate your experience.'**
  String get rateAppSub;

  /// No description provided for @rateAppSend.
  ///
  /// In en, this message translates to:
  /// **'Rate on the store'**
  String get rateAppSend;

  /// No description provided for @rateAppLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get rateAppLater;

  /// No description provided for @regStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 7'**
  String regStepOf(int n);

  /// No description provided for @regNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get regNext;

  /// No description provided for @stAccount7.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get stAccount7;

  /// No description provided for @stRestaurant7.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get stRestaurant7;

  /// No description provided for @stLocation7.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stLocation7;

  /// No description provided for @stHoursDisc7.
  ///
  /// In en, this message translates to:
  /// **'Hours and discount'**
  String get stHoursDisc7;

  /// No description provided for @stPhotos7.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get stPhotos7;

  /// No description provided for @stOwnership7.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get stOwnership7;

  /// No description provided for @stReview7.
  ///
  /// In en, this message translates to:
  /// **'Review and submit'**
  String get stReview7;

  /// No description provided for @regAccountSub.
  ///
  /// In en, this message translates to:
  /// **'You apply with this account.'**
  String get regAccountSub;

  /// No description provided for @ownershipHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo of your business licence or proof that you run this restaurant.'**
  String get ownershipHint;

  /// No description provided for @ownershipConfirm.
  ///
  /// In en, this message translates to:
  /// **'I am the owner or an authorised representative.'**
  String get ownershipConfirm;

  /// No description provided for @agreeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything is accurate, and I accept the Terms, the Privacy Policy and the Partner agreement, including honouring the discount.'**
  String get agreeAll;

  /// No description provided for @agreeNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please accept the agreement.'**
  String get agreeNeeded;

  /// No description provided for @ownershipNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you are the owner or representative.'**
  String get ownershipNeeded;

  /// No description provided for @editLink.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLink;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get roleLabel;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleRep.
  ///
  /// In en, this message translates to:
  /// **'Authorised representative'**
  String get roleRep;

  /// No description provided for @bizNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered business name'**
  String get bizNameLabel;

  /// No description provided for @bizNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Business name is required.'**
  String get bizNameNeeded;

  /// No description provided for @corpLabel.
  ///
  /// In en, this message translates to:
  /// **'Corporate number (13 digits, optional)'**
  String get corpLabel;

  /// No description provided for @corpInvalid.
  ///
  /// In en, this message translates to:
  /// **'The corporate number must have 13 digits.'**
  String get corpInvalid;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get adminTitle;

  /// No description provided for @adminNone.
  ///
  /// In en, this message translates to:
  /// **'No applications waiting.'**
  String get adminNone;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adminReject;

  /// No description provided for @adminReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (the owner sees it)'**
  String get adminReason;

  /// No description provided for @adminNoLicense.
  ///
  /// In en, this message translates to:
  /// **'No licence photo uploaded.'**
  String get adminNoLicense;

  /// No description provided for @partnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Partner agreement'**
  String get partnerTitle;

  /// No description provided for @partnerBody.
  ///
  /// In en, this message translates to:
  /// **'1. Who this is between\nThese terms are between Tabetai and the restaurant that applies.\n\n2. The discount\nThe restaurant offers the discount it chose in the application (the percentage, the two days of the week, and the minimum purchase) to every Tabetai customer who shows a verified visit on those days. The restaurant may not refuse, reduce or add conditions to the discount.\n\n3. Changes to the discount\nThe discount can be changed through the app. A change starts on the 1st of the next month and can be made once every 2 months.\n\n4. Accurate information\nThe restaurant confirms that the information, photos and ownership documents it sends are true, and that it is the owner or an authorised representative.\n\n5. Fees\nJoining is free. Tabetai takes no commission on sales. Optional paid plans, if offered, are shown in the app before you choose them.\n\n6. Checks and corrections\nCustomer bills are read automatically. The restaurant reviews flagged transactions and may correct an amount or cancel a transaction in the app, with a reason.\n\n7. Suspension\nTabetai may hide or suspend a restaurant that gives wrong information, refuses the discount, or treats customers unfairly.\n\n8. Leaving\nThe restaurant can stop taking part at any time by contacting support. Discounts already earned by customers must still be honoured.'**
  String get partnerBody;

  /// No description provided for @partnerDraftNote.
  ///
  /// In en, this message translates to:
  /// **'Draft text. The final legal text is added before launch.'**
  String get partnerDraftNote;

  /// No description provided for @draftSave.
  ///
  /// In en, this message translates to:
  /// **'Save and finish later'**
  String get draftSave;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. Your application is waiting for you.'**
  String get draftSaved;

  /// No description provided for @resumeApplication.
  ///
  /// In en, this message translates to:
  /// **'Continue application'**
  String get resumeApplication;

  /// No description provided for @planBenefit1.
  ///
  /// In en, this message translates to:
  /// **'No commission on your sales'**
  String get planBenefit1;

  /// No description provided for @planBenefit2.
  ///
  /// In en, this message translates to:
  /// **'Unlimited dishes'**
  String get planBenefit2;

  /// No description provided for @planBenefit3.
  ///
  /// In en, this message translates to:
  /// **'Extra analytics'**
  String get planBenefit3;

  /// No description provided for @planItemsIncluded.
  ///
  /// In en, this message translates to:
  /// **'{n} menu items included'**
  String planItemsIncluded(int n);

  /// No description provided for @planItemsUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max} items used'**
  String planItemsUsed(int used, int max);

  /// No description provided for @planGetUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Get unlimited items'**
  String get planGetUnlimited;

  /// No description provided for @planActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get planActive;

  /// No description provided for @planPremiumNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{n} dishes · no limit'**
  String planPremiumNoLimit(int n);

  /// No description provided for @planYourMenu.
  ///
  /// In en, this message translates to:
  /// **'Your menu'**
  String get planYourMenu;

  /// No description provided for @planManageMenu.
  ///
  /// In en, this message translates to:
  /// **'Manage menu'**
  String get planManageMenu;

  /// No description provided for @planCurrentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get planCurrentPlan;

  /// No description provided for @rdStampsGiven.
  ///
  /// In en, this message translates to:
  /// **'Stamps given'**
  String get rdStampsGiven;

  /// No description provided for @planBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Get unlimited dishes'**
  String get planBuyTitle;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get planUpgrade;

  /// No description provided for @planRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get planRestore;

  /// No description provided for @planStoreOff.
  ///
  /// In en, this message translates to:
  /// **'The store is not available right now. Try again later.'**
  String get planStoreOff;

  /// No description provided for @planManageBilling.
  ///
  /// In en, this message translates to:
  /// **'Manage billing'**
  String get planManageBilling;

  /// No description provided for @planRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews on'**
  String get planRenews;

  /// No description provided for @planPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get planPlanLabel;

  /// No description provided for @planPending.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Your Premium will appear in a moment.'**
  String get planPending;

  /// No description provided for @bk1.
  ///
  /// In en, this message translates to:
  /// **'EAT OUT FOR LESS'**
  String get bk1;

  /// No description provided for @bh1.
  ///
  /// In en, this message translates to:
  /// **'Up to **25% off** your bill, every visit'**
  String get bh1;

  /// No description provided for @bp1.
  ///
  /// In en, this message translates to:
  /// **'Real discounts at real restaurants near you. See exactly what you save before you go.'**
  String get bp1;

  /// No description provided for @bk2.
  ///
  /// In en, this message translates to:
  /// **'KNOW BEFORE YOU GO'**
  String get bk2;

  /// No description provided for @bh2.
  ///
  /// In en, this message translates to:
  /// **'Discounts on the **days that fit you**'**
  String get bh2;

  /// No description provided for @bp2.
  ///
  /// In en, this message translates to:
  /// **'Every restaurant picks its discount days. Check today, plan ahead, and never overpay by accident.'**
  String get bp2;

  /// No description provided for @bk3.
  ///
  /// In en, this message translates to:
  /// **'LOYALTY THAT PAYS'**
  String get bk3;

  /// No description provided for @bh3.
  ///
  /// In en, this message translates to:
  /// **'Collect 4 stamps. Get a **25% coupon**'**
  String get bh3;

  /// No description provided for @bp3.
  ///
  /// In en, this message translates to:
  /// **'Every visit earns a stamp. Four at one restaurant unlock a coupon you can use any day.'**
  String get bp3;

  /// No description provided for @bk4.
  ///
  /// In en, this message translates to:
  /// **'SIMPLE AS 1-2-3'**
  String get bk4;

  /// No description provided for @bh4.
  ///
  /// In en, this message translates to:
  /// **'Scan. Snap. **Save.**'**
  String get bh4;

  /// No description provided for @bp4.
  ///
  /// In en, this message translates to:
  /// **'No codes to type, no apps to juggle. It takes just seconds.'**
  String get bp4;

  /// No description provided for @bk5.
  ///
  /// In en, this message translates to:
  /// **'WATCH IT ADD UP'**
  String get bk5;

  /// No description provided for @bh5.
  ///
  /// In en, this message translates to:
  /// **'See your **savings grow**'**
  String get bh5;

  /// No description provided for @bp5.
  ///
  /// In en, this message translates to:
  /// **'Track what you save every month and unlock badges along the way. Create your free account and start with your next meal.'**
  String get bp5;

  /// No description provided for @bCreate.
  ///
  /// In en, this message translates to:
  /// **'Create free account'**
  String get bCreate;

  /// No description provided for @bHaveAcct.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get bHaveAcct;

  /// No description provided for @bLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get bLogIn;

  /// No description provided for @bFine.
  ///
  /// In en, this message translates to:
  /// **'Free to sign up · Takes about a minute'**
  String get bFine;

  /// No description provided for @rk1.
  ///
  /// In en, this message translates to:
  /// **'MORE GUESTS'**
  String get rk1;

  /// No description provided for @rh1.
  ///
  /// In en, this message translates to:
  /// **'Fill your **quiet days**'**
  String get rh1;

  /// No description provided for @rp1.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 weekdays and set a discount for each. Guests come when you need them most.'**
  String get rp1;

  /// No description provided for @rk2.
  ///
  /// In en, this message translates to:
  /// **'NO RISK'**
  String get rk2;

  /// No description provided for @rh2.
  ///
  /// In en, this message translates to:
  /// **'Free to join. **Zero commission.**'**
  String get rh2;

  /// No description provided for @rp2.
  ///
  /// In en, this message translates to:
  /// **'No fees per customer and no fee per order. You keep every yen of every sale.'**
  String get rp2;

  /// No description provided for @rk3.
  ///
  /// In en, this message translates to:
  /// **'LOYALTY BUILT IN'**
  String get rk3;

  /// No description provided for @rh3.
  ///
  /// In en, this message translates to:
  /// **'Turn first visits into **regulars**'**
  String get rh3;

  /// No description provided for @rp3.
  ///
  /// In en, this message translates to:
  /// **'Stamp cards and 25% coupons give guests a reason to come back to you.'**
  String get rp3;

  /// No description provided for @rk4.
  ///
  /// In en, this message translates to:
  /// **'REAL CUSTOMERS ONLY'**
  String get rk4;

  /// No description provided for @rh4.
  ///
  /// In en, this message translates to:
  /// **'Every discount is **verified**'**
  String get rh4;

  /// No description provided for @rp4.
  ///
  /// In en, this message translates to:
  /// **'Guests scan your QR and photograph the bill live. No fake visits, no disputes.'**
  String get rp4;

  /// No description provided for @rk5.
  ///
  /// In en, this message translates to:
  /// **'YOU STAY IN CONTROL'**
  String get rk5;

  /// No description provided for @rh5.
  ///
  /// In en, this message translates to:
  /// **'One simple **dashboard**'**
  String get rh5;

  /// No description provided for @rp5.
  ///
  /// In en, this message translates to:
  /// **'Track visits, sales and reviews, correct any amount and export a monthly report. Applying takes about 5 minutes.'**
  String get rp5;

  /// No description provided for @rApply.
  ///
  /// In en, this message translates to:
  /// **'Apply now, it is free'**
  String get rApply;

  /// No description provided for @rHaveAcct.
  ///
  /// In en, this message translates to:
  /// **'Already a partner?'**
  String get rHaveAcct;

  /// No description provided for @rFine.
  ///
  /// In en, this message translates to:
  /// **'Free · No card needed · About 5 minutes'**
  String get rFine;

  /// No description provided for @stNewNearby.
  ///
  /// In en, this message translates to:
  /// **'New restaurants nearby'**
  String get stNewNearby;

  /// No description provided for @stNewNearbySub.
  ///
  /// In en, this message translates to:
  /// **'When a new partner opens in your area'**
  String get stNewNearbySub;

  /// No description provided for @stMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly savings report'**
  String get stMonthly;

  /// No description provided for @stMonthlySub.
  ///
  /// In en, this message translates to:
  /// **'Email summary of what you saved'**
  String get stMonthlySub;

  /// No description provided for @stUnits.
  ///
  /// In en, this message translates to:
  /// **'Distance units'**
  String get stUnits;

  /// No description provided for @stUseGps.
  ///
  /// In en, this message translates to:
  /// **'Use GPS location'**
  String get stUseGps;

  /// No description provided for @stUseGpsSub.
  ///
  /// In en, this message translates to:
  /// **'Used only to show nearby restaurants'**
  String get stUseGpsSub;

  /// No description provided for @stPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personalised offers'**
  String get stPersonal;

  /// No description provided for @stPersonalSub.
  ///
  /// In en, this message translates to:
  /// **'Suggest restaurants based on your visits'**
  String get stPersonalSub;

  /// No description provided for @stDeleteSub.
  ///
  /// In en, this message translates to:
  /// **'Permanently removes your stamps, coupons and badges'**
  String get stDeleteSub;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @rateAppSelect.
  ///
  /// In en, this message translates to:
  /// **'Select a rating'**
  String get rateAppSelect;

  /// No description provided for @rateAppThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get rateAppThanks;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @nbTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get nbTitle;

  /// No description provided for @nbLegendDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount today'**
  String get nbLegendDiscount;

  /// No description provided for @nbLegendNone.
  ///
  /// In en, this message translates to:
  /// **'No discount'**
  String get nbLegendNone;

  /// No description provided for @nbLegendYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get nbLegendYou;

  /// No description provided for @dishDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get dishDescription;

  /// No description provided for @menuMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get menuMain;

  /// No description provided for @menuStarter.
  ///
  /// In en, this message translates to:
  /// **'Starter'**
  String get menuStarter;

  /// No description provided for @menuDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get menuDessert;

  /// No description provided for @menuDrinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get menuDrinks;

  /// No description provided for @noDishes.
  ///
  /// In en, this message translates to:
  /// **'No dishes yet'**
  String get noDishes;

  /// No description provided for @tagGreatFood.
  ///
  /// In en, this message translates to:
  /// **'Great food'**
  String get tagGreatFood;

  /// No description provided for @tagGoodValue.
  ///
  /// In en, this message translates to:
  /// **'Good value'**
  String get tagGoodValue;

  /// No description provided for @tagFriendlyStaff.
  ///
  /// In en, this message translates to:
  /// **'Friendly staff'**
  String get tagFriendlyStaff;

  /// No description provided for @tagFastService.
  ///
  /// In en, this message translates to:
  /// **'Fast service'**
  String get tagFastService;

  /// No description provided for @tagDiscountEasy.
  ///
  /// In en, this message translates to:
  /// **'Discount honoured easily'**
  String get tagDiscountEasy;

  /// No description provided for @agoToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get agoToday;

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String agoDays(int n);

  /// No description provided for @agoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 week ago} other{{n} weeks ago}}'**
  String agoWeeks(int n);

  /// No description provided for @agoMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month ago} other{{n} months ago}}'**
  String agoMonths(int n);

  /// No description provided for @rateStood.
  ///
  /// In en, this message translates to:
  /// **'WHAT STOOD OUT? (OPTIONAL)'**
  String get rateStood;

  /// No description provided for @detVerifiedVisit.
  ///
  /// In en, this message translates to:
  /// **'Verified visit'**
  String get detVerifiedVisit;

  /// No description provided for @reviewYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get reviewYou;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @scanQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the restaurant QR'**
  String get scanQrTitle;

  /// No description provided for @scanQrSub.
  ///
  /// In en, this message translates to:
  /// **'Scan the Tabetai QR code at the restaurant.'**
  String get scanQrSub;

  /// No description provided for @scanFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re at'**
  String get scanFoundTitle;

  /// No description provided for @scanOffToday.
  ///
  /// In en, this message translates to:
  /// **'off your bill today.'**
  String get scanOffToday;

  /// No description provided for @scanTakeBillHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your bill to apply it.'**
  String get scanTakeBillHint;

  /// No description provided for @scanTakeBill.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the bill'**
  String get scanTakeBill;

  /// No description provided for @billTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo of your bill'**
  String get billTitle;

  /// No description provided for @billHint.
  ///
  /// In en, this message translates to:
  /// **'Lay the bill flat. Make sure the date and the total are visible.'**
  String get billHint;

  /// No description provided for @billLive.
  ///
  /// In en, this message translates to:
  /// **'Live camera only. Photos from the gallery are not accepted.'**
  String get billLive;

  /// No description provided for @readingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your bill...'**
  String get readingTitle;

  /// No description provided for @readingSub.
  ///
  /// In en, this message translates to:
  /// **'Looking for the date and the total amount.'**
  String get readingSub;

  /// No description provided for @chkTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the details'**
  String get chkTitle;

  /// No description provided for @chkPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get chkPhoto;

  /// No description provided for @chkPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Check the date and total against your bill. Tap to edit.'**
  String get chkPhotoHint;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake photo'**
  String get retakePhoto;

  /// No description provided for @chkTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL AMOUNT ON THE BILL'**
  String get chkTotal;

  /// No description provided for @chkDate.
  ///
  /// In en, this message translates to:
  /// **'DATE ON THE BILL'**
  String get chkDate;

  /// No description provided for @confirmApply.
  ///
  /// In en, this message translates to:
  /// **'Confirm and apply {pct}% discount'**
  String confirmApply(int pct);

  /// No description provided for @scanNoBill.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have a bill'**
  String get scanNoBill;

  /// No description provided for @billNoBillBtn.
  ///
  /// In en, this message translates to:
  /// **'No bill'**
  String get billNoBillBtn;

  /// No description provided for @nbTitle2.
  ///
  /// In en, this message translates to:
  /// **'No bill? That\'s fine'**
  String get nbTitle2;

  /// No description provided for @nbSub1.
  ///
  /// In en, this message translates to:
  /// **'Ask the staff for the total and type it here. This visit will be marked '**
  String get nbSub1;

  /// No description provided for @nbSub2.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get nbSub2;

  /// No description provided for @nbSub3.
  ///
  /// In en, this message translates to:
  /// **' until the restaurant checks it.'**
  String get nbSub3;

  /// No description provided for @nbConfirm.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the date and amount are correct. I understand the restaurant may check them.'**
  String get nbConfirm;

  /// No description provided for @cashPaid.
  ///
  /// In en, this message translates to:
  /// **'pay the new amount'**
  String get cashPaid;

  /// No description provided for @cashApplied.
  ///
  /// In en, this message translates to:
  /// **'{pct}% discount applied · pay the new amount'**
  String cashApplied(int pct);

  /// No description provided for @cashDate.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get cashDate;

  /// No description provided for @cashPay.
  ///
  /// In en, this message translates to:
  /// **'PAY'**
  String get cashPay;

  /// No description provided for @cashSave.
  ///
  /// In en, this message translates to:
  /// **'you save'**
  String get cashSave;

  /// No description provided for @cashReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get cashReceipt;

  /// No description provided for @cashAi.
  ///
  /// In en, this message translates to:
  /// **'Bill read by AI'**
  String get cashAi;

  /// No description provided for @cashNoBill.
  ///
  /// In en, this message translates to:
  /// **'No bill provided'**
  String get cashNoBill;

  /// No description provided for @cashVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get cashVerified;

  /// No description provided for @cashReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get cashReview;

  /// No description provided for @cashValid.
  ///
  /// In en, this message translates to:
  /// **'Valid for'**
  String get cashValid;

  /// No description provided for @cashNote.
  ///
  /// In en, this message translates to:
  /// **'Close only after the cashier has seen this screen'**
  String get cashNote;

  /// No description provided for @unrTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read the bill'**
  String get unrTitle;

  /// No description provided for @unrWhen.
  ///
  /// In en, this message translates to:
  /// **'This can happen when:'**
  String get unrWhen;

  /// No description provided for @unrB1.
  ///
  /// In en, this message translates to:
  /// **'the photo is blurry or too dark'**
  String get unrB1;

  /// No description provided for @unrB2.
  ///
  /// In en, this message translates to:
  /// **'the date or total is cut off'**
  String get unrB2;

  /// No description provided for @unrB3.
  ///
  /// In en, this message translates to:
  /// **'the bill is crumpled or handwritten'**
  String get unrB3;

  /// No description provided for @unrBody.
  ///
  /// In en, this message translates to:
  /// **'Try again with better light, or enter the date and total yourself. We will ask you to confirm them, and the restaurant can check them later.'**
  String get unrBody;

  /// No description provided for @unrManual.
  ///
  /// In en, this message translates to:
  /// **'Enter details manually'**
  String get unrManual;

  /// No description provided for @rcptHow.
  ///
  /// In en, this message translates to:
  /// **'How it was entered'**
  String get rcptHow;

  /// No description provided for @rcptAi.
  ///
  /// In en, this message translates to:
  /// **'Bill read by AI'**
  String get rcptAi;

  /// No description provided for @rcptManual.
  ///
  /// In en, this message translates to:
  /// **'Entered manually'**
  String get rcptManual;

  /// No description provided for @rcptNoBill.
  ///
  /// In en, this message translates to:
  /// **'No bill (needs review)'**
  String get rcptNoBill;

  /// No description provided for @rcptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get rcptNumber;

  /// No description provided for @rcptVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get rcptVerified;

  /// No description provided for @rcptBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'BILL PHOTO'**
  String get rcptBillPhoto;

  /// No description provided for @rcptRateNote.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Last day to rate.} =1{1 day left to rate.} other{{n} days left to rate.}}'**
  String rcptRateNote(int n);

  /// No description provided for @rcptHowWas.
  ///
  /// In en, this message translates to:
  /// **'How was {name}?'**
  String rcptHowWas(String name);

  /// No description provided for @cpnUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String cpnUntil(String date);

  /// No description provided for @cpnRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get cpnRedeemed;

  /// No description provided for @rcptReportBtn.
  ///
  /// In en, this message translates to:
  /// **'Report a problem or ask for a correction'**
  String get rcptReportBtn;

  /// No description provided for @cpnOffWhole.
  ///
  /// In en, this message translates to:
  /// **'off your whole bill'**
  String get cpnOffWhole;

  /// No description provided for @cpnS1t.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code'**
  String get cpnS1t;

  /// No description provided for @cpnS1d.
  ///
  /// In en, this message translates to:
  /// **'Scan the restaurant QR code.'**
  String get cpnS1d;

  /// No description provided for @cpnS2t.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your bill'**
  String get cpnS2t;

  /// No description provided for @cpnS2d.
  ///
  /// In en, this message translates to:
  /// **'Taken live with the camera. No bill? You can enter the total yourself.'**
  String get cpnS2d;

  /// No description provided for @cpnS3t.
  ///
  /// In en, this message translates to:
  /// **'Check the total'**
  String get cpnS3t;

  /// No description provided for @cpnS3d.
  ///
  /// In en, this message translates to:
  /// **'The {pct}% is taken off automatically.'**
  String cpnS3d(int pct);

  /// No description provided for @cpnS4t.
  ///
  /// In en, this message translates to:
  /// **'Show the screen and pay'**
  String get cpnS4t;

  /// No description provided for @cpnS4d.
  ///
  /// In en, this message translates to:
  /// **'Pay the new amount shown on your phone.'**
  String get cpnS4d;

  /// No description provided for @cpnKnow.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get cpnKnow;

  /// No description provided for @cpnNoStampT.
  ///
  /// In en, this message translates to:
  /// **'No new stamp with this coupon'**
  String get cpnNoStampT;

  /// No description provided for @cpnNoStampD.
  ///
  /// In en, this message translates to:
  /// **'Using it does not add a stamp to your card at {name}.'**
  String cpnNoStampD(String name);

  /// No description provided for @cpnNoComboT.
  ///
  /// In en, this message translates to:
  /// **'Cannot be combined with the daily discount'**
  String get cpnNoComboT;

  /// No description provided for @cpnNoComboD.
  ///
  /// In en, this message translates to:
  /// **'{name} already gives {pct}% off on these days. You can use this coupon on any day, but not together with that discount.'**
  String cpnNoComboD(String name, int pct);

  /// No description provided for @cpnDaysLbl.
  ///
  /// In en, this message translates to:
  /// **'Discount days:'**
  String get cpnDaysLbl;

  /// No description provided for @cpnOnce.
  ///
  /// In en, this message translates to:
  /// **'One use per coupon.'**
  String get cpnOnce;

  /// No description provided for @cpnOnlyAt.
  ///
  /// In en, this message translates to:
  /// **'Valid only at {name}.'**
  String cpnOnlyAt(String name);

  /// No description provided for @cpnCheck.
  ///
  /// In en, this message translates to:
  /// **'The restaurant can check your receipt.'**
  String get cpnCheck;

  /// No description provided for @useCouponNow.
  ///
  /// In en, this message translates to:
  /// **'Use coupon now'**
  String get useCouponNow;

  /// No description provided for @scanQrCouponSub.
  ///
  /// In en, this message translates to:
  /// **'Scan the Tabetai QR code at {name} to use your coupon.'**
  String scanQrCouponSub(String name);

  /// No description provided for @confirmApplyCoupon.
  ///
  /// In en, this message translates to:
  /// **'Confirm and apply {pct}% coupon'**
  String confirmApplyCoupon(int pct);

  /// No description provided for @cashCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'{pct}% coupon applied · pay the new amount'**
  String cashCouponApplied(int pct);

  /// No description provided for @prfPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get prfPhotoTitle;

  /// No description provided for @prfTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get prfTakePhoto;

  /// No description provided for @prfTakePhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Use the camera'**
  String get prfTakePhotoSub;

  /// No description provided for @prfChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get prfChoosePhoto;

  /// No description provided for @prfChoosePhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Upload an image'**
  String get prfChoosePhotoSub;

  /// No description provided for @prfRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get prfRemovePhoto;

  /// No description provided for @prfFooter.
  ///
  /// In en, this message translates to:
  /// **'Tabetai v1.0'**
  String get prfFooter;

  /// No description provided for @rateVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your visit'**
  String get rateVisitTitle;

  /// No description provided for @rateDiscountQ.
  ///
  /// In en, this message translates to:
  /// **'WAS THE DISCOUNT APPLIED WITHOUT PROBLEMS?'**
  String get rateDiscountQ;

  /// No description provided for @rateYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get rateYes;

  /// No description provided for @rateNoProblem.
  ///
  /// In en, this message translates to:
  /// **'No, there was a problem'**
  String get rateNoProblem;

  /// No description provided for @rateNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get rateNotNow;

  /// No description provided for @rateSend.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get rateSend;

  /// No description provided for @rateCommentShort.
  ///
  /// In en, this message translates to:
  /// **'Add a short comment (optional)'**
  String get rateCommentShort;

  /// No description provided for @fixTitle.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing?'**
  String get fixTitle;

  /// No description provided for @fixSub.
  ///
  /// In en, this message translates to:
  /// **'We send this receipt and your note to {name}.'**
  String fixSub(String name);

  /// No description provided for @fixAmount.
  ///
  /// In en, this message translates to:
  /// **'Wrong amount'**
  String get fixAmount;

  /// No description provided for @fixDate.
  ///
  /// In en, this message translates to:
  /// **'Wrong date'**
  String get fixDate;

  /// No description provided for @fixDiscount.
  ///
  /// In en, this message translates to:
  /// **'Wrong discount'**
  String get fixDiscount;

  /// No description provided for @fixOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get fixOther;

  /// No description provided for @fixNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional), e.g. the bill says ¥2,400'**
  String get fixNote;

  /// No description provided for @fixSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get fixSend;

  /// No description provided for @rcptNoBillNote.
  ///
  /// In en, this message translates to:
  /// **'This was entered without a bill photo. The restaurant can check it and correct it if needed.'**
  String get rcptNoBillNote;

  /// No description provided for @pwKickerGate.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATE TO CONTINUE'**
  String get pwKickerGate;

  /// No description provided for @pwSubGate.
  ///
  /// In en, this message translates to:
  /// **'You have explored {n} restaurants. Activate Tabetai to keep using discounts, stamps and coupons.'**
  String pwSubGate(int n);

  /// No description provided for @pwAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get pwAnnual;

  /// No description provided for @pwPerYear.
  ///
  /// In en, this message translates to:
  /// **'/year'**
  String get pwPerYear;

  /// No description provided for @pwPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get pwPerMonth;

  /// No description provided for @pwAboutMonth.
  ///
  /// In en, this message translates to:
  /// **'About {price} a month · save {pct}%'**
  String pwAboutMonth(int pct, String price);

  /// No description provided for @pwCancelAny.
  ///
  /// In en, this message translates to:
  /// **'Cancel any time'**
  String get pwCancelAny;

  /// No description provided for @pwActivateAnnual.
  ///
  /// In en, this message translates to:
  /// **'Activate annual plan'**
  String get pwActivateAnnual;

  /// No description provided for @pwActivateMonthly.
  ///
  /// In en, this message translates to:
  /// **'Activate monthly plan'**
  String get pwActivateMonthly;

  /// No description provided for @pwRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel any time in your store settings.'**
  String get pwRenews;

  /// No description provided for @fltTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get fltTitle;

  /// No description provided for @fltFood.
  ///
  /// In en, this message translates to:
  /// **'TYPE OF FOOD · PICK SEVERAL'**
  String get fltFood;

  /// No description provided for @fltDistance.
  ///
  /// In en, this message translates to:
  /// **'DISTANCE'**
  String get fltDistance;

  /// No description provided for @fltRating.
  ///
  /// In en, this message translates to:
  /// **'RATING'**
  String get fltRating;

  /// No description provided for @fltMinDisc.
  ///
  /// In en, this message translates to:
  /// **'MINIMUM DISCOUNT'**
  String get fltMinDisc;

  /// No description provided for @fltSort.
  ///
  /// In en, this message translates to:
  /// **'SORT BY'**
  String get fltSort;

  /// No description provided for @fltUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {km} km'**
  String fltUnder(int km);

  /// No description provided for @fltShow.
  ///
  /// In en, this message translates to:
  /// **'Show {n} restaurants'**
  String fltShow(int n);

  /// No description provided for @sortRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get sortRecommended;

  /// No description provided for @sortTop.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTop;

  /// No description provided for @fltFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get fltFilter;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSub.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your stamps, coupons and savings.'**
  String get loginSub;

  /// No description provided for @loginOrEmail.
  ///
  /// In en, this message translates to:
  /// **'or with email'**
  String get loginOrEmail;

  /// No description provided for @loginIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get loginIdLabel;

  /// No description provided for @loginIdHint.
  ///
  /// In en, this message translates to:
  /// **'you@email.com or 090 1234 5678'**
  String get loginIdHint;

  /// No description provided for @loginPassHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get loginPassHint;

  /// No description provided for @pwShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get pwShow;

  /// No description provided for @pwHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get pwHide;

  /// No description provided for @loginNew.
  ///
  /// In en, this message translates to:
  /// **'New to Tabetai?'**
  String get loginNew;

  /// No description provided for @loginCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get loginCreate;

  /// No description provided for @errLoginId.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or mobile number'**
  String get errLoginId;

  /// No description provided for @errLoginPass.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get errLoginPass;

  /// No description provided for @socGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get socGoogle;

  /// No description provided for @socApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get socApple;

  /// No description provided for @suSub.
  ///
  /// In en, this message translates to:
  /// **'It takes a minute. Then start saving at your first restaurant.'**
  String get suSub;

  /// No description provided for @suName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get suName;

  /// No description provided for @suEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get suEmail;

  /// No description provided for @suPass.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get suPass;

  /// No description provided for @suPassHint.
  ///
  /// In en, this message translates to:
  /// **'8+ characters, a capital and a symbol'**
  String get suPassHint;

  /// No description provided for @errName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get errName;

  /// No description provided for @errEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errEmail;

  /// No description provided for @errPass.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, with a capital letter and a symbol'**
  String get errPass;

  /// No description provided for @errTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of use and Privacy policy'**
  String get errTerms;

  /// No description provided for @suAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the **Terms of use** and have read the **Privacy policy**'**
  String get suAgree;

  /// No description provided for @suTips.
  ///
  /// In en, this message translates to:
  /// **'Send me discount tips and offers (optional)'**
  String get suTips;

  /// No description provided for @locGps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get locGps;

  /// No description provided for @locOr.
  ///
  /// In en, this message translates to:
  /// **'OR SEARCH A CITY OR PREFECTURE'**
  String get locOr;

  /// No description provided for @locSearchEg.
  ///
  /// In en, this message translates to:
  /// **'e.g. Akita, Kyoto, Hokkaido'**
  String get locSearchEg;

  /// No description provided for @alDiscSub.
  ///
  /// In en, this message translates to:
  /// **'When a restaurant you like has a discount today'**
  String get alDiscSub;

  /// No description provided for @alCouponSub.
  ///
  /// In en, this message translates to:
  /// **'When a coupon is ready or about to expire'**
  String get alCouponSub;

  /// No description provided for @alRate.
  ///
  /// In en, this message translates to:
  /// **'Rate your visit'**
  String get alRate;

  /// No description provided for @alRateSub.
  ///
  /// In en, this message translates to:
  /// **'A reminder after each visit, so ratings stay honest'**
  String get alRateSub;

  /// No description provided for @alNote.
  ///
  /// In en, this message translates to:
  /// **'You can change these any time in Settings.'**
  String get alNote;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTermsTitle;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated November 1, 2026'**
  String get legalUpdated;

  /// No description provided for @tu1h.
  ///
  /// In en, this message translates to:
  /// **'Using Tabetai'**
  String get tu1h;

  /// No description provided for @tu1b.
  ///
  /// In en, this message translates to:
  /// **'You need an account to collect stamps, coupons and badges. Keep your login private and give us accurate details.'**
  String get tu1b;

  /// No description provided for @tu2h.
  ///
  /// In en, this message translates to:
  /// **'Discounts and stamps'**
  String get tu2h;

  /// No description provided for @tu2b.
  ///
  /// In en, this message translates to:
  /// **'Discounts apply only after you scan the restaurant QR code and photograph your bill with the live camera. Each real visit earns one stamp. Four stamps at one restaurant earn a 25% coupon, valid for 30 days.'**
  String get tu2b;

  /// No description provided for @tu3h.
  ///
  /// In en, this message translates to:
  /// **'Fair use'**
  String get tu3h;

  /// No description provided for @tu3b.
  ///
  /// In en, this message translates to:
  /// **'Fake bills, edited photos or copied codes are not allowed. We may remove a discount or suspend an account after a review.'**
  String get tu3b;

  /// No description provided for @tu4h.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get tu4h;

  /// No description provided for @tu4b.
  ///
  /// In en, this message translates to:
  /// **'If an amount is wrong, ask the restaurant to fix it from your receipt. Receipts that need a review are marked clearly.'**
  String get tu4b;

  /// No description provided for @tu5h.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get tu5h;

  /// No description provided for @tu5b.
  ///
  /// In en, this message translates to:
  /// **'Only customers with a real receipt can rate a restaurant, once per visit, within 14 days.'**
  String get tu5b;

  /// No description provided for @tu6h.
  ///
  /// In en, this message translates to:
  /// **'Ending your account'**
  String get tu6h;

  /// No description provided for @tu6b.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account any time in Settings. Your stamps, coupons and badges are then removed.'**
  String get tu6b;

  /// No description provided for @pp1h.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get pp1h;

  /// No description provided for @pp1b.
  ///
  /// In en, this message translates to:
  /// **'Your name and email, the visits and bills you submit, your ratings and, if you allow it, your location.'**
  String get pp1b;

  /// No description provided for @pp2h.
  ///
  /// In en, this message translates to:
  /// **'How we use it'**
  String get pp2h;

  /// No description provided for @pp2b.
  ///
  /// In en, this message translates to:
  /// **'To apply discounts, count stamps, show restaurants near you and send the alerts you turn on.'**
  String get pp2b;

  /// No description provided for @pp3h.
  ///
  /// In en, this message translates to:
  /// **'What restaurants see'**
  String get pp3h;

  /// No description provided for @pp3b.
  ///
  /// In en, this message translates to:
  /// **'A restaurant sees your first name and the details of your visit to that restaurant. Nothing else.'**
  String get pp3b;

  /// No description provided for @pp4h.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get pp4h;

  /// No description provided for @pp4b.
  ///
  /// In en, this message translates to:
  /// **'Used only to show nearby restaurants. You can switch it off any time.'**
  String get pp4b;

  /// No description provided for @pp5h.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get pp5h;

  /// No description provided for @pp5b.
  ///
  /// In en, this message translates to:
  /// **'You can change alerts, delete your data or close your account from Settings.'**
  String get pp5b;

  /// No description provided for @dc2Sub.
  ///
  /// In en, this message translates to:
  /// **'Choose 2 days a week, each with its own discount. You can change them every 2 months, and changes always start on the 1st of a month.'**
  String get dc2Sub;

  /// No description provided for @dc2Current.
  ///
  /// In en, this message translates to:
  /// **'Current discount'**
  String get dc2Current;

  /// No description provided for @dc2Since.
  ///
  /// In en, this message translates to:
  /// **'Active since {date}'**
  String dc2Since(String date);

  /// No description provided for @dc2NextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next change'**
  String get dc2NextTitle;

  /// No description provided for @dc2NextMsg.
  ///
  /// In en, this message translates to:
  /// **'A change can start on **{date}**, {when}. You can schedule it until **{last}**.'**
  String dc2NextMsg(String date, String when, String last);

  /// No description provided for @dc2WhenToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dc2WhenToday;

  /// No description provided for @dc2WhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get dc2WhenTomorrow;

  /// No description provided for @dc2WhenDays.
  ///
  /// In en, this message translates to:
  /// **'in {n} days'**
  String dc2WhenDays(int n);

  /// No description provided for @dc2Change.
  ///
  /// In en, this message translates to:
  /// **'Change discount'**
  String get dc2Change;

  /// No description provided for @dc2How.
  ///
  /// In en, this message translates to:
  /// **'How changes work'**
  String get dc2How;

  /// No description provided for @dc2Applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get dc2Applied;

  /// No description provided for @dc2NextCol.
  ///
  /// In en, this message translates to:
  /// **'Next change'**
  String get dc2NextCol;

  /// No description provided for @dc2LockedCol.
  ///
  /// In en, this message translates to:
  /// **'Locked until'**
  String get dc2LockedCol;

  /// No description provided for @dc2Chart.
  ///
  /// In en, this message translates to:
  /// **'Visits by weekday'**
  String get dc2Chart;

  /// No description provided for @dc2Last30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dc2Last30;

  /// No description provided for @dc2New.
  ///
  /// In en, this message translates to:
  /// **'New discount'**
  String get dc2New;

  /// No description provided for @dc2Starts.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String dc2Starts(String date);

  /// No description provided for @dc2Day.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dc2Day(int n);

  /// No description provided for @dc2Preview.
  ///
  /// In en, this message translates to:
  /// **'Customers will see **{a}% on {da} and {b}% on {db}** from {date}.'**
  String dc2Preview(int a, String da, int b, String db, String date);

  /// No description provided for @dc2Lock.
  ///
  /// In en, this message translates to:
  /// **'After {date} you cannot change it again until {until}.'**
  String dc2Lock(String date, String until);

  /// No description provided for @dc2Review.
  ///
  /// In en, this message translates to:
  /// **'Review change'**
  String get dc2Review;

  /// No description provided for @dc2SheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule this change?'**
  String get dc2SheetTitle;

  /// No description provided for @dc2Chk1.
  ///
  /// In en, this message translates to:
  /// **'Starts on {date}'**
  String dc2Chk1(String date);

  /// No description provided for @dc2Chk2.
  ///
  /// In en, this message translates to:
  /// **'You can edit or cancel until {date}'**
  String dc2Chk2(String date);

  /// No description provided for @dc2Chk3.
  ///
  /// In en, this message translates to:
  /// **'Locked from {date} until {until}'**
  String dc2Chk3(String date, String until);

  /// No description provided for @dc2Scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled change'**
  String get dc2Scheduled;

  /// No description provided for @dc2SchedMsg.
  ///
  /// In en, this message translates to:
  /// **'You can still edit or cancel until {last}. After {date} the discount is locked until {until}.'**
  String dc2SchedMsg(String last, String date, String until);

  /// No description provided for @dc2CancelChange.
  ///
  /// In en, this message translates to:
  /// **'Cancel change'**
  String get dc2CancelChange;

  /// No description provided for @dc2Edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get dc2Edit;

  /// No description provided for @dc2Cancelled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled change cancelled'**
  String get dc2Cancelled;

  /// No description provided for @apTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant application'**
  String get apTitle;

  /// No description provided for @apContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get apContinue;

  /// No description provided for @apSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get apSubmit;

  /// No description provided for @apS1.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get apS1;

  /// No description provided for @apS2.
  ///
  /// In en, this message translates to:
  /// **'RESTAURANT'**
  String get apS2;

  /// No description provided for @apS3.
  ///
  /// In en, this message translates to:
  /// **'LOCATION'**
  String get apS3;

  /// No description provided for @apS4.
  ///
  /// In en, this message translates to:
  /// **'HOURS & DISCOUNT'**
  String get apS4;

  /// No description provided for @apS5.
  ///
  /// In en, this message translates to:
  /// **'PHOTOS'**
  String get apS5;

  /// No description provided for @apS6.
  ///
  /// In en, this message translates to:
  /// **'OWNERSHIP'**
  String get apS6;

  /// No description provided for @apS7.
  ///
  /// In en, this message translates to:
  /// **'REVIEW'**
  String get apS7;

  /// No description provided for @apAccTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get apAccTitle;

  /// No description provided for @apAccSub.
  ///
  /// In en, this message translates to:
  /// **'You will be the account owner. You can add managers and staff later.'**
  String get apAccSub;

  /// No description provided for @apOrCont.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get apOrCont;

  /// No description provided for @apRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your restaurant'**
  String get apRestTitle;

  /// No description provided for @apRestSub.
  ///
  /// In en, this message translates to:
  /// **'This is what customers see on your Tabetai page.'**
  String get apRestSub;

  /// No description provided for @apName.
  ///
  /// In en, this message translates to:
  /// **'Restaurant name'**
  String get apName;

  /// No description provided for @apNameHint.
  ///
  /// In en, this message translates to:
  /// **'Ichiran Ramen'**
  String get apNameHint;

  /// No description provided for @apCuisine.
  ///
  /// In en, this message translates to:
  /// **'Cuisine'**
  String get apCuisine;

  /// No description provided for @apUpTo3.
  ///
  /// In en, this message translates to:
  /// **'(up to 3)'**
  String get apUpTo3;

  /// No description provided for @apPrice.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get apPrice;

  /// No description provided for @apPrice1.
  ///
  /// In en, this message translates to:
  /// **'Up to ¥1,500 per person'**
  String get apPrice1;

  /// No description provided for @apPrice2.
  ///
  /// In en, this message translates to:
  /// **'¥1,500 to ¥4,000 per person'**
  String get apPrice2;

  /// No description provided for @apPrice3.
  ///
  /// In en, this message translates to:
  /// **'¥4,000 and up per person'**
  String get apPrice3;

  /// No description provided for @apShopPhone.
  ///
  /// In en, this message translates to:
  /// **'Restaurant phone'**
  String get apShopPhone;

  /// No description provided for @apWeb.
  ///
  /// In en, this message translates to:
  /// **'Website or Instagram'**
  String get apWeb;

  /// No description provided for @apOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get apOptional;

  /// No description provided for @apWebHint.
  ///
  /// In en, this message translates to:
  /// **'instagram.com/yourrestaurant'**
  String get apWebHint;

  /// No description provided for @apDesc.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get apDesc;

  /// No description provided for @apDescHint.
  ///
  /// In en, this message translates to:
  /// **'What makes your restaurant special?'**
  String get apDescHint;

  /// No description provided for @apErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter your restaurant name'**
  String get apErrName;

  /// No description provided for @apErrCuisine.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one cuisine'**
  String get apErrCuisine;

  /// No description provided for @apLocTitle.
  ///
  /// In en, this message translates to:
  /// **'Where is your restaurant?'**
  String get apLocTitle;

  /// No description provided for @apLocSub.
  ///
  /// In en, this message translates to:
  /// **'Customers use this address and pin to find you and to check in.'**
  String get apLocSub;

  /// No description provided for @apUseLoc.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get apUseLoc;

  /// No description provided for @apBest.
  ///
  /// In en, this message translates to:
  /// **'Best if you are at the restaurant now'**
  String get apBest;

  /// No description provided for @apOrFind.
  ///
  /// In en, this message translates to:
  /// **'or find your address'**
  String get apOrFind;

  /// No description provided for @apPostal.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get apPostal;

  /// No description provided for @apPostalHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter 7 digits and we fill in the rest.'**
  String get apPostalHelp;

  /// No description provided for @apAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get apAddress;

  /// No description provided for @apPref.
  ///
  /// In en, this message translates to:
  /// **'Prefecture'**
  String get apPref;

  /// No description provided for @apCity.
  ///
  /// In en, this message translates to:
  /// **'City / ward'**
  String get apCity;

  /// No description provided for @apStreet.
  ///
  /// In en, this message translates to:
  /// **'Street and number'**
  String get apStreet;

  /// No description provided for @apBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building, floor, unit'**
  String get apBuilding;

  /// No description provided for @apStation.
  ///
  /// In en, this message translates to:
  /// **'Nearest station'**
  String get apStation;

  /// No description provided for @apConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm the pin'**
  String get apConfirmPin;

  /// No description provided for @apPinEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your address to see the pin'**
  String get apPinEmpty;

  /// No description provided for @apPinAt.
  ///
  /// In en, this message translates to:
  /// **'The pin is at my restaurant entrance'**
  String get apPinAt;

  /// No description provided for @apErrAddr.
  ///
  /// In en, this message translates to:
  /// **'Enter the address'**
  String get apErrAddr;

  /// No description provided for @apErrPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the pin is at your entrance'**
  String get apErrPin;

  /// No description provided for @apHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Hours and discount'**
  String get apHoursTitle;

  /// No description provided for @apHoursSub.
  ///
  /// In en, this message translates to:
  /// **'When you are open, and which two days you offer a Tabetai discount.'**
  String get apHoursSub;

  /// No description provided for @apOpenHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get apOpenHours;

  /// No description provided for @apCopyMon.
  ///
  /// In en, this message translates to:
  /// **'Copy Monday to all'**
  String get apCopyMon;

  /// No description provided for @apTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get apTo;

  /// No description provided for @apYourDisc.
  ///
  /// In en, this message translates to:
  /// **'Your Tabetai discount'**
  String get apYourDisc;

  /// No description provided for @apDiscSub.
  ///
  /// In en, this message translates to:
  /// **'Pick exactly 2 days a week. Each day has its own discount.'**
  String get apDiscSub;

  /// No description provided for @apDiscInfo.
  ///
  /// In en, this message translates to:
  /// **'Your discount starts on the **1st of the month** after approval and can be changed every 2 months.'**
  String get apDiscInfo;

  /// No description provided for @apDiscAck.
  ///
  /// In en, this message translates to:
  /// **'I understand the discount can only be changed every 2 months, starting on the 1st'**
  String get apDiscAck;

  /// No description provided for @apFree.
  ///
  /// In en, this message translates to:
  /// **'**Free to join.** No commission on your sales. Add up to 6 dishes for free.'**
  String get apFree;

  /// No description provided for @apErrAck.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you understand the discount rule'**
  String get apErrAck;

  /// No description provided for @apPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your photos'**
  String get apPhotoTitle;

  /// No description provided for @apPhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Your hero photo is the first thing customers see on your page.'**
  String get apPhotoSub;

  /// No description provided for @apHero.
  ///
  /// In en, this message translates to:
  /// **'Hero photo'**
  String get apHero;

  /// No description provided for @apRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get apRequired;

  /// No description provided for @apAddHero.
  ///
  /// In en, this message translates to:
  /// **'Add hero photo'**
  String get apAddHero;

  /// No description provided for @apHeroHint.
  ///
  /// In en, this message translates to:
  /// **'Landscape, at least 1200 × 675 px'**
  String get apHeroHint;

  /// No description provided for @apTip1.
  ///
  /// In en, this message translates to:
  /// **'Bright, in focus, landscape'**
  String get apTip1;

  /// No description provided for @apTip2.
  ///
  /// In en, this message translates to:
  /// **'Show your food or dining room'**
  String get apTip2;

  /// No description provided for @apTip3.
  ///
  /// In en, this message translates to:
  /// **'No text, logos or people\'s faces up close'**
  String get apTip3;

  /// No description provided for @apLogo.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get apLogo;

  /// No description provided for @apOptionalCap.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get apOptionalCap;

  /// No description provided for @apLogoHint.
  ///
  /// In en, this message translates to:
  /// **'Square image, shown next to your name.'**
  String get apLogoHint;

  /// No description provided for @apMore.
  ///
  /// In en, this message translates to:
  /// **'More photos'**
  String get apMore;

  /// No description provided for @apMoreCap.
  ///
  /// In en, this message translates to:
  /// **'Optional · up to 4'**
  String get apMoreCap;

  /// No description provided for @apHowSee.
  ///
  /// In en, this message translates to:
  /// **'How customers will see you'**
  String get apHowSee;

  /// No description provided for @apYourRest.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant'**
  String get apYourRest;

  /// No description provided for @apYourAddr.
  ///
  /// In en, this message translates to:
  /// **'Your address'**
  String get apYourAddr;

  /// No description provided for @apErrHero.
  ///
  /// In en, this message translates to:
  /// **'Add a hero photo'**
  String get apErrHero;

  /// No description provided for @apOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your ownership'**
  String get apOwnTitle;

  /// No description provided for @apOwnSub.
  ///
  /// In en, this message translates to:
  /// **'We check every restaurant so customers can trust Tabetai.'**
  String get apOwnSub;

  /// No description provided for @apBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified owner'**
  String get apBadgeTitle;

  /// No description provided for @apBadgeSub.
  ///
  /// In en, this message translates to:
  /// **'Approved restaurants get this badge on their page.'**
  String get apBadgeSub;

  /// No description provided for @apRole.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get apRole;

  /// No description provided for @apBiz.
  ///
  /// In en, this message translates to:
  /// **'Registered business name'**
  String get apBiz;

  /// No description provided for @apBizHint.
  ///
  /// In en, this message translates to:
  /// **'Ichiran Co., Ltd.'**
  String get apBizHint;

  /// No description provided for @apCorp.
  ///
  /// In en, this message translates to:
  /// **'Corporate number'**
  String get apCorp;

  /// No description provided for @apCorpHint.
  ///
  /// In en, this message translates to:
  /// **'13 digits'**
  String get apCorpHint;

  /// No description provided for @apProof.
  ///
  /// In en, this message translates to:
  /// **'Proof of ownership'**
  String get apProof;

  /// No description provided for @apUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a document'**
  String get apUpload;

  /// No description provided for @apUploadSub.
  ///
  /// In en, this message translates to:
  /// **'Food business license or business registration · JPG or PNG'**
  String get apUploadSub;

  /// No description provided for @apProofNote.
  ///
  /// In en, this message translates to:
  /// **'Used only to verify your restaurant. It is never shown to customers.'**
  String get apProofNote;

  /// No description provided for @apOwnConfirm.
  ///
  /// In en, this message translates to:
  /// **'I confirm that I own this restaurant or am authorised to act on its behalf'**
  String get apOwnConfirm;

  /// No description provided for @apRevTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and submit'**
  String get apRevTitle;

  /// No description provided for @apRevSub.
  ///
  /// In en, this message translates to:
  /// **'Check your details. You can edit anything before sending.'**
  String get apRevSub;

  /// No description provided for @apAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get apAccount;

  /// No description provided for @apRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get apRestaurant;

  /// No description provided for @apLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get apLocation;

  /// No description provided for @apOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get apOwnership;

  /// No description provided for @apRowName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get apRowName;

  /// No description provided for @apRowEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get apRowEmail;

  /// No description provided for @apRowPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get apRowPhone;

  /// No description provided for @apRowCuisine.
  ///
  /// In en, this message translates to:
  /// **'Cuisine'**
  String get apRowCuisine;

  /// No description provided for @apRowPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get apRowPrice;

  /// No description provided for @apRowAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get apRowAddress;

  /// No description provided for @apRowPostal.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get apRowPostal;

  /// No description provided for @apRowPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get apRowPin;

  /// No description provided for @apPinOk.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get apPinOk;

  /// No description provided for @apPinNo.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get apPinNo;

  /// No description provided for @apRowRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get apRowRole;

  /// No description provided for @apRowBiz.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get apRowBiz;

  /// No description provided for @apRowDoc.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get apRowDoc;

  /// No description provided for @apDocAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get apDocAdded;

  /// No description provided for @apAgreements.
  ///
  /// In en, this message translates to:
  /// **'Agreements'**
  String get apAgreements;

  /// No description provided for @apAg1.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information I gave is accurate'**
  String get apAg1;

  /// No description provided for @apAg2.
  ///
  /// In en, this message translates to:
  /// **'I agree to the **Terms of use**'**
  String get apAg2;

  /// No description provided for @apAg3.
  ///
  /// In en, this message translates to:
  /// **'I have read the **Privacy policy**'**
  String get apAg3;

  /// No description provided for @apAg4.
  ///
  /// In en, this message translates to:
  /// **'I agree to the **Restaurant partner agreement**, including honouring my discount on the days I chose'**
  String get apAg4;

  /// No description provided for @apAg5.
  ///
  /// In en, this message translates to:
  /// **'Send me tips and product news (optional)'**
  String get apAg5;

  /// No description provided for @apErrAgree.
  ///
  /// In en, this message translates to:
  /// **'Please accept all the required agreements'**
  String get apErrAgree;

  /// No description provided for @apStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Application status'**
  String get apStatusTitle;

  /// No description provided for @apReceived.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get apReceived;

  /// No description provided for @apThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks {name}. We will email when we have decided.'**
  String apThanks(String name);

  /// No description provided for @apRef.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get apRef;

  /// No description provided for @apRefSub.
  ///
  /// In en, this message translates to:
  /// **'Keep this if you contact us'**
  String get apRefSub;

  /// No description provided for @apNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get apNext;

  /// No description provided for @apN1.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get apN1;

  /// No description provided for @apN2.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get apN2;

  /// No description provided for @apN2s.
  ///
  /// In en, this message translates to:
  /// **'We check your details and documents · 1 to 3 business days'**
  String get apN2s;

  /// No description provided for @apN3.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get apN3;

  /// No description provided for @apN3s.
  ///
  /// In en, this message translates to:
  /// **'You get an email and can log in'**
  String get apN3s;

  /// No description provided for @apN4.
  ///
  /// In en, this message translates to:
  /// **'Go live'**
  String get apN4;

  /// No description provided for @apN4s.
  ///
  /// In en, this message translates to:
  /// **'Customers can find you on Tabetai'**
  String get apN4s;

  /// No description provided for @apOwnPending.
  ///
  /// In en, this message translates to:
  /// **'Pending. You get the badge once we confirm your documents.'**
  String get apOwnPending;

  /// No description provided for @apPreviewT.
  ///
  /// In en, this message translates to:
  /// **'Your page preview'**
  String get apPreviewT;

  /// No description provided for @apIntroSub.
  ///
  /// In en, this message translates to:
  /// **'Join the restaurants filling their tables with Tabetai.'**
  String get apIntroSub;

  /// No description provided for @apStat1.
  ///
  /// In en, this message translates to:
  /// **'to join'**
  String get apStat1;

  /// No description provided for @apStat2.
  ///
  /// In en, this message translates to:
  /// **'commission'**
  String get apStat2;

  /// No description provided for @apStat3.
  ///
  /// In en, this message translates to:
  /// **'discount days'**
  String get apStat3;

  /// No description provided for @apWhy.
  ///
  /// In en, this message translates to:
  /// **'Why restaurants choose Tabetai'**
  String get apWhy;

  /// No description provided for @ai1t.
  ///
  /// In en, this message translates to:
  /// **'Fill your quiet days'**
  String get ai1t;

  /// No description provided for @ai1b.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 weekdays and set a discount for each. Customers come on the days you need them most.'**
  String get ai1b;

  /// No description provided for @ai2t.
  ///
  /// In en, this message translates to:
  /// **'Free to join, no commission'**
  String get ai2t;

  /// No description provided for @ai2b.
  ///
  /// In en, this message translates to:
  /// **'Joining is free. You keep 100% of every sale. No fee per customer, no fee per order.'**
  String get ai2b;

  /// No description provided for @ai3t.
  ///
  /// In en, this message translates to:
  /// **'Turn visitors into regulars'**
  String get ai3t;

  /// No description provided for @ai3b.
  ///
  /// In en, this message translates to:
  /// **'Stamp cards and 25% coupons give guests a reason to come back to you.'**
  String get ai3b;

  /// No description provided for @ai4t.
  ///
  /// In en, this message translates to:
  /// **'Real customers only'**
  String get ai4t;

  /// No description provided for @ai4b.
  ///
  /// In en, this message translates to:
  /// **'Guests scan your QR and photograph the bill live. No fake visits, no disputes.'**
  String get ai4b;

  /// No description provided for @ai5t.
  ///
  /// In en, this message translates to:
  /// **'One simple dashboard'**
  String get ai5t;

  /// No description provided for @ai5b.
  ///
  /// In en, this message translates to:
  /// **'Track visits, sales and reviews, correct any amount and export a monthly report.'**
  String get ai5b;

  /// No description provided for @apApplyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now, it is free'**
  String get apApplyNow;

  /// No description provided for @apNoPay.
  ///
  /// In en, this message translates to:
  /// **'No payment details needed'**
  String get apNoPay;

  /// No description provided for @oiHero.
  ///
  /// In en, this message translates to:
  /// **'More guests on your quiet days. Zero commission.'**
  String get oiHero;

  /// No description provided for @oiSub.
  ///
  /// In en, this message translates to:
  /// **'Join the restaurants filling their tables with Tabetai.'**
  String get oiSub;

  /// No description provided for @oiS1.
  ///
  /// In en, this message translates to:
  /// **'to join'**
  String get oiS1;

  /// No description provided for @oiS2.
  ///
  /// In en, this message translates to:
  /// **'commission'**
  String get oiS2;

  /// No description provided for @oiS3.
  ///
  /// In en, this message translates to:
  /// **'discount days'**
  String get oiS3;

  /// No description provided for @oiWhy.
  ///
  /// In en, this message translates to:
  /// **'Why restaurants choose Tabetai'**
  String get oiWhy;

  /// No description provided for @oiC1T.
  ///
  /// In en, this message translates to:
  /// **'Fill your quiet days'**
  String get oiC1T;

  /// No description provided for @oiC1B.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 weekdays and set a discount for each. Customers come on the days you need them most.'**
  String get oiC1B;

  /// No description provided for @oiC2T.
  ///
  /// In en, this message translates to:
  /// **'Free to join, no commission'**
  String get oiC2T;

  /// No description provided for @oiC2B.
  ///
  /// In en, this message translates to:
  /// **'Joining is free. You keep 100% of every sale. No fee per customer, no fee per order.'**
  String get oiC2B;

  /// No description provided for @oiC3T.
  ///
  /// In en, this message translates to:
  /// **'Turn visitors into regulars'**
  String get oiC3T;

  /// No description provided for @oiC3B.
  ///
  /// In en, this message translates to:
  /// **'Stamp cards and 25% coupons give customers a reason to come back to you.'**
  String get oiC3B;

  /// No description provided for @oiC4T.
  ///
  /// In en, this message translates to:
  /// **'Real customers only'**
  String get oiC4T;

  /// No description provided for @oiC4B.
  ///
  /// In en, this message translates to:
  /// **'Customers scan your QR and photograph the bill live. No fake visits, no disputes.'**
  String get oiC4B;

  /// No description provided for @oiApply.
  ///
  /// In en, this message translates to:
  /// **'Apply now, it is free'**
  String get oiApply;

  /// No description provided for @oiNote.
  ///
  /// In en, this message translates to:
  /// **'No payment details needed'**
  String get oiNote;

  /// No description provided for @stsTitle.
  ///
  /// In en, this message translates to:
  /// **'Application status'**
  String get stsTitle;

  /// No description provided for @stsReceived.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get stsReceived;

  /// No description provided for @stsThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We will email when we have decided.'**
  String get stsThanks;

  /// No description provided for @stsRef.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get stsRef;

  /// No description provided for @stsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this if you contact us'**
  String get stsKeep;

  /// No description provided for @stsNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get stsNext;

  /// No description provided for @stsSent.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get stsSent;

  /// No description provided for @stsReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get stsReview;

  /// No description provided for @stsReviewSub.
  ///
  /// In en, this message translates to:
  /// **'We check your details and documents · 1 to 3 business days'**
  String get stsReviewSub;

  /// No description provided for @stsApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get stsApproved;

  /// No description provided for @stsApprovedSub.
  ///
  /// In en, this message translates to:
  /// **'You get an email and can log in'**
  String get stsApprovedSub;

  /// No description provided for @stsLive.
  ///
  /// In en, this message translates to:
  /// **'Go live'**
  String get stsLive;

  /// No description provided for @stsLiveSub.
  ///
  /// In en, this message translates to:
  /// **'Customers can find you on Tabetai'**
  String get stsLiveSub;

  /// No description provided for @stsOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get stsOwnership;

  /// No description provided for @stsVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified owner'**
  String get stsVerified;

  /// No description provided for @stsVerifiedSub.
  ///
  /// In en, this message translates to:
  /// **'Pending. You get the badge once we confirm your documents.'**
  String get stsVerifiedSub;

  /// No description provided for @stsPreview.
  ///
  /// In en, this message translates to:
  /// **'Your page preview'**
  String get stsPreview;

  /// No description provided for @txToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get txToday;

  /// No description provided for @txYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get txYesterday;

  /// No description provided for @txCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get txCorrected;

  /// No description provided for @txPaid2.
  ///
  /// In en, this message translates to:
  /// **'Customer paid'**
  String get txPaid2;

  /// No description provided for @txBillSub.
  ///
  /// In en, this message translates to:
  /// **'Bill {bill} − {pct}% ({disc})'**
  String txBillSub(String bill, String pct, String disc);

  /// No description provided for @txBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the bill'**
  String get txBillPhoto;

  /// No description provided for @txBillTyped.
  ///
  /// In en, this message translates to:
  /// **'Typed in, no bill'**
  String get txBillTyped;

  /// No description provided for @txStampGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get txStampGiven;

  /// No description provided for @txStampNot.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get txStampNot;

  /// No description provided for @txManualNote.
  ///
  /// In en, this message translates to:
  /// **'The customer had no bill, so the amount was typed in by hand.'**
  String get txManualNote;

  /// No description provided for @txCorrNote.
  ///
  /// In en, this message translates to:
  /// **'The customer asked for a correction and says the bill was {amount}.'**
  String txCorrNote(String amount);

  /// No description provided for @txBillPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill photo'**
  String get txBillPhotoTitle;

  /// No description provided for @txBillGone.
  ///
  /// In en, this message translates to:
  /// **'The photo is no longer available.'**
  String get txBillGone;

  /// No description provided for @txHCreated.
  ///
  /// In en, this message translates to:
  /// **'Created by customer · {when}'**
  String txHCreated(String when);

  /// No description provided for @txHAsked.
  ///
  /// In en, this message translates to:
  /// **'Customer asked for a correction · {when}'**
  String txHAsked(String when);

  /// No description provided for @txHEdited.
  ///
  /// In en, this message translates to:
  /// **'Amount edited by restaurant: {from} to {to} · {when}'**
  String txHEdited(String from, String to, String when);

  /// No description provided for @txHConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Amount confirmed by restaurant · {when}'**
  String txHConfirmed(String when);

  /// No description provided for @txHCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by restaurant · {when}'**
  String txHCancelled(String when);

  /// No description provided for @txCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel transaction'**
  String get txCancel;

  /// No description provided for @eaTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit amount'**
  String get eaTitle;

  /// No description provided for @eaSub.
  ///
  /// In en, this message translates to:
  /// **'{ref} · {name}. Current bill {bill}.'**
  String eaSub(String ref, String name, String bill);

  /// No description provided for @eaTotal.
  ///
  /// In en, this message translates to:
  /// **'Correct bill total (¥)'**
  String get eaTotal;

  /// No description provided for @eaDisc.
  ///
  /// In en, this message translates to:
  /// **'Discount {pct}% = −{amount}'**
  String eaDisc(String pct, String amount);

  /// No description provided for @eaPays.
  ///
  /// In en, this message translates to:
  /// **'Customer pays {amount}'**
  String eaPays(String amount);

  /// No description provided for @eaReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get eaReason;

  /// No description provided for @eaR1.
  ///
  /// In en, this message translates to:
  /// **'Customer entered a wrong amount'**
  String get eaR1;

  /// No description provided for @eaR2.
  ///
  /// In en, this message translates to:
  /// **'Charged a different amount'**
  String get eaR2;

  /// No description provided for @eaOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get eaOther;

  /// No description provided for @eaNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the customer (optional)'**
  String get eaNote;

  /// No description provided for @eaNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Short explanation'**
  String get eaNoteHint;

  /// No description provided for @eaInfo.
  ///
  /// In en, this message translates to:
  /// **'The customer is notified and sees the new amount.'**
  String get eaInfo;

  /// No description provided for @eaCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get eaCancel;

  /// No description provided for @eaSave.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get eaSave;

  /// No description provided for @eaNoteNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add a short note for “Other”.'**
  String get eaNoteNeeded;

  /// No description provided for @ccTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this transaction?'**
  String get ccTitle;

  /// No description provided for @ccSub.
  ///
  /// In en, this message translates to:
  /// **'{ref} · {name} · {amount}. The discount and the stamp will be removed from the customer\'s account and they are notified.'**
  String ccSub(String ref, String name, String amount);

  /// No description provided for @ccR1.
  ///
  /// In en, this message translates to:
  /// **'Wrong restaurant'**
  String get ccR1;

  /// No description provided for @ccR2.
  ///
  /// In en, this message translates to:
  /// **'Duplicate entry'**
  String get ccR2;

  /// No description provided for @ccR3.
  ///
  /// In en, this message translates to:
  /// **'Not our customer'**
  String get ccR3;

  /// No description provided for @ccKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get ccKeep;

  /// No description provided for @ccGo.
  ///
  /// In en, this message translates to:
  /// **'Cancel transaction'**
  String get ccGo;

  /// No description provided for @ovVsBefore.
  ///
  /// In en, this message translates to:
  /// **'vs before'**
  String get ovVsBefore;

  /// No description provided for @ovStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps & coupons'**
  String get ovStamps;

  /// No description provided for @ovLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get ovLast30;

  /// No description provided for @ovStampsGiven.
  ///
  /// In en, this message translates to:
  /// **'Stamps given'**
  String get ovStampsGiven;

  /// No description provided for @ovCouponsIssued.
  ///
  /// In en, this message translates to:
  /// **'Coupons issued'**
  String get ovCouponsIssued;

  /// No description provided for @ovCouponsUsed.
  ///
  /// In en, this message translates to:
  /// **'Coupons used'**
  String get ovCouponsUsed;

  /// No description provided for @ovNear.
  ///
  /// In en, this message translates to:
  /// **'{n} customers are one stamp away from a 25% coupon.'**
  String ovNear(String n);

  /// No description provided for @ovTodayVisits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s visits'**
  String get ovTodayVisits;

  /// No description provided for @ovSoFar.
  ///
  /// In en, this message translates to:
  /// **'{n} so far'**
  String ovSoFar(String n);

  /// No description provided for @ovCoupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get ovCoupon;

  /// No description provided for @ovCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get ovCheck;

  /// No description provided for @ovAfter.
  ///
  /// In en, this message translates to:
  /// **'After discounts'**
  String get ovAfter;

  /// No description provided for @ovBill.
  ///
  /// In en, this message translates to:
  /// **'bill {amount}'**
  String ovBill(String amount);

  /// No description provided for @qrSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant QR code'**
  String get qrSheetTitle;

  /// No description provided for @qrSheetSub.
  ///
  /// In en, this message translates to:
  /// **'Customers scan it to start a visit.'**
  String get qrSheetSub;

  /// No description provided for @qrSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get qrSaveImage;

  /// No description provided for @rdLogoutQ.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get rdLogoutQ;

  /// No description provided for @rdLogoutSub.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use the dashboard.'**
  String get rdLogoutSub;

  /// No description provided for @mnSub.
  ///
  /// In en, this message translates to:
  /// **'The dishes customers see on your restaurant page.'**
  String get mnSub;

  /// No description provided for @mnFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get mnFreePlan;

  /// No description provided for @mnLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} free dish left.'**
  String mnLeft(String n);

  /// No description provided for @mnLeftMany.
  ///
  /// In en, this message translates to:
  /// **'{n} free dishes left.'**
  String mnLeftMany(String n);

  /// No description provided for @mnFull.
  ///
  /// In en, this message translates to:
  /// **'You have used all free dishes.'**
  String get mnFull;

  /// No description provided for @mnPremiumPlan.
  ///
  /// In en, this message translates to:
  /// **'Premium plan'**
  String get mnPremiumPlan;

  /// No description provided for @mnNoLimit.
  ///
  /// In en, this message translates to:
  /// **'{n} dishes · no limit'**
  String mnNoLimit(String n);

  /// No description provided for @dsAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get dsAddPhoto;

  /// No description provided for @dsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Miso Ramen'**
  String get dsNameHint;

  /// No description provided for @dsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get dsCategory;

  /// No description provided for @dsDescHint.
  ///
  /// In en, this message translates to:
  /// **'Short description customers will read'**
  String get dsDescHint;

  /// No description provided for @dsPriceHint.
  ///
  /// In en, this message translates to:
  /// **'1000'**
  String get dsPriceHint;

  /// No description provided for @dsSave.
  ///
  /// In en, this message translates to:
  /// **'Save dish'**
  String get dsSave;

  /// No description provided for @dsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get dsRemove;

  /// No description provided for @dsDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get dsDescLabel;

  /// No description provided for @dsName2.
  ///
  /// In en, this message translates to:
  /// **'Dish name'**
  String get dsName2;

  /// No description provided for @upTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited menu items'**
  String get upTitle;

  /// No description provided for @upSub.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes 6 items. Upgrade to add as many as you want.'**
  String get upSub;

  /// No description provided for @upChk1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited menu items'**
  String get upChk1;

  /// No description provided for @upChk2.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime'**
  String get upChk2;

  /// No description provided for @upAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get upAnnual;

  /// No description provided for @upAnnualSub.
  ///
  /// In en, this message translates to:
  /// **'Billed once a year'**
  String get upAnnualSub;

  /// No description provided for @upMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get upMonthly;

  /// No description provided for @upMonthlySub.
  ///
  /// In en, this message translates to:
  /// **'Billed every month'**
  String get upMonthlySub;

  /// No description provided for @upPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get upPerYear;

  /// No description provided for @upPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get upPerMonth;

  /// No description provided for @upFree2.
  ///
  /// In en, this message translates to:
  /// **'2 months free'**
  String get upFree2;

  /// No description provided for @upBtn.
  ///
  /// In en, this message translates to:
  /// **'Upgrade · {price} / year'**
  String upBtn(String price);

  /// No description provided for @upBtnM.
  ///
  /// In en, this message translates to:
  /// **'Upgrade · {price} / month'**
  String upBtnM(String price);

  /// No description provided for @stInfo.
  ///
  /// In en, this message translates to:
  /// **'**Owner** manages plan and discount. **Manager** fixes transactions and edits the menu. **Staff** can only view transactions.'**
  String get stInfo;

  /// No description provided for @stYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get stYou;

  /// No description provided for @stOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get stOwner;

  /// No description provided for @stInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite staff'**
  String get stInviteTitle;

  /// No description provided for @stEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get stEmail;

  /// No description provided for @stEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@email.com'**
  String get stEmailHint;

  /// No description provided for @stRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get stRole;

  /// No description provided for @stSend.
  ///
  /// In en, this message translates to:
  /// **'Send invite'**
  String get stSend;

  /// No description provided for @stRemoveQ.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String stRemoveQ(String name);

  /// No description provided for @stRemoveSub.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to the dashboard.'**
  String get stRemoveSub;

  /// No description provided for @stInvitedName.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get stInvitedName;

  /// No description provided for @rvSub.
  ///
  /// In en, this message translates to:
  /// **'Only customers with a verified visit can rate you.'**
  String get rvSub;

  /// No description provided for @rvVerifiedRatings.
  ///
  /// In en, this message translates to:
  /// **'{n} verified ratings'**
  String rvVerifiedRatings(String n);

  /// No description provided for @rvRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent reviews'**
  String get rvRecent;

  /// No description provided for @rvVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified visit'**
  String get rvVerified;

  /// No description provided for @rvYourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get rvYourReply;

  /// No description provided for @rvReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get rvReply;

  /// No description provided for @rvReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get rvReport;

  /// No description provided for @rvReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String rvReplyTo(String name);

  /// No description provided for @rvReplySub.
  ///
  /// In en, this message translates to:
  /// **'You can reply once. Keep it short and friendly.'**
  String get rvReplySub;

  /// No description provided for @rvSendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get rvSendReply;

  /// No description provided for @rvAgo0.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rvAgo0;

  /// No description provided for @rvAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String rvAgoDays(String n);

  /// No description provided for @rvAgoDay.
  ///
  /// In en, this message translates to:
  /// **'1 day ago'**
  String get rvAgoDay;

  /// No description provided for @rvAgoWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week ago'**
  String get rvAgoWeek;

  /// No description provided for @rvAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n} weeks ago'**
  String rvAgoWeeks(String n);

  /// No description provided for @rvAgoMonths.
  ///
  /// In en, this message translates to:
  /// **'{n} months ago'**
  String rvAgoMonths(String n);

  /// No description provided for @pmStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get pmStarted;

  /// No description provided for @pmRenewsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Renews monthly on'**
  String get pmRenewsMonthly;

  /// No description provided for @pmRenewsYearly.
  ///
  /// In en, this message translates to:
  /// **'Renews yearly on'**
  String get pmRenewsYearly;

  /// No description provided for @pmPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pmPrice;

  /// No description provided for @pmPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String pmPerMonth(String price);

  /// No description provided for @pmPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String pmPerYear(String price);

  /// No description provided for @pmMonthlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get pmMonthlyPlan;

  /// No description provided for @pmYearlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get pmYearlyPlan;

  /// No description provided for @pmGetUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Get unlimited items'**
  String get pmGetUnlimited;

  /// No description provided for @pfVerifiedOwner.
  ///
  /// In en, this message translates to:
  /// **'Verified owner'**
  String get pfVerifiedOwner;

  /// No description provided for @pfCustomHours.
  ///
  /// In en, this message translates to:
  /// **'Custom hours'**
  String get pfCustomHours;

  /// No description provided for @pfAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get pfAbout;

  /// No description provided for @pfSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get pfSave;

  /// No description provided for @owsNotif.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get owsNotif;

  /// No description provided for @owsVisits.
  ///
  /// In en, this message translates to:
  /// **'New visits'**
  String get owsVisits;

  /// No description provided for @owsVisitsSub.
  ///
  /// In en, this message translates to:
  /// **'When a customer uses a discount'**
  String get owsVisitsSub;

  /// No description provided for @owsReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts to review'**
  String get owsReceipts;

  /// No description provided for @owsReceiptsSub.
  ///
  /// In en, this message translates to:
  /// **'When a visit needs your decision'**
  String get owsReceiptsSub;

  /// No description provided for @owsReviews.
  ///
  /// In en, this message translates to:
  /// **'New reviews'**
  String get owsReviews;

  /// No description provided for @owsReviewsSub.
  ///
  /// In en, this message translates to:
  /// **'When a customer rates you'**
  String get owsReviewsSub;

  /// No description provided for @owsReminders.
  ///
  /// In en, this message translates to:
  /// **'Discount reminders'**
  String get owsReminders;

  /// No description provided for @owsRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Before a scheduled change starts'**
  String get owsRemindersSub;

  /// No description provided for @owsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get owsLanguage;

  /// No description provided for @owsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get owsAccount;

  /// No description provided for @owsChangePw.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get owsChangePw;

  /// No description provided for @owsPwSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to {email}.'**
  String owsPwSent(String email);

  /// No description provided for @owsPwNone.
  ///
  /// In en, this message translates to:
  /// **'No email on this account.'**
  String get owsPwNone;

  /// No description provided for @owsDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get owsDeleteQ;

  /// No description provided for @owsDeleteSub.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant page, menu and reviews will be removed. This cannot be undone.'**
  String get owsDeleteSub;

  /// No description provided for @owsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get owsKeep;

  /// No description provided for @owsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get owsDelete;

  /// No description provided for @ohTitle.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get ohTitle;

  /// No description provided for @ohStill.
  ///
  /// In en, this message translates to:
  /// **'Still need help? Contact us'**
  String get ohStill;

  /// No description provided for @ohQ1.
  ///
  /// In en, this message translates to:
  /// **'How does the discount work?'**
  String get ohQ1;

  /// No description provided for @ohA1.
  ///
  /// In en, this message translates to:
  /// **'Customers get your discount on the 2 days you choose. Four stamps at your restaurant give them a 25% coupon, valid any day for 30 days.'**
  String get ohA1;

  /// No description provided for @ohQ2.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t I change my discount?'**
  String get ohQ2;

  /// No description provided for @ohA2.
  ///
  /// In en, this message translates to:
  /// **'A change can be made every 2 months and always starts on the 1st of a month. Until the day before it starts, you can still edit or cancel it.'**
  String get ohA2;

  /// No description provided for @ohQ3.
  ///
  /// In en, this message translates to:
  /// **'How do I fix a wrong transaction?'**
  String get ohQ3;

  /// No description provided for @ohA3.
  ///
  /// In en, this message translates to:
  /// **'Open the transaction and tap Cancel, then pick a reason. The customer is notified. Amounts come from the bill and cannot be edited.'**
  String get ohA3;

  /// No description provided for @ohQ4.
  ///
  /// In en, this message translates to:
  /// **'How many menu items can I add?'**
  String get ohQ4;

  /// No description provided for @ohA4.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes 6 menu dishes. Unlimited dishes need a paid monthly or annual plan.'**
  String get ohA4;

  /// No description provided for @ohQ5.
  ///
  /// In en, this message translates to:
  /// **'What if a customer entered the wrong restaurant?'**
  String get ohQ5;

  /// No description provided for @ohA5.
  ///
  /// In en, this message translates to:
  /// **'Cancel the transaction with the reason Wrong restaurant. The customer is told and can scan again.'**
  String get ohA5;

  /// No description provided for @ohQ6.
  ///
  /// In en, this message translates to:
  /// **'Where is my QR code?'**
  String get ohQ6;

  /// No description provided for @ohA6.
  ///
  /// In en, this message translates to:
  /// **'Open the menu and tap QR code. You can save it, or print a poster for your counter.'**
  String get ohA6;

  /// No description provided for @ocTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get ocTitle;

  /// No description provided for @ocAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get ocAbout;

  /// No description provided for @ocQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get ocQuestion;

  /// No description provided for @ocProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get ocProblem;

  /// No description provided for @ocSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get ocSuggestion;

  /// No description provided for @ocMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get ocMessage;

  /// No description provided for @ocHint.
  ///
  /// In en, this message translates to:
  /// **'Write your message'**
  String get ocHint;

  /// No description provided for @ocSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get ocSend;

  /// No description provided for @ocSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent. Reference {ref}.'**
  String ocSent(String ref);

  /// No description provided for @olUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated November 1, 2026'**
  String get olUpdated;

  /// No description provided for @olPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant partner agreement'**
  String get olPartnerTitle;

  /// No description provided for @olPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get olPrivacyTitle;

  /// No description provided for @olTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & conditions'**
  String get olTermsTitle;

  /// No description provided for @olPr1h.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get olPr1h;

  /// No description provided for @olPr1.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant details, menu, staff accounts, and the visits, receipts and ratings customers create at your restaurant.'**
  String get olPr1;

  /// No description provided for @olPr2h.
  ///
  /// In en, this message translates to:
  /// **'How we use it'**
  String get olPr2h;

  /// No description provided for @olPr2.
  ///
  /// In en, this message translates to:
  /// **'To run discounts, stamps, coupons and ratings, to verify visits, and to show you your dashboard and reports.'**
  String get olPr2;

  /// No description provided for @olPr3h.
  ///
  /// In en, this message translates to:
  /// **'What customers see'**
  String get olPr3h;

  /// No description provided for @olPr3.
  ///
  /// In en, this message translates to:
  /// **'Customers see your public restaurant page, menu and ratings. You only see customers\' initials and visit details.'**
  String get olPr3;

  /// No description provided for @olPr4h.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get olPr4h;

  /// No description provided for @olPr4.
  ///
  /// In en, this message translates to:
  /// **'We do not sell your data. We share it only with service providers that help us run Tabetai, or when the law requires it.'**
  String get olPr4;

  /// No description provided for @olPr5h.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get olPr5h;

  /// No description provided for @olPr5.
  ///
  /// In en, this message translates to:
  /// **'You can edit your profile, export your data, or ask us to delete your account from Settings or by contacting us.'**
  String get olPr5;

  /// No description provided for @olT1h.
  ///
  /// In en, this message translates to:
  /// **'Using Tabetai'**
  String get olT1h;

  /// No description provided for @olT1.
  ///
  /// In en, this message translates to:
  /// **'You confirm you are authorised to represent the restaurant and that the information you give us is accurate.'**
  String get olT1;

  /// No description provided for @olT2h.
  ///
  /// In en, this message translates to:
  /// **'Discounts and coupons'**
  String get olT2h;

  /// No description provided for @olT2.
  ///
  /// In en, this message translates to:
  /// **'You must honour the discounts you publish on the days you choose. Discount changes start on the 1st of a month and can be made every 2 months.'**
  String get olT2;

  /// No description provided for @olT3h.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get olT3h;

  /// No description provided for @olT3.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes 6 menu items and no commission. Unlimited items require a paid monthly or annual plan.'**
  String get olT3;

  /// No description provided for @olT4h.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get olT4h;

  /// No description provided for @olT4.
  ///
  /// In en, this message translates to:
  /// **'You can cancel a transaction when it is wrong. Amounts come from the customer\'s bill and cannot be edited. Customers are notified of every cancellation.'**
  String get olT4;

  /// No description provided for @olT5h.
  ///
  /// In en, this message translates to:
  /// **'Ending your account'**
  String get olT5h;

  /// No description provided for @olT5.
  ///
  /// In en, this message translates to:
  /// **'You can stop using Tabetai at any time. We may suspend accounts that break these terms.'**
  String get olT5;

  /// No description provided for @olT6h.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get olT6h;

  /// No description provided for @olT6.
  ///
  /// In en, this message translates to:
  /// **'We may update these terms and will tell you before important changes take effect.'**
  String get olT6;

  /// No description provided for @olA1h.
  ///
  /// In en, this message translates to:
  /// **'Free to join'**
  String get olA1h;

  /// No description provided for @olA1.
  ///
  /// In en, this message translates to:
  /// **'Joining Tabetai is free and Tabetai takes no commission on your sales. The free plan includes 6 menu dishes. Unlimited dishes need a paid plan.'**
  String get olA1;

  /// No description provided for @olA2h.
  ///
  /// In en, this message translates to:
  /// **'Your discount'**
  String get olA2h;

  /// No description provided for @olA2.
  ///
  /// In en, this message translates to:
  /// **'You choose 2 days a week, each with a discount of 15%, 18%, 20%, 22% or 25%. You must honour it for every customer who shows a valid Tabetai visit on those days.'**
  String get olA2;

  /// No description provided for @olA3h.
  ///
  /// In en, this message translates to:
  /// **'Changing your discount'**
  String get olA3h;

  /// No description provided for @olA3.
  ///
  /// In en, this message translates to:
  /// **'The discount can be changed every 2 months and always starts on the 1st of a month. This protects customers who plan visits around your discount days.'**
  String get olA3;

  /// No description provided for @olA4h.
  ///
  /// In en, this message translates to:
  /// **'Stamps and coupons'**
  String get olA4h;

  /// No description provided for @olA4.
  ///
  /// In en, this message translates to:
  /// **'Four stamps at your restaurant earn a 25% coupon, valid any day for 30 days. Coupon visits do not earn a stamp and cannot be combined with your daily discount.'**
  String get olA4;

  /// No description provided for @olA5h.
  ///
  /// In en, this message translates to:
  /// **'Accurate information'**
  String get olA5h;

  /// No description provided for @olA5.
  ///
  /// In en, this message translates to:
  /// **'Your address, hours, menu and photos must be accurate and belong to you. We may remove content that is misleading.'**
  String get olA5;

  /// No description provided for @olA6h.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get olA6h;

  /// No description provided for @olA6.
  ///
  /// In en, this message translates to:
  /// **'You confirm you own the restaurant or are authorised to act for it. We may ask for more documents at any time.'**
  String get olA6;

  /// No description provided for @olA7h.
  ///
  /// In en, this message translates to:
  /// **'Ending the agreement'**
  String get olA7h;

  /// No description provided for @olA7.
  ///
  /// In en, this message translates to:
  /// **'Either side can end this agreement at any time. Open visits and coupons must still be honoured for 30 days.'**
  String get olA7;

  /// No description provided for @rpExport.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get rpExport;

  /// No description provided for @rpPeriod.
  ///
  /// In en, this message translates to:
  /// **'{from} - {to}'**
  String rpPeriod(String from, String to);

  /// No description provided for @rpInProgress.
  ///
  /// In en, this message translates to:
  /// **'(month in progress)'**
  String get rpInProgress;

  /// No description provided for @rpCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get rpCustomers;

  /// No description provided for @rpRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue via Tabetai'**
  String get rpRevenue;

  /// No description provided for @rpDiscountGiven.
  ///
  /// In en, this message translates to:
  /// **'Discount given'**
  String get rpDiscountGiven;

  /// No description provided for @rpAvgBill.
  ///
  /// In en, this message translates to:
  /// **'Average bill'**
  String get rpAvgBill;

  /// No description provided for @rpPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Visits per week'**
  String get rpPerWeek;

  /// No description provided for @rpBillTotal.
  ///
  /// In en, this message translates to:
  /// **'Bill total {amount}'**
  String rpBillTotal(String amount);

  /// No description provided for @rpWk.
  ///
  /// In en, this message translates to:
  /// **'Wk {n}'**
  String rpWk(String n);

  /// No description provided for @rpByWeekday.
  ///
  /// In en, this message translates to:
  /// **'Visits by weekday'**
  String get rpByWeekday;

  /// No description provided for @rpDiscountDay.
  ///
  /// In en, this message translates to:
  /// **'Discount day'**
  String get rpDiscountDay;

  /// No description provided for @rpOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get rpOtherDay;

  /// No description provided for @rpNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get rpNew;

  /// No description provided for @rpReturning.
  ///
  /// In en, this message translates to:
  /// **'Returning'**
  String get rpReturning;

  /// No description provided for @rpReturnRate.
  ///
  /// In en, this message translates to:
  /// **'Return rate'**
  String get rpReturnRate;

  /// No description provided for @rpStampsCoupons.
  ///
  /// In en, this message translates to:
  /// **'Stamps & coupons'**
  String get rpStampsCoupons;

  /// No description provided for @rpStamps.
  ///
  /// In en, this message translates to:
  /// **'Stamps given'**
  String get rpStamps;

  /// No description provided for @rpIssued.
  ///
  /// In en, this message translates to:
  /// **'Coupons issued'**
  String get rpIssued;

  /// No description provided for @rpUsed.
  ///
  /// In en, this message translates to:
  /// **'Coupons used'**
  String get rpUsed;

  /// No description provided for @rpRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get rpRatings;

  /// No description provided for @rpAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get rpAverage;

  /// No description provided for @rpNewRatings.
  ///
  /// In en, this message translates to:
  /// **'New ratings'**
  String get rpNewRatings;

  /// No description provided for @rpTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get rpTransactions;

  /// No description provided for @rpFixes.
  ///
  /// In en, this message translates to:
  /// **'Fixes'**
  String get rpFixes;

  /// No description provided for @rpCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get rpCorrected;

  /// No description provided for @rpCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get rpCancelled;

  /// No description provided for @rpUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get rpUnchanged;

  /// No description provided for @rpDiscountMonth.
  ///
  /// In en, this message translates to:
  /// **'Discount this month'**
  String get rpDiscountMonth;

  /// No description provided for @apMinSub.
  ///
  /// In en, this message translates to:
  /// **'Below this amount there is no discount and no stamp. It is the same on both days.'**
  String get apMinSub;

  /// No description provided for @errNoBillTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Without a bill photo the amount can be at most ¥10,000. Take a photo of the bill.'**
  String get errNoBillTooHigh;

  /// No description provided for @hoursLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Your discount days stay open. To close one, change your discount first.'**
  String get hoursLockedNote;

  /// No description provided for @discOpenOnly.
  ///
  /// In en, this message translates to:
  /// **'Only days you are open can have a discount.'**
  String get discOpenOnly;

  /// No description provided for @errDayClosed.
  ///
  /// In en, this message translates to:
  /// **'A discount day must be a day the restaurant is open.'**
  String get errDayClosed;

  /// No description provided for @suPass2.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get suPass2;

  /// No description provided for @suPass2Hint.
  ///
  /// In en, this message translates to:
  /// **'Type the password again'**
  String get suPass2Hint;

  /// No description provided for @errPass2Empty.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get errPass2Empty;

  /// No description provided for @errPassMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get errPassMatch;

  /// No description provided for @bStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get bStart;

  /// No description provided for @usedTodayBtn.
  ///
  /// In en, this message translates to:
  /// **'Used today'**
  String get usedTodayBtn;

  /// No description provided for @usedTodayNote.
  ///
  /// In en, this message translates to:
  /// **'You already used your discount here today. Come back on your next discount day.'**
  String get usedTodayNote;

  /// No description provided for @oneADay.
  ///
  /// In en, this message translates to:
  /// **'One discount per restaurant per day. You can use discounts at other restaurants as often as you like.'**
  String get oneADay;

  /// No description provided for @faqQ7.
  ///
  /// In en, this message translates to:
  /// **'Can I use the discount twice in one day?'**
  String get faqQ7;

  /// No description provided for @faqA7.
  ///
  /// In en, this message translates to:
  /// **'Once per restaurant per day. You can use discounts at other restaurants as many times as you like.'**
  String get faqA7;

  /// No description provided for @rdAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rdAll;

  /// No description provided for @pwRule8.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get pwRule8;

  /// No description provided for @pwRuleCap.
  ///
  /// In en, this message translates to:
  /// **'A capital letter (A-Z)'**
  String get pwRuleCap;

  /// No description provided for @pwRuleSym.
  ///
  /// In en, this message translates to:
  /// **'A symbol, for example ! ? # @ \$ %'**
  String get pwRuleSym;

  /// No description provided for @pwVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your payment yet. It will retry automatically. If you were charged and nothing changes, contact support.'**
  String get pwVerifyFailed;

  /// No description provided for @rateFbTitle.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get rateFbTitle;

  /// No description provided for @rateFbSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us so we can fix it. This goes to our support team, not to the store.'**
  String get rateFbSub;

  /// No description provided for @rateFbHint.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get rateFbHint;

  /// No description provided for @rateFbSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get rateFbSend;

  /// No description provided for @rateFbThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We will look into it.'**
  String get rateFbThanks;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
