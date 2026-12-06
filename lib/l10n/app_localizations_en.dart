// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tabetai';

  @override
  String get tagline => 'Eat more, pay less';

  @override
  String get tabHome => 'Home';

  @override
  String get tabRestaurants => 'Restaurants';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabStamps => 'Stamps';

  @override
  String get tabProfile => 'Profile';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get started';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get retry => 'Retry';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get submit => 'Submit';

  @override
  String get openSettings => 'Open settings';

  @override
  String get onb1Title => 'Discounts on chosen days';

  @override
  String get onb1Body =>
      'Each restaurant picks two days a week with a fixed discount.';

  @override
  String get onb2Title => 'Scan at the restaurant';

  @override
  String get onb2Body =>
      'Scan the table QR code when you are at the restaurant.';

  @override
  String get onb3Title => 'Photograph the bill';

  @override
  String get onb3Body =>
      'Take a live photo of your bill. Gallery photos are not accepted.';

  @override
  String get onb4Title => 'Collect stamps';

  @override
  String get onb4Body => 'Every valid visit earns a stamp at that restaurant.';

  @override
  String get onb5Title => 'Get a 25% coupon';

  @override
  String get onb5Body =>
      'Four stamps at one restaurant in a month unlock a 25% coupon.';

  @override
  String get phoneLabel => 'Mobile phone number';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String resendIn(int s) {
    return 'Resend in ${s}s';
  }

  @override
  String get nameLabel => 'Your name';

  @override
  String get emailLabel => 'Email (optional)';

  @override
  String get acceptTerms => 'I accept the Terms and Privacy Policy';

  @override
  String get createAccount => 'Create account';

  @override
  String get errWrongCode => 'The code is not correct.';

  @override
  String get errTooMany => 'Too many attempts. Try again later.';

  @override
  String get errNetwork => 'No connection. Check your internet.';

  @override
  String get errGeneric => 'Something went wrong.';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get todaysDiscounts => 'Today\'s discounts';

  @override
  String get nearYou => 'Near you';

  @override
  String get noRestaurants => 'No restaurants in this area yet';

  @override
  String get search => 'Search restaurants';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get sortDiscount => 'Highest discount';

  @override
  String get sortRated => 'Best rated';

  @override
  String get openToday => 'Discount today';

  @override
  String discountPercent(int p) {
    return '$p% off';
  }

  @override
  String get discountDays => 'Discount days';

  @override
  String get menu => 'Menu';

  @override
  String get ratings => 'Ratings';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get scanHere => 'Scan here';

  @override
  String yourStamps(int n) {
    return 'Your stamps: $n of 4';
  }

  @override
  String get days_0 => 'Sun';

  @override
  String get days_1 => 'Mon';

  @override
  String get days_2 => 'Tue';

  @override
  String get days_3 => 'Wed';

  @override
  String get days_4 => 'Thu';

  @override
  String get days_5 => 'Fri';

  @override
  String get days_6 => 'Sat';

  @override
  String wrongDay(String name, String days) {
    return '$name gives its discount on $days. Come back then.';
  }

  @override
  String get useMyCoupon => 'Use my coupon';

  @override
  String get errTooFar => 'You are not at a Tabetai restaurant.';

  @override
  String get errWeakGps =>
      'We can\'t confirm where you are. Move outdoors and retry.';

  @override
  String get errClosed => 'This restaurant is closed right now.';

  @override
  String get errAlreadyUsed =>
      'You already used your discount here today. Come back on your next discount day.';

  @override
  String get errQrExpired => 'This QR is out of date. Ask staff to refresh it.';

  @override
  String get errQrInvalid => 'This is not a Tabetai QR code.';

  @override
  String get errBillDuplicate => 'This bill photo was already used.';

  @override
  String get errSuspended => 'Scanning is paused for your account.';

  @override
  String get errSubscription => 'Subscribe to keep using Tabetai.';

  @override
  String get errMock => 'Mock locations are not allowed.';

  @override
  String get locTitle => 'Allow location';

  @override
  String get locBody =>
      'Tabetai uses your location only when you scan, to confirm you are at the restaurant.';

  @override
  String get locAllow => 'Allow location';

  @override
  String get checkLocation => 'Location';

  @override
  String get checkDay => 'Discount day';

  @override
  String get checkRestaurant => 'Restaurant';

  @override
  String get scanQrHint => 'Point the camera at the restaurant QR';

  @override
  String get takeBillPhoto => 'Take a photo of the bill';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get retake => 'Retake';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get billAmount => 'Bill amount';

  @override
  String get youSave => 'You save';

  @override
  String get youPay => 'You pay';

  @override
  String get billBefore => 'Bill';

  @override
  String get cancelVisitQ => 'Cancel this visit?';

  @override
  String get showCashier => 'Show to the cashier';

  @override
  String get holdToClose => 'Hold to close';

  @override
  String get closeWarning =>
      'Closing now may stop the cashier from seeing this.';

  @override
  String get stampEarned => 'Stamp collected!';

  @override
  String get couponUnlocked => 'Coupon unlocked!';

  @override
  String couponUnlockedBody(String name) {
    return '25% off at $name.';
  }

  @override
  String get stampsTitle => 'Stamps';

  @override
  String stampsLeft(int d) {
    return '$d days left this month';
  }

  @override
  String get noStamps => 'No stamps this month';

  @override
  String get findRestaurant => 'Find a restaurant';

  @override
  String get receipts => 'Receipts';

  @override
  String get noReceipts => 'No receipts yet';

  @override
  String get rate => 'Rate';

  @override
  String get rated => 'Rated';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusEdited => 'Edited';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get editHistory => 'Edit history';

  @override
  String get rateTitle => 'How was it?';

  @override
  String get rateComment => 'Comment (optional)';

  @override
  String get thanks => 'Thank you!';

  @override
  String get coupons => 'Coupons';

  @override
  String get available => 'Available';

  @override
  String get used => 'Used';

  @override
  String get expired => 'Expired';

  @override
  String validUntil(String d) {
    return 'Valid until $d';
  }

  @override
  String get useCoupon => 'Use coupon';

  @override
  String get noCoupons => 'No coupons here';

  @override
  String get couponRules =>
      'One use. Not combined with the daily discount. Earns no stamp.';

  @override
  String get badgesTitle => 'Badges & Discounts';

  @override
  String get savedThisMonth => 'Saved this month';

  @override
  String get savedTotal => 'Saved in total';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get subscription => 'Subscription';

  @override
  String get manage => 'Manage';

  @override
  String get restore => 'Restore purchases';

  @override
  String get visits => 'Visits';

  @override
  String get stamps => 'Stamps';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageJa => '日本語';

  @override
  String get languageEn => 'English';

  @override
  String get pushSettings => 'Notifications';

  @override
  String get prefs => 'Preferences';

  @override
  String get privacy => 'Privacy';

  @override
  String get downloadData => 'Download my data';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get about => 'About';

  @override
  String get signOut => 'Sign out';

  @override
  String get support => 'Support';

  @override
  String get faq => 'FAQ';

  @override
  String get terms => 'Terms';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get reportCategory => 'Category';

  @override
  String get reportWrongAmount => 'Wrong amount';

  @override
  String get reportRefused => 'Restaurant refused the discount';

  @override
  String get reportBill => 'Bill problem';

  @override
  String get reportOther => 'Other';

  @override
  String get reportText => 'Describe the problem';

  @override
  String reportSent(String ref) {
    return 'Report sent. Reference $ref';
  }

  @override
  String get paywallTitle => 'Eat more, pay less';

  @override
  String get paywallB1 => 'Discounts on your restaurant\'s chosen days';

  @override
  String get paywallB2 => 'Stamps and 25% coupons';

  @override
  String get paywallB3 => 'Receipts and ratings';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get bestValue => 'Best value';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get notNow => 'Not now';

  @override
  String get renewalText =>
      'Renews automatically. Cancel anytime in your store settings.';

  @override
  String get offline => 'You\'re offline';

  @override
  String get paused => 'Pause discounts';

  @override
  String minPurchase(String amount) {
    return 'Minimum $amount';
  }

  @override
  String minPurchaseLong(String amount) {
    return 'Minimum purchase $amount per visit, same on both discount days. Below it there is no discount and no stamp.';
  }

  @override
  String get belowMinTitle => 'Bill is below the minimum';

  @override
  String belowMinBody(String bill, String name, String min) {
    return 'We read your bill as $bill. $name needs at least $min to give the discount and a stamp.';
  }

  @override
  String get belowMinNote =>
      'No discount was applied and no stamp was added. This visit did not use up your discount for today.';

  @override
  String belowMinWarn(String min) {
    return 'Below the minimum of $min. No discount or stamp for this bill.';
  }

  @override
  String get belowMinRetake => 'The amount is wrong? Retake the photo';

  @override
  String get errBelowMin =>
      'The bill is below the restaurant\'s minimum purchase.';

  @override
  String get minPurchaseSetting => 'Minimum purchase';

  @override
  String get deleteWarn =>
      'Your account and personal data will be removed. This cannot be undone.';

  @override
  String get deleteSubNote =>
      'Deleting your account does not cancel your store subscription. Manage it in your App Store or Google Play settings.';

  @override
  String get deleteSendCode => 'Send SMS code';

  @override
  String get deleteEnterCode => 'Enter the 6-digit code we sent to confirm.';

  @override
  String get deleteConfirmBtn => 'Delete my account';

  @override
  String get avatarTitle => 'Choose an avatar';

  @override
  String get profileSaved => 'Saved';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get phoneReadOnly => 'Phone number cannot be changed';

  @override
  String get legalPending => 'This text will be published before launch.';

  @override
  String get faqQ1 => 'How does the discount work?';

  @override
  String get faqA1 =>
      'Each restaurant gives a fixed discount on 2 days of the week. Scan the restaurant QR, photograph your bill and show the result to the cashier.';

  @override
  String get faqQ2 => 'What is the minimum purchase?';

  @override
  String get faqA2 =>
      'Each restaurant sets a minimum of ¥500 or ¥1,000. Below it there is no discount and no stamp, and you can try again the same day.';

  @override
  String get faqQ3 => 'How do stamps and coupons work?';

  @override
  String get faqA3 =>
      'You get 1 stamp per discount visit. 4 stamps at one restaurant in a month give you a 25% coupon valid for 30 days.';

  @override
  String get faqQ4 => 'Can I use a photo from my gallery?';

  @override
  String get faqA4 => 'No. The bill must be photographed live with the camera.';

  @override
  String get faqQ5 => 'Why can I not scan?';

  @override
  String get faqA5 =>
      'You must be within 50 m of the restaurant, on one of its discount days, while it is open.';

  @override
  String get faqQ6 => 'How do I rate a visit?';

  @override
  String get faqA6 => 'Open the receipt and tap Rate within 14 days.';

  @override
  String get ownerTitle => 'Restaurant';

  @override
  String get ownerOverview => 'Overview';

  @override
  String get ownerMenu => 'Menu';

  @override
  String get ownerDiscount => 'Discount';

  @override
  String get ownerTx => 'Transactions';

  @override
  String get ownerReviews => 'Reviews';

  @override
  String get visitsToday => 'Visits today';

  @override
  String get discountGiven => 'Discount given';

  @override
  String get flaggedLabel => 'Flagged';

  @override
  String get visitsLatest => 'Visits (latest 200)';

  @override
  String get showQr => 'QR code & poster';

  @override
  String get qrTitle => 'Restaurant QR';

  @override
  String get qrHint =>
      'Your permanent QR code. Print the poster and display it at your counter.';

  @override
  String get addDish => 'Add dish';

  @override
  String get editDish => 'Edit dish';

  @override
  String get dishName => 'Dish name';

  @override
  String get dishPrice => 'Price (¥, optional)';

  @override
  String get dishHidden => 'Hidden';

  @override
  String get dishLimitTitle => 'Free plan limit reached';

  @override
  String get dishLimitBody =>
      'The free plan allows up to 6 dishes. Upgrade to Premium for unlimited dishes.';

  @override
  String get discountDaysLabel => 'Discount days (choose exactly 2)';

  @override
  String get percentLabel => 'Discount percentage';

  @override
  String get scheduleChange => 'Schedule change';

  @override
  String get pendingChangeLabel => 'Pending change';

  @override
  String get changeRule =>
      'A change is allowed once every 2 months and starts on the 1st of a month.';

  @override
  String get editAmount => 'Edit amount';

  @override
  String get cancelVisit => 'Cancel visit';

  @override
  String get newAmount => 'Correct bill total (¥)';

  @override
  String get reasonLabel => 'Reason (required)';

  @override
  String get actionDone => 'Done. The customer was notified.';

  @override
  String get noItems => 'Nothing here yet';

  @override
  String get ownerNoRestaurant => 'No restaurant found for this account.';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateBody => 'Please update Tabetai to keep using it.';

  @override
  String get forceUpdateBtn => 'Open store';

  @override
  String get offlineBanner => 'You\'re offline';

  @override
  String changeScheduled(String date) {
    return 'Change scheduled. It starts on $date.';
  }

  @override
  String get minPurchaseLabel => 'Minimum purchase (¥500 or ¥1,000)';

  @override
  String get statusLabel => 'Status';

  @override
  String errChangeTooSoon(String date) {
    return 'You can change the discount again on $date.';
  }

  @override
  String get addedDishFirst => 'Add your first dish';

  @override
  String get moreActions => 'More';

  @override
  String get errDailyLimit => 'You reached the limit of 3 discounts today.';

  @override
  String get errRateLimited => 'Too many attempts. Please try again later.';

  @override
  String get errVisitOpen =>
      'You already have a visit in progress. Finish or cancel it first.';

  @override
  String get errSelfScan =>
      'Restaurant owners cannot use discounts at their own restaurant.';

  @override
  String get errVisitExpired => 'This visit has expired. Please scan again.';

  @override
  String get errBillInvalid =>
      'We could not accept this photo. Please take a new photo of your bill.';

  @override
  String get errBillUnreadable =>
      'We could not read the bill. Please retake the photo.';

  @override
  String get errAmountInvalid => 'Enter a valid bill amount (¥300 or more).';

  @override
  String get errCouponInvalid => 'This coupon cannot be used here.';

  @override
  String get errRatingClosed => 'The rating period (14 days) has ended.';

  @override
  String get errAlreadyRated => 'You already rated this visit.';

  @override
  String get errReauth => 'Please confirm your phone number again.';

  @override
  String get ownerStart => 'I own a restaurant';

  @override
  String get regTitle => 'Register your restaurant';

  @override
  String get regIntro =>
      'Fill in the form. We review every restaurant before it appears in the app.';

  @override
  String get secInfo => 'Restaurant info';

  @override
  String get secLocation => 'Location';

  @override
  String get secHours => 'Opening hours';

  @override
  String get secDiscount => 'Discount';

  @override
  String get secPhotos => 'Photos';

  @override
  String get secLicense => 'Business license';

  @override
  String get nameJaLabel => 'Name (Japanese)';

  @override
  String get nameEnLabel => 'Name (English, optional)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get addressLabel => 'Address';

  @override
  String get phoneShopLabel => 'Restaurant phone (optional)';

  @override
  String get useMyLocation => 'Use my current location (be at the restaurant)';

  @override
  String get locationSet => 'Location saved';

  @override
  String get locationNeeded => 'Set the location first';

  @override
  String get radiusLabel => 'Scan radius (m)';

  @override
  String get closedDay => 'Closed';

  @override
  String get opensAt => 'Opens';

  @override
  String get closesAt => 'Closes';

  @override
  String get twoDaysNeeded => 'Choose exactly 2 discount days';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get coverPhoto => 'The first photo is the cover (up to 6)';

  @override
  String get licenseHint =>
      'Upload a photo of your business license. It is only seen by our team.';

  @override
  String get licenseNeeded => 'Add the license photo';

  @override
  String get licenseAdded => 'License photo added';

  @override
  String get submitApplication => 'Submit for review';

  @override
  String get applicationSent =>
      'Application sent. We will tell you when it is reviewed.';

  @override
  String get statusPending =>
      'Under review. Your restaurant is hidden until it is approved.';

  @override
  String get statusRejected => 'Needs changes';

  @override
  String get statusPaused => 'Discounts are paused';

  @override
  String get statusSuspended =>
      'Your restaurant is suspended. Contact support.';

  @override
  String get pauseDiscounts => 'Pause discounts';

  @override
  String get pauseHint =>
      'While paused, customers cannot scan (shown as closed).';

  @override
  String get restProfile => 'Restaurant profile';

  @override
  String get staffTitle => 'Staff & access';

  @override
  String get planTitle => 'Plan & billing';

  @override
  String get menuMore => 'Restaurant menu';

  @override
  String get inviteStaff => 'Invite staff';

  @override
  String get staffPhone => 'Phone number (+81...)';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleStaff => 'Staff (view only)';

  @override
  String get staffAdded => 'Staff added';

  @override
  String get staffInvited => 'Invite saved. It starts when they sign up.';

  @override
  String get staffRemove => 'Remove';

  @override
  String get staffNone => 'No staff yet (max 5)';

  @override
  String get staffLimit => 'You reached 5 staff.';

  @override
  String get planFree => 'Free';

  @override
  String get planPremium => 'Premium';

  @override
  String get planCurrent => 'Your plan';

  @override
  String get planFreeBody => 'Up to 6 dishes. No commission.';

  @override
  String get planPremiumBody =>
      'Unlimited dishes and extra analytics. Price to be announced.';

  @override
  String get planSoon => 'Premium is coming soon';

  @override
  String get replyReview => 'Reply';

  @override
  String get replyHint => 'Your reply (max 200 characters, once)';

  @override
  String get yourReply => 'Your reply';

  @override
  String get reportReview => 'Report';

  @override
  String get reportReviewHint => 'Why is this review abusive?';

  @override
  String get reportReviewSent => 'Report sent to our team.';

  @override
  String get errStaffLimit => 'You reached the limit of 5 staff.';

  @override
  String get errAlreadyReplied => 'You already replied to this review.';

  @override
  String get errAlreadyRegistered => 'This is already registered.';

  @override
  String get catSushi => 'Sushi';

  @override
  String get catRamen => 'Ramen';

  @override
  String get catIzakaya => 'Izakaya';

  @override
  String get catCafe => 'Cafe';

  @override
  String get catYakiniku => 'Yakiniku';

  @override
  String get catNoodles => 'Udon / Soba';

  @override
  String get catOther => 'Other';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInBody => 'Use the phone number of your account.';

  @override
  String get verifyPhoneTitle => 'Verify your phone';

  @override
  String get verifyPhoneBody =>
      'Thank you! Please verify your phone number to start using your discounts. One phone number can only be used for one account.';

  @override
  String get verifyPhoneBodyScan =>
      'To scan at a restaurant, verify your phone number first. One phone number can only be used for one account.';

  @override
  String get verifyPhoneRow => 'Verify phone number';

  @override
  String get existingAccountFound =>
      'We found your existing account and signed you in. Restoring your subscription…';

  @override
  String get errPhoneRequired => 'Verify your phone number to continue.';

  @override
  String get errPhoneInUse =>
      'This phone number already belongs to another account.';

  @override
  String get phoneVerified => 'Phone verified';

  @override
  String get deleteNoPhoneBody =>
      'Your account and personal data will be removed. This cannot be undone.';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get continueApple => 'Continue with Apple';

  @override
  String get orDivider => 'or';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInEmail => 'Sign in with email';

  @override
  String get signInPhoneTitle => 'Sign in with phone number';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent =>
      'If this email has an account, we sent a link to reset the password.';

  @override
  String get enterEmailFirst => 'Enter your email first.';

  @override
  String get errWrongLogin => 'Wrong email or password.';

  @override
  String get errAccountExistsOther =>
      'This email is already used with another sign-in method. Use that method.';

  @override
  String get signUpOr => 'Or create your account with your details';

  @override
  String get passwordHint =>
      'At least 6 characters. You will use it to sign in with your email.';

  @override
  String get errEmailInUse =>
      'This email already has an account. Use \"I already have an account\".';

  @override
  String get errWeakPassword =>
      'Choose a stronger password: at least 8 characters, a capital letter and a symbol.';

  @override
  String get emailRequired => 'Enter a valid email';

  @override
  String get verifyDeviceTitle => 'Confirm this phone';

  @override
  String verifyDeviceBody(String phone) {
    return 'For your security, we will send a code to your phone number $phone. This is needed once on every new phone.';
  }

  @override
  String get errDeviceNotTrusted =>
      'Confirm this phone with an SMS code first.';

  @override
  String get deviceConfirmed => 'This phone is confirmed';

  @override
  String get qrPrintBtn => 'Print';

  @override
  String get qrRegenerate => 'Create a new QR code';

  @override
  String get qrRegenerateWarn =>
      'The old printed QR code will stop working. Use this only if the code was copied or misused. Then print the new poster.';

  @override
  String get qrRegenerated => 'New QR code created. Print the new poster.';

  @override
  String get qrPrintTip =>
      'Print this and put it at your counter. Customers must be at your restaurant to use it.';

  @override
  String get tabNearby => 'Nearby';

  @override
  String get menuTitle => 'MENU';

  @override
  String get menuActivate => 'Activate Tabetai';

  @override
  String get menuActivateSub => 'Unlock discounts and stamps';

  @override
  String get menuPlan => 'Tabetai plan';

  @override
  String get menuPlanActive => 'Active';

  @override
  String get menuUpgrade => 'UPGRADE';

  @override
  String get menuActive => 'ACTIVE';

  @override
  String get menuHome => 'Home';

  @override
  String get menuStamps => 'My Stamps';

  @override
  String get menuReceipts => 'My Receipts';

  @override
  String get menuFavourites => 'My Favourites';

  @override
  String get menuReport => 'Monthly Report';

  @override
  String get menuNew => 'NEW';

  @override
  String get menuRate => 'Rate the App';

  @override
  String get menuShare => 'Share the App';

  @override
  String get menuSoon => 'Coming soon';

  @override
  String get homeMorning => 'GOOD MORNING';

  @override
  String get homeAfternoon => 'GOOD AFTERNOON';

  @override
  String get homeEvening => 'GOOD EVENING';

  @override
  String get homeToday => 'TODAY';

  @override
  String get homeTotalSaved => 'ALL TIME TOTAL SAVED';

  @override
  String get homeStampsProgress => 'STAMP CARDS IN PROGRESS';

  @override
  String get homeSeeAll => 'See all ›';

  @override
  String homeCouponsReady(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n coupons ready to use',
      one: '1 coupon ready to use',
    );
    return '$_temp0';
  }

  @override
  String get homeDiscountToday => 'DISCOUNT TODAY';

  @override
  String get homeNearest => 'NEAREST RESTAURANTS';

  @override
  String homeStampsAt(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stamps',
      one: '1 stamp',
    );
    return '$_temp0';
  }

  @override
  String errLoad(String code) {
    return 'Could not load this ($code). Try again.';
  }

  @override
  String get stampsHeader => 'MY STAMP CARDS';

  @override
  String get stampsRule =>
      '4 stamps at the same restaurant = 25% coupon, valid 30 days';

  @override
  String get stampsCounterCoupons => 'Coupons';

  @override
  String get stampsCounterProgress => 'In progress';

  @override
  String get stampsCounterRestaurants => 'Restaurants';

  @override
  String get stampsSearch => 'Search restaurants...';

  @override
  String get stampsAll => 'All';

  @override
  String get stampsCouponsReady => 'COUPONS READY 🎉';

  @override
  String get stampsInProgress => 'IN PROGRESS';

  @override
  String get stampsCouponTag => 'COUPON';

  @override
  String get stampsUnlocked => '🎉 25% coupon unlocked';

  @override
  String stampsMoreVisit(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more visits this month for a 25% coupon',
      one: '1 more visit this month for a 25% coupon',
    );
    return '$_temp0';
  }

  @override
  String get rstDiscountOnly => 'Discount today only';

  @override
  String get rstFilterByDay => 'FILTER BY DAY';

  @override
  String get rstAll => 'All Restaurants';

  @override
  String get rstOpenToday => 'Open today';

  @override
  String get rstOff => 'OFF';

  @override
  String get rstSearch => 'Search restaurants or cuisine';

  @override
  String rstTodayCount(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n restaurants with discount today',
      one: '1 restaurant with discount today',
    );
    return '$_temp0';
  }

  @override
  String detNext(Object day) {
    return 'Next: $day';
  }

  @override
  String get detGoThere => 'Go There';

  @override
  String get detRatings => 'Ratings & reviews';

  @override
  String get detVerified => 'Verified visits only';

  @override
  String detRatingsCount(Object n) {
    return '$n ratings';
  }

  @override
  String get detTodayBanner => 'Discount today!';

  @override
  String get detDiscountDays => 'DISCOUNT DAYS';

  @override
  String get nbDistance => 'Distance';

  @override
  String nbCount(Object n) {
    return 'Restaurants ($n)';
  }

  @override
  String nbKm(Object km) {
    return '$km km';
  }

  @override
  String get rcptTitle => 'My receipts';

  @override
  String get rcptSub =>
      'Every discount you applied. Show a receipt to the restaurant if the amount needs fixing.';

  @override
  String get rcptTotalSaved => 'TOTAL SAVED';

  @override
  String get rcptVisits => 'VISITS';

  @override
  String get rcptAll => 'All';

  @override
  String get rcptToRate => 'To rate';

  @override
  String get rcptPaid => 'YOU PAID';

  @override
  String get rcptSavedLine => 'saved';

  @override
  String get rcptBillTotal => 'Bill total';

  @override
  String get rcptDiscount => 'Discount';

  @override
  String get rcptYourRating => 'YOUR RATING';

  @override
  String get notifSub => 'You also get these as push notifications.';

  @override
  String get cpnTitle => 'My coupons';

  @override
  String get cpnSub => 'Earned with 4 stamps at the same restaurant.';

  @override
  String get cpnReady => 'READY TO USE';

  @override
  String get cpnNext => 'NEXT TO EXPIRE';

  @override
  String cpnDaysLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String cpnIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'in $_temp0';
  }

  @override
  String get cpnOff => 'OFF';

  @override
  String get cpnWholeBill => 'off your whole bill';

  @override
  String get cpnHow => 'How to use it';

  @override
  String get cpnStep1 => 'Scan the QR code';

  @override
  String get cpnStep2 => 'Take a photo of your bill';

  @override
  String get cpnStep3 => 'Check the total';

  @override
  String get cpnStep4 => 'Show the screen and pay';

  @override
  String get cpnNoStamp => 'No new stamp with this coupon';

  @override
  String get bdgCurrent => 'CURRENT BADGE';

  @override
  String bdgSaved(Object amount) {
    return '$amount saved';
  }

  @override
  String get bdgNext => 'NEXT BADGE';

  @override
  String bdgToGo(Object amount) {
    return '$amount to go';
  }

  @override
  String get bdgAll => 'ALL 10 BADGES';

  @override
  String get bdgEarned => 'earned';

  @override
  String get bdgLocked => 'locked';

  @override
  String get bdgTag => 'CURRENT';

  @override
  String get mrTitle => 'Monthly Report';

  @override
  String get mrSub => 'Your discount history';

  @override
  String get mrExport => 'Export';

  @override
  String get mrSavedMonth => 'SAVED THIS MONTH';

  @override
  String get mrVisits => 'VISITS';

  @override
  String get mrDiscount => 'discount';

  @override
  String get prfCouponsUsed => 'COUPONS USED';

  @override
  String get prfStampsTotal => 'STAMPS TOTAL';

  @override
  String get prfRestaurants => 'RESTAURANTS';

  @override
  String get prfTotalSaved => 'TOTAL SAVED';

  @override
  String get prfNextBadge => 'NEXT BADGE';

  @override
  String get stNotifications => 'NOTIFICATIONS';

  @override
  String get stDiscountAlerts => 'Discount day alerts';

  @override
  String get stDiscountAlertsSub =>
      'When a favourite restaurant has a discount today';

  @override
  String get stCouponRem => 'Coupon reminders';

  @override
  String get stCouponRemSub => 'Before a coupon expires';

  @override
  String get stVisitsSub => 'Receipts and ratings';

  @override
  String get stPrefs => 'PREFERENCES';

  @override
  String get stPrivacy => 'PRIVACY';

  @override
  String get stAccount => 'ACCOUNT';

  @override
  String get stSupport => 'SUPPORT';

  @override
  String get stLegal => 'LEGAL';

  @override
  String get pwKicker => 'ACTIVATE TABETAI';

  @override
  String get pwHeadline => 'Eat more, pay less';

  @override
  String get pwSub =>
      'Sign-up is free. Activate before you go out to use discounts, stamps and coupons.';

  @override
  String get pwExample =>
      'Example: a ¥3,200 bill at 25% off saves ¥800. One meal can pay for the month.';

  @override
  String get pwB1T => 'Daily discounts at partner restaurants';

  @override
  String get pwB1 =>
      '15% to 25% off on each restaurant\'s discount days. Check the days before you go.';

  @override
  String get pwB2T => 'Stamps and 25% coupons';

  @override
  String get pwB2 =>
      'Every real visit earns a stamp. Four stamps at one restaurant give a 25% coupon valid for 30 days.';

  @override
  String get pwB3T => 'Badges and monthly report';

  @override
  String get pwB3 =>
      'Track what you save, unlock badges and export your monthly savings report.';

  @override
  String get pwB4T => 'Honest ratings';

  @override
  String get pwB4 =>
      'Rate only the places you really visited, so every review can be trusted.';

  @override
  String get wlTitle => 'How will you use Tabetai?';

  @override
  String get wlSub => 'Choose one to get started.';

  @override
  String get wlEat => 'I want to eat';

  @override
  String get wlEatSub =>
      'Find restaurants with daily discounts, collect stamps and earn coupons.';

  @override
  String get wlRest => 'I am a restaurant';

  @override
  String get wlRestSub =>
      'Join Tabetai and bring in new regulars. Free, no commission.';

  @override
  String get wlTagline => 'eat more, pay less';

  @override
  String get wlHave => 'Already have an account?';

  @override
  String get wlLogin => 'Log in';

  @override
  String get wlAgree => 'By continuing you agree to our';

  @override
  String get wlAnd => 'and';

  @override
  String stepOf(int n, int total) {
    return 'STEP $n OF $total';
  }

  @override
  String get stepTastes => 'TASTES';

  @override
  String get stepLocation => 'LOCATION';

  @override
  String get stepAlerts => 'ALERTS';

  @override
  String get stepHow => 'HOW IT WORKS';

  @override
  String get tastesTitle => 'What do you love to eat?';

  @override
  String get tastesSub =>
      'Pick a few and we show those restaurants first. You can change this later.';

  @override
  String continueN(int n) {
    return 'Continue ($n)';
  }

  @override
  String get locTitle2 => 'Where are you eating?';

  @override
  String get locSub =>
      'We use your location to show restaurants and discounts near you.';

  @override
  String get locUse => 'Use my current location';

  @override
  String get locSearch => 'Search a city or prefecture';

  @override
  String locContinue(String city) {
    return 'Continue with $city';
  }

  @override
  String get alertsTitle => 'Never miss a discount';

  @override
  String get alertsSub =>
      'Get a push notification and an in-app message for the things you care about.';

  @override
  String get alertsOn => 'Turn on notifications';

  @override
  String get alertsLater => 'Maybe later';

  @override
  String get how1 => 'Scan the restaurant QR';

  @override
  String get how1b =>
      'Scan the Tabetai QR code at the restaurant. Only guests who are at the restaurant can use a discount.';

  @override
  String get how2 => 'Photograph your bill';

  @override
  String get how2b =>
      'Take a live photo of the bill (no gallery photos). We read the total for you and you confirm it.';

  @override
  String get how3 => 'Pay less, collect stamps';

  @override
  String get how3b =>
      'The discount applies right away. Four stamps at one restaurant earn a 25% coupon, and your savings unlock badges.';

  @override
  String welcomeToast(String name) {
    return 'Welcome to Tabetai, $name!';
  }

  @override
  String get stepAccount => 'ACCOUNT';

  @override
  String get rdDashboard => 'Restaurant dashboard';

  @override
  String get rdFree => 'Free plan';

  @override
  String get rdPremium => 'Premium';

  @override
  String rdAttention(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions need attention',
      one: '1 transaction needs attention',
    );
    return '$_temp0';
  }

  @override
  String get rdAttentionSub => 'Check them and fix anything that is wrong';

  @override
  String get rdToday => 'Today';

  @override
  String get rd7 => '7 days';

  @override
  String get rd30 => '30 days';

  @override
  String get rdCustomers => 'Tabetai customers';

  @override
  String get rdRevenue => 'Revenue via Tabetai';

  @override
  String get rdAfterDisc => 'After discounts';

  @override
  String get rdDiscGiven => 'Discount given';

  @override
  String get rdCostOffer => 'Cost of the offer';

  @override
  String get rdAvgBill => 'Average bill';

  @override
  String get rdPerCustomer => 'Per customer';

  @override
  String get rdVisitsPerDay => 'Visits per day';

  @override
  String rdVisitsN(int n) {
    return '$n visits';
  }

  @override
  String get rdDiscDay => 'Discount day';

  @override
  String get rdOtherDay => 'Other day';

  @override
  String get rdStampsCoupons => 'Stamps & coupons';

  @override
  String get rdCouponsUsed => 'Coupons used';

  @override
  String get rdVisitsCol => 'Visits';

  @override
  String get rdLogout => 'Log out';

  @override
  String get rdFooter => 'Tabetai for Restaurants · v1.0.0';

  @override
  String get rdProfile => 'Restaurant profile';

  @override
  String get rdQr => 'Restaurant QR code';

  @override
  String get rdStaff => 'Staff & access';

  @override
  String get rdPlan => 'Plan & billing';

  @override
  String get rdHelp => 'Help center';

  @override
  String get rdContact => 'Contact us / Report a problem';

  @override
  String get txTitle => 'Transactions';

  @override
  String get txSub =>
      'Every visit paid with Tabetai. Tap one to fix something that is wrong.';

  @override
  String get txAll => 'All';

  @override
  String txToCheck(String n) {
    return 'To check ($n)';
  }

  @override
  String get txFixed => 'Fixed';

  @override
  String get txVerified => 'Verified';

  @override
  String get txReview => 'Needs review';

  @override
  String get raHeadline => 'More guests on your quiet days. Zero commission.';

  @override
  String get raChip1 => '0 yen to join';

  @override
  String get raChip2 => '0% commission';

  @override
  String get raChip3 => '2 discount days';

  @override
  String get stAppReceived => 'Application received';

  @override
  String get stAppSub =>
      'We review every restaurant before it appears in the app. This takes 1-3 business days.';

  @override
  String get stStep1 => 'Application sent';

  @override
  String get stStep2 => 'Under review';

  @override
  String get stStep3 => 'Approved';

  @override
  String get stStep4 => 'Go live';

  @override
  String get stNeedsChanges => 'Needs changes';

  @override
  String mnDishesUsed(int n, int max) {
    return '$n of $max dishes';
  }

  @override
  String get mnGetPremium => 'Get Premium: unlimited dishes';

  @override
  String get dcCurrent => 'CURRENT DISCOUNT';

  @override
  String get rvAverage => 'Average rating';

  @override
  String rvCount(int n) {
    return '$n reviews';
  }

  @override
  String get txDetail => 'Transaction';

  @override
  String get txPaid => 'CUSTOMER PAID';

  @override
  String get txBill => 'Bill';

  @override
  String get txDiscount => 'Discount';

  @override
  String get txStamp => 'Stamp';

  @override
  String get txHistory => 'History';

  @override
  String get txCorrect => 'The amount is correct';

  @override
  String get mrTitle2 => 'Monthly report';

  @override
  String get mrOwnerSub => 'How Tabetai worked for you this month';

  @override
  String get mrNewCustomers => 'Visits';

  @override
  String get mrDiscountMonth => 'Discount this month';

  @override
  String get mrCancelled => 'Cancelled';

  @override
  String get mrCorrected => 'Corrected';

  @override
  String get favTitle => 'My Favourites';

  @override
  String get favEmpty => 'No favourites yet';

  @override
  String get favEmptySub => 'Tap the heart on a restaurant to save it here.';

  @override
  String get myLocation => 'My location';

  @override
  String get rateAppTitle => 'Enjoying Tabetai?';

  @override
  String get rateAppSub => 'Tap a star to rate your experience.';

  @override
  String get rateAppSend => 'Rate on the store';

  @override
  String get rateAppLater => 'Not now';

  @override
  String regStepOf(int n) {
    return 'Step $n of 7';
  }

  @override
  String get regNext => 'Continue';

  @override
  String get stAccount7 => 'Account';

  @override
  String get stRestaurant7 => 'Restaurant';

  @override
  String get stLocation7 => 'Location';

  @override
  String get stHoursDisc7 => 'Hours and discount';

  @override
  String get stPhotos7 => 'Photos';

  @override
  String get stOwnership7 => 'Ownership';

  @override
  String get stReview7 => 'Review and submit';

  @override
  String get regAccountSub => 'You apply with this account.';

  @override
  String get ownershipHint =>
      'Upload a photo of your business licence or proof that you run this restaurant.';

  @override
  String get ownershipConfirm =>
      'I am the owner or an authorised representative.';

  @override
  String get agreeAll =>
      'Everything is accurate, and I accept the Terms, the Privacy Policy and the Partner agreement, including honouring the discount.';

  @override
  String get agreeNeeded => 'Please accept the agreement.';

  @override
  String get ownershipNeeded =>
      'Please confirm you are the owner or representative.';

  @override
  String get editLink => 'Edit';

  @override
  String get roleLabel => 'Your role';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleRep => 'Authorised representative';

  @override
  String get bizNameLabel => 'Registered business name';

  @override
  String get bizNameNeeded => 'Business name is required.';

  @override
  String get corpLabel => 'Corporate number (13 digits, optional)';

  @override
  String get corpInvalid => 'The corporate number must have 13 digits.';

  @override
  String get adminTitle => 'Applications';

  @override
  String get adminNone => 'No applications waiting.';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminReason => 'Reason (the owner sees it)';

  @override
  String get adminNoLicense => 'No licence photo uploaded.';

  @override
  String get partnerTitle => 'Partner agreement';

  @override
  String get partnerBody =>
      '1. Who this is between\nThese terms are between Tabetai and the restaurant that applies.\n\n2. The discount\nThe restaurant offers the discount it chose in the application (the percentage, the two days of the week, and the minimum purchase) to every Tabetai customer who shows a verified visit on those days. The restaurant may not refuse, reduce or add conditions to the discount.\n\n3. Changes to the discount\nThe discount can be changed through the app. A change starts on the 1st of the next month and can be made once every 2 months.\n\n4. Accurate information\nThe restaurant confirms that the information, photos and ownership documents it sends are true, and that it is the owner or an authorised representative.\n\n5. Fees\nJoining is free. Tabetai takes no commission on sales. Optional paid plans, if offered, are shown in the app before you choose them.\n\n6. Checks and corrections\nCustomer bills are read automatically. The restaurant reviews flagged transactions and may correct an amount or cancel a transaction in the app, with a reason.\n\n7. Suspension\nTabetai may hide or suspend a restaurant that gives wrong information, refuses the discount, or treats customers unfairly.\n\n8. Leaving\nThe restaurant can stop taking part at any time by contacting support. Discounts already earned by customers must still be honoured.';

  @override
  String get partnerDraftNote =>
      'Draft text. The final legal text is added before launch.';

  @override
  String get draftSave => 'Save and finish later';

  @override
  String get draftSaved => 'Draft saved. Your application is waiting for you.';

  @override
  String get resumeApplication => 'Continue application';

  @override
  String get planBenefit1 => 'No commission on your sales';

  @override
  String get planBenefit2 => 'Unlimited dishes';

  @override
  String get planBenefit3 => 'Extra analytics';

  @override
  String planItemsIncluded(int n) {
    return '$n menu items included';
  }

  @override
  String planItemsUsed(int used, int max) {
    return '$used of $max items used';
  }

  @override
  String get planGetUnlimited => 'Get unlimited items';

  @override
  String get planActive => 'Active';

  @override
  String planPremiumNoLimit(int n) {
    return '$n dishes · no limit';
  }

  @override
  String get planYourMenu => 'Your menu';

  @override
  String get planManageMenu => 'Manage menu';

  @override
  String get planCurrentPlan => 'Current plan';

  @override
  String get rdStampsGiven => 'Stamps given';

  @override
  String get planBuyTitle => 'Get unlimited dishes';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planUpgrade => 'Upgrade';

  @override
  String get planRestore => 'Restore purchase';

  @override
  String get planStoreOff =>
      'The store is not available right now. Try again later.';

  @override
  String get planManageBilling => 'Manage billing';

  @override
  String get planRenews => 'Renews on';

  @override
  String get planPlanLabel => 'Plan';

  @override
  String get planPending =>
      'Payment received. Your Premium will appear in a moment.';

  @override
  String get bk1 => 'EAT OUT FOR LESS';

  @override
  String get bh1 => 'Up to **25% off** your bill, every visit';

  @override
  String get bp1 =>
      'Real discounts at real restaurants near you. See exactly what you save before you go.';

  @override
  String get bk2 => 'KNOW BEFORE YOU GO';

  @override
  String get bh2 => 'Discounts on the **days that fit you**';

  @override
  String get bp2 =>
      'Every restaurant picks its discount days. Check today, plan ahead, and never overpay by accident.';

  @override
  String get bk3 => 'LOYALTY THAT PAYS';

  @override
  String get bh3 => 'Collect 4 stamps. Get a **25% coupon**';

  @override
  String get bp3 =>
      'Every visit earns a stamp. Four at one restaurant unlock a coupon you can use any day.';

  @override
  String get bk4 => 'SIMPLE AS 1-2-3';

  @override
  String get bh4 => 'Scan. Snap. **Save.**';

  @override
  String get bp4 =>
      'No codes to type, no apps to juggle. It takes just seconds.';

  @override
  String get bk5 => 'WATCH IT ADD UP';

  @override
  String get bh5 => 'See your **savings grow**';

  @override
  String get bp5 =>
      'Track what you save every month and unlock badges along the way. Create your free account and start with your next meal.';

  @override
  String get bCreate => 'Create free account';

  @override
  String get bHaveAcct => 'Already have an account?';

  @override
  String get bLogIn => 'Log in';

  @override
  String get bFine => 'Free to sign up · Takes about a minute';

  @override
  String get rk1 => 'MORE GUESTS';

  @override
  String get rh1 => 'Fill your **quiet days**';

  @override
  String get rp1 =>
      'Pick 2 weekdays and set a discount for each. Guests come when you need them most.';

  @override
  String get rk2 => 'NO RISK';

  @override
  String get rh2 => 'Free to join. **Zero commission.**';

  @override
  String get rp2 =>
      'No fees per customer and no fee per order. You keep every yen of every sale.';

  @override
  String get rk3 => 'LOYALTY BUILT IN';

  @override
  String get rh3 => 'Turn first visits into **regulars**';

  @override
  String get rp3 =>
      'Stamp cards and 25% coupons give guests a reason to come back to you.';

  @override
  String get rk4 => 'REAL CUSTOMERS ONLY';

  @override
  String get rh4 => 'Every discount is **verified**';

  @override
  String get rp4 =>
      'Guests scan your QR and photograph the bill live. No fake visits, no disputes.';

  @override
  String get rk5 => 'YOU STAY IN CONTROL';

  @override
  String get rh5 => 'One simple **dashboard**';

  @override
  String get rp5 =>
      'Track visits, sales and reviews, correct any amount and export a monthly report. Applying takes about 5 minutes.';

  @override
  String get rApply => 'Apply now, it is free';

  @override
  String get rHaveAcct => 'Already a partner?';

  @override
  String get rFine => 'Free · No card needed · About 5 minutes';

  @override
  String get stNewNearby => 'New restaurants nearby';

  @override
  String get stNewNearbySub => 'When a new partner opens in your area';

  @override
  String get stMonthly => 'Monthly savings report';

  @override
  String get stMonthlySub => 'Email summary of what you saved';

  @override
  String get stUnits => 'Distance units';

  @override
  String get stUseGps => 'Use GPS location';

  @override
  String get stUseGpsSub => 'Used only to show nearby restaurants';

  @override
  String get stPersonal => 'Personalised offers';

  @override
  String get stPersonalSub => 'Suggest restaurants based on your visits';

  @override
  String get stDeleteSub =>
      'Permanently removes your stamps, coupons and badges';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get logOut => 'Log out';

  @override
  String get rateAppSelect => 'Select a rating';

  @override
  String get rateAppThanks => 'Thank you!';

  @override
  String get allCategories => 'All categories';

  @override
  String get nbTitle => 'Restaurants';

  @override
  String get nbLegendDiscount => 'Discount today';

  @override
  String get nbLegendNone => 'No discount';

  @override
  String get nbLegendYou => 'You';

  @override
  String get dishDescription => 'Description (optional)';

  @override
  String get menuMain => 'Main';

  @override
  String get menuStarter => 'Starter';

  @override
  String get menuDessert => 'Dessert';

  @override
  String get menuDrinks => 'Drinks';

  @override
  String get noDishes => 'No dishes yet';

  @override
  String get tagGreatFood => 'Great food';

  @override
  String get tagGoodValue => 'Good value';

  @override
  String get tagFriendlyStaff => 'Friendly staff';

  @override
  String get tagFastService => 'Fast service';

  @override
  String get tagDiscountEasy => 'Discount honoured easily';

  @override
  String get agoToday => 'Today';

  @override
  String agoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String agoWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String agoMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get rateStood => 'WHAT STOOD OUT? (OPTIONAL)';

  @override
  String get detVerifiedVisit => 'Verified visit';

  @override
  String get reviewYou => 'You';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get scanQrTitle => 'Scan the restaurant QR';

  @override
  String get scanQrSub => 'Scan the Tabetai QR code at the restaurant.';

  @override
  String get scanFoundTitle => 'You\'re at';

  @override
  String get scanOffToday => 'off your bill today.';

  @override
  String get scanTakeBillHint => 'Take a photo of your bill to apply it.';

  @override
  String get scanTakeBill => 'Take a photo of the bill';

  @override
  String get billTitle => 'Photo of your bill';

  @override
  String get billHint =>
      'Lay the bill flat. Make sure the date and the total are visible.';

  @override
  String get billLive =>
      'Live camera only. Photos from the gallery are not accepted.';

  @override
  String get readingTitle => 'Reading your bill...';

  @override
  String get readingSub => 'Looking for the date and the total amount.';

  @override
  String get chkTitle => 'Check the details';

  @override
  String get chkPhoto => 'Photo attached';

  @override
  String get chkPhotoHint =>
      'Check the date and total against your bill. Tap to edit.';

  @override
  String get retakePhoto => 'Retake photo';

  @override
  String get chkTotal => 'TOTAL AMOUNT ON THE BILL';

  @override
  String get chkDate => 'DATE ON THE BILL';

  @override
  String confirmApply(int pct) {
    return 'Confirm and apply $pct% discount';
  }

  @override
  String get scanNoBill => 'I don\'t have a bill';

  @override
  String get billNoBillBtn => 'No bill';

  @override
  String get nbTitle2 => 'No bill? That\'s fine';

  @override
  String get nbSub1 =>
      'Ask the staff for the total and type it here. This visit will be marked ';

  @override
  String get nbSub2 => 'Needs review';

  @override
  String get nbSub3 => ' until the restaurant checks it.';

  @override
  String get nbConfirm =>
      'I confirm that the date and amount are correct. I understand the restaurant may check them.';

  @override
  String get cashPaid => 'pay the new amount';

  @override
  String cashApplied(int pct) {
    return '$pct% discount applied · pay the new amount';
  }

  @override
  String get cashDate => 'DATE';

  @override
  String get cashPay => 'PAY';

  @override
  String get cashSave => 'you save';

  @override
  String get cashReceipt => 'Receipt';

  @override
  String get cashAi => 'Bill read by AI';

  @override
  String get cashNoBill => 'No bill provided';

  @override
  String get cashVerified => 'Verified';

  @override
  String get cashReview => 'Needs review';

  @override
  String get cashValid => 'Valid for';

  @override
  String get cashNote => 'Close only after the cashier has seen this screen';

  @override
  String get unrTitle => 'We couldn\'t read the bill';

  @override
  String get unrWhen => 'This can happen when:';

  @override
  String get unrB1 => 'the photo is blurry or too dark';

  @override
  String get unrB2 => 'the date or total is cut off';

  @override
  String get unrB3 => 'the bill is crumpled or handwritten';

  @override
  String get unrBody =>
      'Try again with better light, or enter the date and total yourself. We will ask you to confirm them, and the restaurant can check them later.';

  @override
  String get unrManual => 'Enter details manually';

  @override
  String get rcptHow => 'How it was entered';

  @override
  String get rcptAi => 'Bill read by AI';

  @override
  String get rcptManual => 'Entered manually';

  @override
  String get rcptNoBill => 'No bill (needs review)';

  @override
  String get rcptNumber => 'Receipt number';

  @override
  String get rcptVerified => 'Verified';

  @override
  String get rcptBillPhoto => 'BILL PHOTO';

  @override
  String rcptRateNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left to rate.',
      one: '1 day left to rate.',
      zero: 'Last day to rate.',
    );
    return '$_temp0';
  }

  @override
  String rcptHowWas(String name) {
    return 'How was $name?';
  }

  @override
  String cpnUntil(String date) {
    return 'until $date';
  }

  @override
  String get cpnRedeemed => 'Redeemed';

  @override
  String get rcptReportBtn => 'Report a problem or ask for a correction';

  @override
  String get cpnOffWhole => 'off your whole bill';

  @override
  String get cpnS1t => 'Scan the QR code';

  @override
  String get cpnS1d => 'Scan the restaurant QR code.';

  @override
  String get cpnS2t => 'Take a photo of your bill';

  @override
  String get cpnS2d =>
      'Taken live with the camera. No bill? You can enter the total yourself.';

  @override
  String get cpnS3t => 'Check the total';

  @override
  String cpnS3d(int pct) {
    return 'The $pct% is taken off automatically.';
  }

  @override
  String get cpnS4t => 'Show the screen and pay';

  @override
  String get cpnS4d => 'Pay the new amount shown on your phone.';

  @override
  String get cpnKnow => 'Good to know';

  @override
  String get cpnNoStampT => 'No new stamp with this coupon';

  @override
  String cpnNoStampD(String name) {
    return 'Using it does not add a stamp to your card at $name.';
  }

  @override
  String get cpnNoComboT => 'Cannot be combined with the daily discount';

  @override
  String cpnNoComboD(String name, int pct) {
    return '$name already gives $pct% off on these days. You can use this coupon on any day, but not together with that discount.';
  }

  @override
  String get cpnDaysLbl => 'Discount days:';

  @override
  String get cpnOnce => 'One use per coupon.';

  @override
  String cpnOnlyAt(String name) {
    return 'Valid only at $name.';
  }

  @override
  String get cpnCheck => 'The restaurant can check your receipt.';

  @override
  String get useCouponNow => 'Use coupon now';

  @override
  String scanQrCouponSub(String name) {
    return 'Scan the Tabetai QR code at $name to use your coupon.';
  }

  @override
  String confirmApplyCoupon(int pct) {
    return 'Confirm and apply $pct% coupon';
  }

  @override
  String cashCouponApplied(int pct) {
    return '$pct% coupon applied · pay the new amount';
  }

  @override
  String get prfPhotoTitle => 'Profile photo';

  @override
  String get prfTakePhoto => 'Take a photo';

  @override
  String get prfTakePhotoSub => 'Use the camera';

  @override
  String get prfChoosePhoto => 'Choose from library';

  @override
  String get prfChoosePhotoSub => 'Upload an image';

  @override
  String get prfRemovePhoto => 'Remove photo';

  @override
  String get prfFooter => 'Tabetai v1.0';

  @override
  String get rateVisitTitle => 'Rate your visit';

  @override
  String get rateDiscountQ => 'WAS THE DISCOUNT APPLIED WITHOUT PROBLEMS?';

  @override
  String get rateYes => 'Yes';

  @override
  String get rateNoProblem => 'No, there was a problem';

  @override
  String get rateNotNow => 'Not now';

  @override
  String get rateSend => 'Send rating';

  @override
  String get rateCommentShort => 'Add a short comment (optional)';

  @override
  String get fixTitle => 'What needs fixing?';

  @override
  String fixSub(String name) {
    return 'We send this receipt and your note to $name.';
  }

  @override
  String get fixAmount => 'Wrong amount';

  @override
  String get fixDate => 'Wrong date';

  @override
  String get fixDiscount => 'Wrong discount';

  @override
  String get fixOther => 'Something else';

  @override
  String get fixNote => 'Add a note (optional), e.g. the bill says ¥2,400';

  @override
  String get fixSend => 'Send request';

  @override
  String get rcptNoBillNote =>
      'This was entered without a bill photo. The restaurant can check it and correct it if needed.';

  @override
  String get pwKickerGate => 'ACTIVATE TO CONTINUE';

  @override
  String pwSubGate(int n) {
    return 'You have explored $n restaurants. Activate Tabetai to keep using discounts, stamps and coupons.';
  }

  @override
  String get pwAnnual => 'Annual';

  @override
  String get pwPerYear => '/year';

  @override
  String get pwPerMonth => '/month';

  @override
  String pwAboutMonth(int pct, String price) {
    return 'About $price a month · save $pct%';
  }

  @override
  String get pwCancelAny => 'Cancel any time';

  @override
  String get pwActivateAnnual => 'Activate annual plan';

  @override
  String get pwActivateMonthly => 'Activate monthly plan';

  @override
  String get pwRenews =>
      'Renews automatically. Cancel any time in your store settings.';

  @override
  String get fltTitle => 'Filters';

  @override
  String get fltFood => 'TYPE OF FOOD · PICK SEVERAL';

  @override
  String get fltDistance => 'DISTANCE';

  @override
  String get fltRating => 'RATING';

  @override
  String get fltMinDisc => 'MINIMUM DISCOUNT';

  @override
  String get fltSort => 'SORT BY';

  @override
  String fltUnder(int km) {
    return 'Under $km km';
  }

  @override
  String fltShow(int n) {
    return 'Show $n restaurants';
  }

  @override
  String get sortRecommended => 'Recommended';

  @override
  String get sortTop => 'Top rated';

  @override
  String get fltFilter => 'Filter';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSub => 'Log in to see your stamps, coupons and savings.';

  @override
  String get loginOrEmail => 'or with email';

  @override
  String get loginIdLabel => 'Email or phone number';

  @override
  String get loginIdHint => 'you@email.com or 090 1234 5678';

  @override
  String get loginPassHint => 'Your password';

  @override
  String get pwShow => 'Show';

  @override
  String get pwHide => 'Hide';

  @override
  String get loginNew => 'New to Tabetai?';

  @override
  String get loginCreate => 'Create an account';

  @override
  String get errLoginId => 'Enter a valid email or mobile number';

  @override
  String get errLoginPass => 'Enter your password';

  @override
  String get socGoogle => 'Google';

  @override
  String get socApple => 'Apple';

  @override
  String get suSub =>
      'It takes a minute. Then start saving at your first restaurant.';

  @override
  String get suName => 'Your name';

  @override
  String get suEmail => 'Email';

  @override
  String get suPass => 'Password';

  @override
  String get suPassHint => '8+ characters, a capital and a symbol';

  @override
  String get errName => 'Enter your name';

  @override
  String get errEmail => 'Enter a valid email address';

  @override
  String get errPass =>
      'Use at least 8 characters, with a capital letter and a symbol';

  @override
  String get errTerms => 'Please accept the Terms of use and Privacy policy';

  @override
  String get suAgree =>
      'I agree to the **Terms of use** and have read the **Privacy policy**';

  @override
  String get suTips => 'Send me discount tips and offers (optional)';

  @override
  String get locGps => 'GPS';

  @override
  String get locOr => 'OR SEARCH A CITY OR PREFECTURE';

  @override
  String get locSearchEg => 'e.g. Akita, Kyoto, Hokkaido';

  @override
  String get alDiscSub => 'When a restaurant you like has a discount today';

  @override
  String get alCouponSub => 'When a coupon is ready or about to expire';

  @override
  String get alRate => 'Rate your visit';

  @override
  String get alRateSub => 'A reminder after each visit, so ratings stay honest';

  @override
  String get alNote => 'You can change these any time in Settings.';

  @override
  String get legalTermsTitle => 'Terms of use';

  @override
  String get legalPrivacyTitle => 'Privacy policy';

  @override
  String get legalUpdated => 'Last updated November 1, 2026';

  @override
  String get tu1h => 'Using Tabetai';

  @override
  String get tu1b =>
      'You need an account to collect stamps, coupons and badges. Keep your login private and give us accurate details.';

  @override
  String get tu2h => 'Discounts and stamps';

  @override
  String get tu2b =>
      'Discounts apply only after you scan the restaurant QR code and photograph your bill with the live camera. Each real visit earns one stamp. Four stamps at one restaurant earn a 25% coupon, valid for 30 days.';

  @override
  String get tu3h => 'Fair use';

  @override
  String get tu3b =>
      'Fake bills, edited photos or copied codes are not allowed. We may remove a discount or suspend an account after a review.';

  @override
  String get tu4h => 'Corrections';

  @override
  String get tu4b =>
      'If an amount is wrong, ask the restaurant to fix it from your receipt. Receipts that need a review are marked clearly.';

  @override
  String get tu5h => 'Ratings';

  @override
  String get tu5b =>
      'Only customers with a real receipt can rate a restaurant, once per visit, within 14 days.';

  @override
  String get tu6h => 'Ending your account';

  @override
  String get tu6b =>
      'You can delete your account any time in Settings. Your stamps, coupons and badges are then removed.';

  @override
  String get pp1h => 'What we collect';

  @override
  String get pp1b =>
      'Your name and email, the visits and bills you submit, your ratings and, if you allow it, your location.';

  @override
  String get pp2h => 'How we use it';

  @override
  String get pp2b =>
      'To apply discounts, count stamps, show restaurants near you and send the alerts you turn on.';

  @override
  String get pp3h => 'What restaurants see';

  @override
  String get pp3b =>
      'A restaurant sees your first name and the details of your visit to that restaurant. Nothing else.';

  @override
  String get pp4h => 'Your location';

  @override
  String get pp4b =>
      'Used only to show nearby restaurants. You can switch it off any time.';

  @override
  String get pp5h => 'Your choices';

  @override
  String get pp5b =>
      'You can change alerts, delete your data or close your account from Settings.';

  @override
  String get dc2Sub =>
      'Choose 2 days a week, each with its own discount. You can change them every 2 months, and changes always start on the 1st of a month.';

  @override
  String get dc2Current => 'Current discount';

  @override
  String dc2Since(String date) {
    return 'Active since $date';
  }

  @override
  String get dc2NextTitle => 'Next change';

  @override
  String dc2NextMsg(String date, String when, String last) {
    return 'A change can start on **$date**, $when. You can schedule it until **$last**.';
  }

  @override
  String get dc2WhenToday => 'today';

  @override
  String get dc2WhenTomorrow => 'tomorrow';

  @override
  String dc2WhenDays(int n) {
    return 'in $n days';
  }

  @override
  String get dc2Change => 'Change discount';

  @override
  String get dc2How => 'How changes work';

  @override
  String get dc2Applied => 'Applied';

  @override
  String get dc2NextCol => 'Next change';

  @override
  String get dc2LockedCol => 'Locked until';

  @override
  String get dc2Chart => 'Visits by weekday';

  @override
  String get dc2Last30 => 'Last 30 days';

  @override
  String get dc2New => 'New discount';

  @override
  String dc2Starts(String date) {
    return 'Starts $date';
  }

  @override
  String dc2Day(int n) {
    return 'Day $n';
  }

  @override
  String dc2Preview(int a, String da, int b, String db, String date) {
    return 'Customers will see **$a% on $da and $b% on $db** from $date.';
  }

  @override
  String dc2Lock(String date, String until) {
    return 'After $date you cannot change it again until $until.';
  }

  @override
  String get dc2Review => 'Review change';

  @override
  String get dc2SheetTitle => 'Schedule this change?';

  @override
  String dc2Chk1(String date) {
    return 'Starts on $date';
  }

  @override
  String dc2Chk2(String date) {
    return 'You can edit or cancel until $date';
  }

  @override
  String dc2Chk3(String date, String until) {
    return 'Locked from $date until $until';
  }

  @override
  String get dc2Scheduled => 'Scheduled change';

  @override
  String dc2SchedMsg(String last, String date, String until) {
    return 'You can still edit or cancel until $last. After $date the discount is locked until $until.';
  }

  @override
  String get dc2CancelChange => 'Cancel change';

  @override
  String get dc2Edit => 'Edit';

  @override
  String get dc2Cancelled => 'Scheduled change cancelled';

  @override
  String get apTitle => 'Restaurant application';

  @override
  String get apContinue => 'Continue';

  @override
  String get apSubmit => 'Submit application';

  @override
  String get apS1 => 'ACCOUNT';

  @override
  String get apS2 => 'RESTAURANT';

  @override
  String get apS3 => 'LOCATION';

  @override
  String get apS4 => 'HOURS & DISCOUNT';

  @override
  String get apS5 => 'PHOTOS';

  @override
  String get apS6 => 'OWNERSHIP';

  @override
  String get apS7 => 'REVIEW';

  @override
  String get apAccTitle => 'Create your account';

  @override
  String get apAccSub =>
      'You will be the account owner. You can add managers and staff later.';

  @override
  String get apOrCont => 'or continue with';

  @override
  String get apRestTitle => 'Tell us about your restaurant';

  @override
  String get apRestSub => 'This is what customers see on your Tabetai page.';

  @override
  String get apName => 'Restaurant name';

  @override
  String get apNameHint => 'Ichiran Ramen';

  @override
  String get apCuisine => 'Cuisine';

  @override
  String get apUpTo3 => '(up to 3)';

  @override
  String get apPrice => 'Price range';

  @override
  String get apPrice1 => 'Up to ¥1,500 per person';

  @override
  String get apPrice2 => '¥1,500 to ¥4,000 per person';

  @override
  String get apPrice3 => '¥4,000 and up per person';

  @override
  String get apShopPhone => 'Restaurant phone';

  @override
  String get apWeb => 'Website or Instagram';

  @override
  String get apOptional => '(optional)';

  @override
  String get apWebHint => 'instagram.com/yourrestaurant';

  @override
  String get apDesc => 'Short description';

  @override
  String get apDescHint => 'What makes your restaurant special?';

  @override
  String get apErrName => 'Enter your restaurant name';

  @override
  String get apErrCuisine => 'Pick at least one cuisine';

  @override
  String get apLocTitle => 'Where is your restaurant?';

  @override
  String get apLocSub =>
      'Customers use this address and pin to find you and to check in.';

  @override
  String get apUseLoc => 'Use my current location';

  @override
  String get apBest => 'Best if you are at the restaurant now';

  @override
  String get apOrFind => 'or find your address';

  @override
  String get apPostal => 'Postal code';

  @override
  String get apPostalHelp => 'Enter 7 digits and we fill in the rest.';

  @override
  String get apAddress => 'Address';

  @override
  String get apPref => 'Prefecture';

  @override
  String get apCity => 'City / ward';

  @override
  String get apStreet => 'Street and number';

  @override
  String get apBuilding => 'Building, floor, unit';

  @override
  String get apStation => 'Nearest station';

  @override
  String get apConfirmPin => 'Confirm the pin';

  @override
  String get apPinEmpty => 'Add your address to see the pin';

  @override
  String get apPinAt => 'The pin is at my restaurant entrance';

  @override
  String get apErrAddr => 'Enter the address';

  @override
  String get apErrPin => 'Confirm that the pin is at your entrance';

  @override
  String get apHoursTitle => 'Hours and discount';

  @override
  String get apHoursSub =>
      'When you are open, and which two days you offer a Tabetai discount.';

  @override
  String get apOpenHours => 'Opening hours';

  @override
  String get apCopyMon => 'Copy Monday to all';

  @override
  String get apTo => 'to';

  @override
  String get apYourDisc => 'Your Tabetai discount';

  @override
  String get apDiscSub =>
      'Pick exactly 2 days a week. Each day has its own discount.';

  @override
  String get apDiscInfo =>
      'Your discount starts on the **1st of the month** after approval and can be changed every 2 months.';

  @override
  String get apDiscAck =>
      'I understand the discount can only be changed every 2 months, starting on the 1st';

  @override
  String get apFree =>
      '**Free to join.** No commission on your sales. Add up to 6 dishes for free.';

  @override
  String get apErrAck => 'Please confirm you understand the discount rule';

  @override
  String get apPhotoTitle => 'Add your photos';

  @override
  String get apPhotoSub =>
      'Your hero photo is the first thing customers see on your page.';

  @override
  String get apHero => 'Hero photo';

  @override
  String get apRequired => 'Required';

  @override
  String get apAddHero => 'Add hero photo';

  @override
  String get apHeroHint => 'Landscape, at least 1200 × 675 px';

  @override
  String get apTip1 => 'Bright, in focus, landscape';

  @override
  String get apTip2 => 'Show your food or dining room';

  @override
  String get apTip3 => 'No text, logos or people\'s faces up close';

  @override
  String get apLogo => 'Logo';

  @override
  String get apOptionalCap => 'Optional';

  @override
  String get apLogoHint => 'Square image, shown next to your name.';

  @override
  String get apMore => 'More photos';

  @override
  String get apMoreCap => 'Optional · up to 4';

  @override
  String get apHowSee => 'How customers will see you';

  @override
  String get apYourRest => 'Your restaurant';

  @override
  String get apYourAddr => 'Your address';

  @override
  String get apErrHero => 'Add a hero photo';

  @override
  String get apOwnTitle => 'Verify your ownership';

  @override
  String get apOwnSub =>
      'We check every restaurant so customers can trust Tabetai.';

  @override
  String get apBadgeTitle => 'Verified owner';

  @override
  String get apBadgeSub => 'Approved restaurants get this badge on their page.';

  @override
  String get apRole => 'Your role';

  @override
  String get apBiz => 'Registered business name';

  @override
  String get apBizHint => 'Ichiran Co., Ltd.';

  @override
  String get apCorp => 'Corporate number';

  @override
  String get apCorpHint => '13 digits';

  @override
  String get apProof => 'Proof of ownership';

  @override
  String get apUpload => 'Upload a document';

  @override
  String get apUploadSub =>
      'Food business license or business registration · JPG or PNG';

  @override
  String get apProofNote =>
      'Used only to verify your restaurant. It is never shown to customers.';

  @override
  String get apOwnConfirm =>
      'I confirm that I own this restaurant or am authorised to act on its behalf';

  @override
  String get apRevTitle => 'Review and submit';

  @override
  String get apRevSub =>
      'Check your details. You can edit anything before sending.';

  @override
  String get apAccount => 'Account';

  @override
  String get apRestaurant => 'Restaurant';

  @override
  String get apLocation => 'Location';

  @override
  String get apOwnership => 'Ownership';

  @override
  String get apRowName => 'Name';

  @override
  String get apRowEmail => 'Email';

  @override
  String get apRowPhone => 'Phone';

  @override
  String get apRowCuisine => 'Cuisine';

  @override
  String get apRowPrice => 'Price';

  @override
  String get apRowAddress => 'Address';

  @override
  String get apRowPostal => 'Postal code';

  @override
  String get apRowPin => 'Pin';

  @override
  String get apPinOk => 'Confirmed';

  @override
  String get apPinNo => 'Not confirmed';

  @override
  String get apRowRole => 'Role';

  @override
  String get apRowBiz => 'Business';

  @override
  String get apRowDoc => 'Document';

  @override
  String get apDocAdded => 'Added';

  @override
  String get apAgreements => 'Agreements';

  @override
  String get apAg1 => 'I confirm that the information I gave is accurate';

  @override
  String get apAg2 => 'I agree to the **Terms of use**';

  @override
  String get apAg3 => 'I have read the **Privacy policy**';

  @override
  String get apAg4 =>
      'I agree to the **Restaurant partner agreement**, including honouring my discount on the days I chose';

  @override
  String get apAg5 => 'Send me tips and product news (optional)';

  @override
  String get apErrAgree => 'Please accept all the required agreements';

  @override
  String get apStatusTitle => 'Application status';

  @override
  String get apReceived => 'Application received';

  @override
  String apThanks(String name) {
    return 'Thanks $name. We will email when we have decided.';
  }

  @override
  String get apRef => 'Reference';

  @override
  String get apRefSub => 'Keep this if you contact us';

  @override
  String get apNext => 'What happens next';

  @override
  String get apN1 => 'Application sent';

  @override
  String get apN2 => 'Under review';

  @override
  String get apN2s =>
      'We check your details and documents · 1 to 3 business days';

  @override
  String get apN3 => 'Approved';

  @override
  String get apN3s => 'You get an email and can log in';

  @override
  String get apN4 => 'Go live';

  @override
  String get apN4s => 'Customers can find you on Tabetai';

  @override
  String get apOwnPending =>
      'Pending. You get the badge once we confirm your documents.';

  @override
  String get apPreviewT => 'Your page preview';

  @override
  String get apIntroSub =>
      'Join the restaurants filling their tables with Tabetai.';

  @override
  String get apStat1 => 'to join';

  @override
  String get apStat2 => 'commission';

  @override
  String get apStat3 => 'discount days';

  @override
  String get apWhy => 'Why restaurants choose Tabetai';

  @override
  String get ai1t => 'Fill your quiet days';

  @override
  String get ai1b =>
      'Pick 2 weekdays and set a discount for each. Customers come on the days you need them most.';

  @override
  String get ai2t => 'Free to join, no commission';

  @override
  String get ai2b =>
      'Joining is free. You keep 100% of every sale. No fee per customer, no fee per order.';

  @override
  String get ai3t => 'Turn visitors into regulars';

  @override
  String get ai3b =>
      'Stamp cards and 25% coupons give guests a reason to come back to you.';

  @override
  String get ai4t => 'Real customers only';

  @override
  String get ai4b =>
      'Guests scan your QR and photograph the bill live. No fake visits, no disputes.';

  @override
  String get ai5t => 'One simple dashboard';

  @override
  String get ai5b =>
      'Track visits, sales and reviews, correct any amount and export a monthly report.';

  @override
  String get apApplyNow => 'Apply now, it is free';

  @override
  String get apNoPay => 'No payment details needed';

  @override
  String get oiHero => 'More guests on your quiet days. Zero commission.';

  @override
  String get oiSub => 'Join the restaurants filling their tables with Tabetai.';

  @override
  String get oiS1 => 'to join';

  @override
  String get oiS2 => 'commission';

  @override
  String get oiS3 => 'discount days';

  @override
  String get oiWhy => 'Why restaurants choose Tabetai';

  @override
  String get oiC1T => 'Fill your quiet days';

  @override
  String get oiC1B =>
      'Pick 2 weekdays and set a discount for each. Customers come on the days you need them most.';

  @override
  String get oiC2T => 'Free to join, no commission';

  @override
  String get oiC2B =>
      'Joining is free. You keep 100% of every sale. No fee per customer, no fee per order.';

  @override
  String get oiC3T => 'Turn visitors into regulars';

  @override
  String get oiC3B =>
      'Stamp cards and 25% coupons give customers a reason to come back to you.';

  @override
  String get oiC4T => 'Real customers only';

  @override
  String get oiC4B =>
      'Customers scan your QR and photograph the bill live. No fake visits, no disputes.';

  @override
  String get oiApply => 'Apply now, it is free';

  @override
  String get oiNote => 'No payment details needed';

  @override
  String get stsTitle => 'Application status';

  @override
  String get stsReceived => 'Application received';

  @override
  String get stsThanks => 'Thanks. We will email when we have decided.';

  @override
  String get stsRef => 'Reference';

  @override
  String get stsKeep => 'Keep this if you contact us';

  @override
  String get stsNext => 'What happens next';

  @override
  String get stsSent => 'Application sent';

  @override
  String get stsReview => 'Under review';

  @override
  String get stsReviewSub =>
      'We check your details and documents · 1 to 3 business days';

  @override
  String get stsApproved => 'Approved';

  @override
  String get stsApprovedSub => 'You get an email and can log in';

  @override
  String get stsLive => 'Go live';

  @override
  String get stsLiveSub => 'Customers can find you on Tabetai';

  @override
  String get stsOwnership => 'Ownership';

  @override
  String get stsVerified => 'Verified owner';

  @override
  String get stsVerifiedSub =>
      'Pending. You get the badge once we confirm your documents.';

  @override
  String get stsPreview => 'Your page preview';

  @override
  String get txToday => 'Today';

  @override
  String get txYesterday => 'Yesterday';

  @override
  String get txCorrected => 'Corrected';

  @override
  String get txPaid2 => 'Customer paid';

  @override
  String txBillSub(String bill, String pct, String disc) {
    return 'Bill $bill − $pct% ($disc)';
  }

  @override
  String get txBillPhoto => 'Photo of the bill';

  @override
  String get txBillTyped => 'Typed in, no bill';

  @override
  String get txStampGiven => 'Given';

  @override
  String get txStampNot => 'Not given';

  @override
  String get txManualNote =>
      'The customer had no bill, so the amount was typed in by hand.';

  @override
  String txCorrNote(String amount) {
    return 'The customer asked for a correction and says the bill was $amount.';
  }

  @override
  String get txBillPhotoTitle => 'Bill photo';

  @override
  String get txBillGone => 'The photo is no longer available.';

  @override
  String txHCreated(String when) {
    return 'Created by customer · $when';
  }

  @override
  String txHAsked(String when) {
    return 'Customer asked for a correction · $when';
  }

  @override
  String txHEdited(String from, String to, String when) {
    return 'Amount edited by restaurant: $from to $to · $when';
  }

  @override
  String txHConfirmed(String when) {
    return 'Amount confirmed by restaurant · $when';
  }

  @override
  String txHCancelled(String when) {
    return 'Cancelled by restaurant · $when';
  }

  @override
  String get txCancel => 'Cancel transaction';

  @override
  String get eaTitle => 'Edit amount';

  @override
  String eaSub(String ref, String name, String bill) {
    return '$ref · $name. Current bill $bill.';
  }

  @override
  String get eaTotal => 'Correct bill total (¥)';

  @override
  String eaDisc(String pct, String amount) {
    return 'Discount $pct% = −$amount';
  }

  @override
  String eaPays(String amount) {
    return 'Customer pays $amount';
  }

  @override
  String get eaReason => 'Reason';

  @override
  String get eaR1 => 'Customer entered a wrong amount';

  @override
  String get eaR2 => 'Charged a different amount';

  @override
  String get eaOther => 'Other';

  @override
  String get eaNote => 'Note for the customer (optional)';

  @override
  String get eaNoteHint => 'Short explanation';

  @override
  String get eaInfo => 'The customer is notified and sees the new amount.';

  @override
  String get eaCancel => 'Cancel';

  @override
  String get eaSave => 'Save correction';

  @override
  String get eaNoteNeeded => 'Add a short note for “Other”.';

  @override
  String get ccTitle => 'Cancel this transaction?';

  @override
  String ccSub(String ref, String name, String amount) {
    return '$ref · $name · $amount. The discount and the stamp will be removed from the customer\'s account and they are notified.';
  }

  @override
  String get ccR1 => 'Wrong restaurant';

  @override
  String get ccR2 => 'Duplicate entry';

  @override
  String get ccR3 => 'Not our customer';

  @override
  String get ccKeep => 'Keep it';

  @override
  String get ccGo => 'Cancel transaction';

  @override
  String get ovVsBefore => 'vs before';

  @override
  String get ovStamps => 'Stamps & coupons';

  @override
  String get ovLast30 => 'Last 30 days';

  @override
  String get ovStampsGiven => 'Stamps given';

  @override
  String get ovCouponsIssued => 'Coupons issued';

  @override
  String get ovCouponsUsed => 'Coupons used';

  @override
  String ovNear(String n) {
    return '$n customers are one stamp away from a 25% coupon.';
  }

  @override
  String get ovTodayVisits => 'Today\'s visits';

  @override
  String ovSoFar(String n) {
    return '$n so far';
  }

  @override
  String get ovCoupon => 'Coupon';

  @override
  String get ovCheck => 'Check';

  @override
  String get ovAfter => 'After discounts';

  @override
  String ovBill(String amount) {
    return 'bill $amount';
  }

  @override
  String get qrSheetTitle => 'Your restaurant QR code';

  @override
  String get qrSheetSub => 'Customers scan it to start a visit.';

  @override
  String get qrSaveImage => 'Save image';

  @override
  String get rdLogoutQ => 'Log out?';

  @override
  String get rdLogoutSub =>
      'You will need to sign in again to use the dashboard.';

  @override
  String get mnSub => 'The dishes customers see on your restaurant page.';

  @override
  String get mnFreePlan => 'Free plan';

  @override
  String mnLeft(String n) {
    return '$n free dish left.';
  }

  @override
  String mnLeftMany(String n) {
    return '$n free dishes left.';
  }

  @override
  String get mnFull => 'You have used all free dishes.';

  @override
  String get mnPremiumPlan => 'Premium plan';

  @override
  String mnNoLimit(String n) {
    return '$n dishes · no limit';
  }

  @override
  String get dsAddPhoto => 'Add photo';

  @override
  String get dsNameHint => 'Miso Ramen';

  @override
  String get dsCategory => 'Category';

  @override
  String get dsDescHint => 'Short description customers will read';

  @override
  String get dsPriceHint => '1000';

  @override
  String get dsSave => 'Save dish';

  @override
  String get dsRemove => 'Remove';

  @override
  String get dsDescLabel => 'Description';

  @override
  String get dsName2 => 'Dish name';

  @override
  String get upTitle => 'Unlimited menu items';

  @override
  String get upSub =>
      'The free plan includes 6 items. Upgrade to add as many as you want.';

  @override
  String get upChk1 => 'Unlimited menu items';

  @override
  String get upChk2 => 'Cancel anytime';

  @override
  String get upAnnual => 'Annual';

  @override
  String get upAnnualSub => 'Billed once a year';

  @override
  String get upMonthly => 'Monthly';

  @override
  String get upMonthlySub => 'Billed every month';

  @override
  String get upPerYear => 'per year';

  @override
  String get upPerMonth => 'per month';

  @override
  String get upFree2 => '2 months free';

  @override
  String upBtn(String price) {
    return 'Upgrade · $price / year';
  }

  @override
  String upBtnM(String price) {
    return 'Upgrade · $price / month';
  }

  @override
  String get stInfo =>
      '**Owner** manages plan and discount. **Manager** fixes transactions and edits the menu. **Staff** can only view transactions.';

  @override
  String get stYou => 'You';

  @override
  String get stOwner => 'Owner';

  @override
  String get stInviteTitle => 'Invite staff';

  @override
  String get stEmail => 'Email';

  @override
  String get stEmailHint => 'name@email.com';

  @override
  String get stRole => 'Role';

  @override
  String get stSend => 'Send invite';

  @override
  String stRemoveQ(String name) {
    return 'Remove $name?';
  }

  @override
  String get stRemoveSub => 'They will lose access to the dashboard.';

  @override
  String get stInvitedName => 'Invited';

  @override
  String get rvSub => 'Only customers with a verified visit can rate you.';

  @override
  String rvVerifiedRatings(String n) {
    return '$n verified ratings';
  }

  @override
  String get rvRecent => 'Recent reviews';

  @override
  String get rvVerified => 'Verified visit';

  @override
  String get rvYourReply => 'Your reply';

  @override
  String get rvReply => 'Reply';

  @override
  String get rvReport => 'Report';

  @override
  String rvReplyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get rvReplySub => 'You can reply once. Keep it short and friendly.';

  @override
  String get rvSendReply => 'Send reply';

  @override
  String get rvAgo0 => 'Today';

  @override
  String rvAgoDays(String n) {
    return '$n days ago';
  }

  @override
  String get rvAgoDay => '1 day ago';

  @override
  String get rvAgoWeek => '1 week ago';

  @override
  String rvAgoWeeks(String n) {
    return '$n weeks ago';
  }

  @override
  String rvAgoMonths(String n) {
    return '$n months ago';
  }

  @override
  String get pmStarted => 'Started';

  @override
  String get pmRenewsMonthly => 'Renews monthly on';

  @override
  String get pmRenewsYearly => 'Renews yearly on';

  @override
  String get pmPrice => 'Price';

  @override
  String pmPerMonth(String price) {
    return '$price / month';
  }

  @override
  String pmPerYear(String price) {
    return '$price / year';
  }

  @override
  String get pmMonthlyPlan => 'Monthly plan';

  @override
  String get pmYearlyPlan => 'Yearly plan';

  @override
  String get pmGetUnlimited => 'Get unlimited items';

  @override
  String get pfVerifiedOwner => 'Verified owner';

  @override
  String get pfCustomHours => 'Custom hours';

  @override
  String get pfAbout => 'About';

  @override
  String get pfSave => 'Save changes';

  @override
  String get owsNotif => 'Notifications';

  @override
  String get owsVisits => 'New visits';

  @override
  String get owsVisitsSub => 'When a customer uses a discount';

  @override
  String get owsReceipts => 'Receipts to review';

  @override
  String get owsReceiptsSub => 'When a visit needs your decision';

  @override
  String get owsReviews => 'New reviews';

  @override
  String get owsReviewsSub => 'When a customer rates you';

  @override
  String get owsReminders => 'Discount reminders';

  @override
  String get owsRemindersSub => 'Before a scheduled change starts';

  @override
  String get owsLanguage => 'Language';

  @override
  String get owsAccount => 'Account';

  @override
  String get owsChangePw => 'Change password';

  @override
  String owsPwSent(String email) {
    return 'We sent a reset link to $email.';
  }

  @override
  String get owsPwNone => 'No email on this account.';

  @override
  String get owsDeleteQ => 'Delete account?';

  @override
  String get owsDeleteSub =>
      'Your restaurant page, menu and reviews will be removed. This cannot be undone.';

  @override
  String get owsKeep => 'Keep account';

  @override
  String get owsDelete => 'Delete';

  @override
  String get ohTitle => 'Help center';

  @override
  String get ohStill => 'Still need help? Contact us';

  @override
  String get ohQ1 => 'How does the discount work?';

  @override
  String get ohA1 =>
      'Customers get your discount on the 2 days you choose. Four stamps at your restaurant give them a 25% coupon, valid any day for 30 days.';

  @override
  String get ohQ2 => 'Why can\'t I change my discount?';

  @override
  String get ohA2 =>
      'A change can be made every 2 months and always starts on the 1st of a month. Until the day before it starts, you can still edit or cancel it.';

  @override
  String get ohQ3 => 'How do I fix a wrong transaction?';

  @override
  String get ohA3 =>
      'Open the transaction and tap Cancel, then pick a reason. The customer is notified. Amounts come from the bill and cannot be edited.';

  @override
  String get ohQ4 => 'How many menu items can I add?';

  @override
  String get ohA4 =>
      'The free plan includes 6 menu dishes. Unlimited dishes need a paid monthly or annual plan.';

  @override
  String get ohQ5 => 'What if a customer entered the wrong restaurant?';

  @override
  String get ohA5 =>
      'Cancel the transaction with the reason Wrong restaurant. The customer is told and can scan again.';

  @override
  String get ohQ6 => 'Where is my QR code?';

  @override
  String get ohA6 =>
      'Open the menu and tap QR code. You can save it, or print a poster for your counter.';

  @override
  String get ocTitle => 'Contact us';

  @override
  String get ocAbout => 'What is it about?';

  @override
  String get ocQuestion => 'Question';

  @override
  String get ocProblem => 'Report a problem';

  @override
  String get ocSuggestion => 'Suggestion';

  @override
  String get ocMessage => 'Message';

  @override
  String get ocHint => 'Write your message';

  @override
  String get ocSend => 'Send message';

  @override
  String ocSent(String ref) {
    return 'Message sent. Reference $ref.';
  }

  @override
  String get olUpdated => 'Last updated November 1, 2026';

  @override
  String get olPartnerTitle => 'Restaurant partner agreement';

  @override
  String get olPrivacyTitle => 'Privacy policy';

  @override
  String get olTermsTitle => 'Terms & conditions';

  @override
  String get olPr1h => 'What we collect';

  @override
  String get olPr1 =>
      'Your restaurant details, menu, staff accounts, and the visits, receipts and ratings customers create at your restaurant.';

  @override
  String get olPr2h => 'How we use it';

  @override
  String get olPr2 =>
      'To run discounts, stamps, coupons and ratings, to verify visits, and to show you your dashboard and reports.';

  @override
  String get olPr3h => 'What customers see';

  @override
  String get olPr3 =>
      'Customers see your public restaurant page, menu and ratings. You only see customers\' initials and visit details.';

  @override
  String get olPr4h => 'Sharing';

  @override
  String get olPr4 =>
      'We do not sell your data. We share it only with service providers that help us run Tabetai, or when the law requires it.';

  @override
  String get olPr5h => 'Your choices';

  @override
  String get olPr5 =>
      'You can edit your profile, export your data, or ask us to delete your account from Settings or by contacting us.';

  @override
  String get olT1h => 'Using Tabetai';

  @override
  String get olT1 =>
      'You confirm you are authorised to represent the restaurant and that the information you give us is accurate.';

  @override
  String get olT2h => 'Discounts and coupons';

  @override
  String get olT2 =>
      'You must honour the discounts you publish on the days you choose. Discount changes start on the 1st of a month and can be made every 2 months.';

  @override
  String get olT3h => 'Plans';

  @override
  String get olT3 =>
      'The free plan includes 6 menu items and no commission. Unlimited items require a paid monthly or annual plan.';

  @override
  String get olT4h => 'Transactions';

  @override
  String get olT4 =>
      'You can cancel a transaction when it is wrong. Amounts come from the customer\'s bill and cannot be edited. Customers are notified of every cancellation.';

  @override
  String get olT5h => 'Ending your account';

  @override
  String get olT5 =>
      'You can stop using Tabetai at any time. We may suspend accounts that break these terms.';

  @override
  String get olT6h => 'Changes';

  @override
  String get olT6 =>
      'We may update these terms and will tell you before important changes take effect.';

  @override
  String get olA1h => 'Free to join';

  @override
  String get olA1 =>
      'Joining Tabetai is free and Tabetai takes no commission on your sales. The free plan includes 6 menu dishes. Unlimited dishes need a paid plan.';

  @override
  String get olA2h => 'Your discount';

  @override
  String get olA2 =>
      'You choose 2 days a week, each with a discount of 15%, 18%, 20%, 22% or 25%. You must honour it for every customer who shows a valid Tabetai visit on those days.';

  @override
  String get olA3h => 'Changing your discount';

  @override
  String get olA3 =>
      'The discount can be changed every 2 months and always starts on the 1st of a month. This protects customers who plan visits around your discount days.';

  @override
  String get olA4h => 'Stamps and coupons';

  @override
  String get olA4 =>
      'Four stamps at your restaurant earn a 25% coupon, valid any day for 30 days. Coupon visits do not earn a stamp and cannot be combined with your daily discount.';

  @override
  String get olA5h => 'Accurate information';

  @override
  String get olA5 =>
      'Your address, hours, menu and photos must be accurate and belong to you. We may remove content that is misleading.';

  @override
  String get olA6h => 'Ownership';

  @override
  String get olA6 =>
      'You confirm you own the restaurant or are authorised to act for it. We may ask for more documents at any time.';

  @override
  String get olA7h => 'Ending the agreement';

  @override
  String get olA7 =>
      'Either side can end this agreement at any time. Open visits and coupons must still be honoured for 30 days.';

  @override
  String get rpExport => 'Export PDF';

  @override
  String rpPeriod(String from, String to) {
    return '$from - $to';
  }

  @override
  String get rpInProgress => '(month in progress)';

  @override
  String get rpCustomers => 'Customers';

  @override
  String get rpRevenue => 'Revenue via Tabetai';

  @override
  String get rpDiscountGiven => 'Discount given';

  @override
  String get rpAvgBill => 'Average bill';

  @override
  String get rpPerWeek => 'Visits per week';

  @override
  String rpBillTotal(String amount) {
    return 'Bill total $amount';
  }

  @override
  String rpWk(String n) {
    return 'Wk $n';
  }

  @override
  String get rpByWeekday => 'Visits by weekday';

  @override
  String get rpDiscountDay => 'Discount day';

  @override
  String get rpOtherDay => 'Other day';

  @override
  String get rpNew => 'New';

  @override
  String get rpReturning => 'Returning';

  @override
  String get rpReturnRate => 'Return rate';

  @override
  String get rpStampsCoupons => 'Stamps & coupons';

  @override
  String get rpStamps => 'Stamps given';

  @override
  String get rpIssued => 'Coupons issued';

  @override
  String get rpUsed => 'Coupons used';

  @override
  String get rpRatings => 'Ratings';

  @override
  String get rpAverage => 'Average';

  @override
  String get rpNewRatings => 'New ratings';

  @override
  String get rpTransactions => 'Transactions';

  @override
  String get rpFixes => 'Fixes';

  @override
  String get rpCorrected => 'Corrected';

  @override
  String get rpCancelled => 'Cancelled';

  @override
  String get rpUnchanged => 'Unchanged';

  @override
  String get rpDiscountMonth => 'Discount this month';

  @override
  String get apMinSub =>
      'Below this amount there is no discount and no stamp. It is the same on both days.';

  @override
  String get errNoBillTooHigh =>
      'Without a bill photo the amount can be at most ¥10,000. Take a photo of the bill.';

  @override
  String get hoursLockedNote =>
      'Your discount days stay open. To close one, change your discount first.';

  @override
  String get discOpenOnly => 'Only days you are open can have a discount.';

  @override
  String get errDayClosed =>
      'A discount day must be a day the restaurant is open.';

  @override
  String get suPass2 => 'Confirm password';

  @override
  String get suPass2Hint => 'Type the password again';

  @override
  String get errPass2Empty => 'Confirm your password';

  @override
  String get errPassMatch => 'The passwords do not match';

  @override
  String get bStart => 'Get started';

  @override
  String get usedTodayBtn => 'Used today';

  @override
  String get usedTodayNote =>
      'You already used your discount here today. Come back on your next discount day.';

  @override
  String get oneADay =>
      'One discount per restaurant per day. You can use discounts at other restaurants as often as you like.';

  @override
  String get faqQ7 => 'Can I use the discount twice in one day?';

  @override
  String get faqA7 =>
      'Once per restaurant per day. You can use discounts at other restaurants as many times as you like.';

  @override
  String get rdAll => 'All time';

  @override
  String get pwRule8 => 'At least 8 characters';

  @override
  String get pwRuleCap => 'A capital letter (A-Z)';

  @override
  String get pwRuleSym => 'A symbol, for example ! ? # @ \$ %';

  @override
  String get pwVerifyFailed =>
      'We could not confirm your payment yet. It will retry automatically. If you were charged and nothing changes, contact support.';

  @override
  String get rateFbTitle => 'What went wrong?';

  @override
  String get rateFbSub =>
      'Tell us so we can fix it. This goes to our support team, not to the store.';

  @override
  String get rateFbHint => 'Your message';

  @override
  String get rateFbSend => 'Send feedback';

  @override
  String get rateFbThanks => 'Thank you. We will look into it.';
}
