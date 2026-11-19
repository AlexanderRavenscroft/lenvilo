import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pl.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pl')
  ];

  /// The app name shown by the system and in the About dialog. Keep the brand name.
  ///
  /// In en, this message translates to:
  /// **'Lenvilo'**
  String get appName;

  /// Label for the home page and its bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeLabel;

  /// Label for the store tab in the bottom navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeTabLabel;

  /// Label for the wishlist page and its bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlistLabel;

  /// Label for the Profile page and its bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabLabel;

  /// Button to retry a failed operation.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Button to retry after an error.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Tooltip for closing an editor.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Button to save changes in a form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Progress label while form changes are being saved.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// Action to edit a profile field.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Button to remove an applied coupon.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Button or shortcut to open the product catalog.
  ///
  /// In en, this message translates to:
  /// **'Browse products'**
  String get browseProducts;

  /// Validation message when the full name is missing.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get enterFullNameError;

  /// Error shown when the session no longer authorizes an action.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get signInAgain;

  /// Error shown after a request fails due to connectivity.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get networkErrorRetry;

  /// Message on the startup screen when the app cannot check the session.
  ///
  /// In en, this message translates to:
  /// **'Could not check your session. Please try again.'**
  String get sessionCheckFailed;

  /// Title of the first welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Discover your next favorite'**
  String get onboardingDiscoverTitle;

  /// Description of the first welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Explore new arrivals and find everyday essentials that fit your style.'**
  String get onboardingDiscoverDescription;

  /// Title of the second welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Step into something new'**
  String get onboardingRefreshTitle;

  /// Description of the second welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Refresh your rotation with standout picks for wherever the day takes you.'**
  String get onboardingRefreshDescription;

  /// Title of the third welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get onboardingFavoritesTitle;

  /// Description of the third welcome slide.
  ///
  /// In en, this message translates to:
  /// **'Discover pieces you love and save your favorites for your next visit.'**
  String get onboardingFavoritesDescription;

  /// Progress label while signing in.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get signInLoading;

  /// Sign-in button for an external account provider.
  ///
  /// In en, this message translates to:
  /// **'Continue with {providerName}'**
  String continueWithProvider(String providerName);

  /// Title of the app settings screen and the link to it.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettings;

  /// Label for the appearance setting.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// Label for the language setting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// English in its own language for the language picker. Keep this name in all locales.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Polish in its own language for the language picker. Keep this name in all locales.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// Spanish in its own language for the language picker. Keep this name in all locales.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// Label for the home banner autoplay switch.
  ///
  /// In en, this message translates to:
  /// **'Autoplay banners'**
  String get autoplayBanners;

  /// Description of what the home banner autoplay switch does.
  ///
  /// In en, this message translates to:
  /// **'Rotate home banners automatically'**
  String get autoplayBannersDescription;

  /// Label for the item that opens the About dialog.
  ///
  /// In en, this message translates to:
  /// **'About Lenvilo'**
  String get aboutLenvilo;

  /// Description of the About item in Settings.
  ///
  /// In en, this message translates to:
  /// **'App information and open-source licenses'**
  String get aboutLenviloSubtitle;

  /// Title of the theme selection sheet.
  ///
  /// In en, this message translates to:
  /// **'Select theme'**
  String get selectTheme;

  /// Title of the language selection sheet.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// Copyright notice in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'© {year} Lenvilo'**
  String aboutCopyright(int year);

  /// App description in the About dialog.
  ///
  /// In en, this message translates to:
  /// **'Discover new arrivals, save your favorites, and find everyday essentials with Lenvilo.'**
  String get aboutLenviloDescription;

  /// Theme option that follows the device appearance.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// Theme option that uses a light appearance.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option that uses a dark appearance.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Message shown when no products are saved to the wishlist.
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty. Tap a heart to save a product.'**
  String get wishlistEmpty;

  /// Placeholder in the store search field.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchProducts;

  /// Tooltip for clearing the store search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Empty state for a search with no matching products.
  ///
  /// In en, this message translates to:
  /// **'No products match your search.'**
  String get noSearchResults;

  /// Empty state when the catalog has no products.
  ///
  /// In en, this message translates to:
  /// **'No products available yet.'**
  String get noProducts;

  /// Empty state when a store category has no products.
  ///
  /// In en, this message translates to:
  /// **'No products in this category yet.'**
  String get noCategoryProducts;

  /// Generic title for the product details screen when product data cannot be shown.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productTitle;

  /// Title when the requested product is missing.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFound;

  /// Message when the requested product is missing.
  ///
  /// In en, this message translates to:
  /// **'This product is unavailable.'**
  String get productUnavailable;

  /// Tooltip for returning from product details.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Short discount badge over a product image.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% OFF'**
  String discountBadge(int percentage);

  /// Prefix before the product availability status. Keep the trailing space.
  ///
  /// In en, this message translates to:
  /// **'Stock: '**
  String get stockLabel;

  /// Status for an in-stock product.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// Status for an out-of-stock product.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// Heading above the product description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// Tooltip for lowering a product quantity by one.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// Tooltip for increasing a product quantity by one.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// Progress label while a product is added to the cart.
  ///
  /// In en, this message translates to:
  /// **'Adding...'**
  String get addingToCart;

  /// Progress label on the add-to-cart button while cart contents are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading cart...'**
  String get loadingCart;

  /// Button to retry loading a cart before adding a product.
  ///
  /// In en, this message translates to:
  /// **'Retry loading cart'**
  String get retryLoadingCart;

  /// Button to add the chosen product and quantity to the shopping cart.
  ///
  /// In en, this message translates to:
  /// **'Add to bag'**
  String get addToBag;

  /// Tooltip for retrying the wishlist request.
  ///
  /// In en, this message translates to:
  /// **'Retry loading wishlist'**
  String get retryLoadingWishlist;

  /// Tooltip for removing a saved product from the wishlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from wishlist'**
  String get removeFromWishlist;

  /// Tooltip for saving a product to the wishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to wishlist'**
  String get addToWishlist;

  /// Store category tab that shows products from all categories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// Accessibility label for the icon indicating that a brand is verified.
  ///
  /// In en, this message translates to:
  /// **'Verified brand'**
  String get verifiedBrand;

  /// Heading above the newest products on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Latest Products'**
  String get latestProducts;

  /// Link from the home product preview to the full catalog.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// Account details screen title and profile shortcut.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetails;

  /// Label for the user's full name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// Label for the user's gender setting.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// Value shown when the user has not selected a gender option.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// Female option for the user's gender.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// Male option for the user's gender.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// Other option for the user's gender.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherGender;

  /// Gender option for users who prefer not to disclose it.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get preferNotToSay;

  /// Title of the address management screen.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addressesTitle;

  /// Button to open the form for a new address.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get addNewAddress;

  /// Tooltip for deleting a saved address.
  ///
  /// In en, this message translates to:
  /// **'Delete address'**
  String get deleteAddress;

  /// Empty state on the address management screen.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet.'**
  String get noSavedAddresses;

  /// Title of the shipping address selection sheet.
  ///
  /// In en, this message translates to:
  /// **'Select Address'**
  String get selectAddressTitle;

  /// Button to confirm the chosen shipping address.
  ///
  /// In en, this message translates to:
  /// **'Select address'**
  String get selectAddressAction;

  /// Empty state in the shipping address picker.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet. Add one in Profile settings.'**
  String get noSavedShippingAddresses;

  /// Profile shortcut to the wishlist.
  ///
  /// In en, this message translates to:
  /// **'Your favorites'**
  String get yourFavorites;

  /// Description of the wishlist shortcut on the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Saved finds'**
  String get savedFinds;

  /// Profile shortcut to the shopping cart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get yourCart;

  /// Heading above the profile settings links.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsSection;

  /// Profile shortcut to saved addresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddresses;

  /// Heading above the profile navigation shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcuts;

  /// Profile shortcut to the storefront home page.
  ///
  /// In en, this message translates to:
  /// **'Store home'**
  String get storeHome;

  /// Profile shortcut to the checkout review page.
  ///
  /// In en, this message translates to:
  /// **'Review checkout'**
  String get reviewCheckout;

  /// Button to sign out of the account.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Profile greeting when the customer has no saved name.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// Profile greeting that includes the customer's first name.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {firstName}!'**
  String welcomeByName(String firstName);

  /// Confirmation after saving a gender selection.
  ///
  /// In en, this message translates to:
  /// **'Gender updated.'**
  String get genderUpdated;

  /// Heading and title of the gender editor.
  ///
  /// In en, this message translates to:
  /// **'Edit gender'**
  String get editGender;

  /// Confirmation after saving an address.
  ///
  /// In en, this message translates to:
  /// **'Address saved.'**
  String get addressSaved;

  /// Title of the form when creating an address.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// Title of the form when editing an existing address.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get editAddress;

  /// Field for the recipient's name in the shipping address form.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get addressName;

  /// Field for the recipient's phone number.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// Main street address field.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// Field for the postal code.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// Optional second line of an address.
  ///
  /// In en, this message translates to:
  /// **'Apartment, suite, etc.'**
  String get apartment;

  /// Field for the city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// Field for an address's state, province, or region.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get addressState;

  /// Field for the country code of an address.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// Validation message for an invalid address country code.
  ///
  /// In en, this message translates to:
  /// **'Enter a two-letter country code.'**
  String get countryCodeError;

  /// Validation message for a missing required address field.
  ///
  /// In en, this message translates to:
  /// **'Enter {field}.'**
  String requiredAddressField(String field);

  /// Confirmation after saving the user's name.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileUpdated;

  /// Title of the full-name editor.
  ///
  /// In en, this message translates to:
  /// **'Edit full name'**
  String get editFullName;

  /// Placeholder in the full-name editor.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullNameHint;

  /// Title of the shopping cart screen.
  ///
  /// In en, this message translates to:
  /// **'My cart'**
  String get myCart;

  /// Accessibility label while the cart contents are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading cart'**
  String get loadingCartSemantics;

  /// Checkout button that includes the formatted cart total.
  ///
  /// In en, this message translates to:
  /// **'Checkout {total}'**
  String checkoutWithTotal(String total);

  /// Heading displayed when the shopping cart has no products.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// Description of the empty cart state.
  ///
  /// In en, this message translates to:
  /// **'Add products to your cart to get started.'**
  String get cartEmptyDescription;

  /// Title of the screen for reviewing the order before paying.
  ///
  /// In en, this message translates to:
  /// **'Order review'**
  String get orderReview;

  /// Description of the applied promo code and its discount on the eligible product.
  ///
  /// In en, this message translates to:
  /// **'{code}: {percentage}% off matching product'**
  String appliedCoupon(String code, int percentage);

  /// Progress label while preparing to open the payment sheet.
  ///
  /// In en, this message translates to:
  /// **'Preparing payment...'**
  String get preparingPayment;

  /// Progress label while finalizing the order after payment.
  ///
  /// In en, this message translates to:
  /// **'Finishing checkout...'**
  String get finishingCheckout;

  /// Warning after a successful payment when purchased items could not be removed from the cart.
  ///
  /// In en, this message translates to:
  /// **'Payment succeeded, but your cart could not be cleared. Remove the purchased items before paying again.'**
  String get paidCartNotCleared;

  /// Error when the entered coupon code is invalid.
  ///
  /// In en, this message translates to:
  /// **'This coupon code is not valid.'**
  String get invalidCouponCode;

  /// Error when the cart lacks the product covered by the coupon.
  ///
  /// In en, this message translates to:
  /// **'This coupon applies to a product that is not in your cart.'**
  String get couponProductMissing;

  /// Error when the product covered by the applied coupon was removed.
  ///
  /// In en, this message translates to:
  /// **'The coupon product is no longer in your cart.'**
  String get couponProductRemoved;

  /// Error when the customer tries to pay without a shipping address.
  ///
  /// In en, this message translates to:
  /// **'Add a shipping address in Profile settings before paying.'**
  String get missingShippingAddress;

  /// Fallback error when an unexpected issue prevents completing payment.
  ///
  /// In en, this message translates to:
  /// **'Could not complete payment. Please try again.'**
  String get paymentCompletionFailed;

  /// Fallback error when checkout returns an unrecognized failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get checkoutUnknownError;

  /// Placeholder in the checkout promo code field.
  ///
  /// In en, this message translates to:
  /// **'Have a promo code? Enter here'**
  String get promoCodeHint;

  /// Progress label while checking a promo code.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checkingCoupon;

  /// Button to apply an entered promo code.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyCoupon;

  /// Label for the order subtotal before discounts, shipping, and tax.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// Label for the amount deducted by the promo code.
  ///
  /// In en, this message translates to:
  /// **'Coupon discount'**
  String get couponDiscount;

  /// Label for the shipping line of the order total.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// Value shown when shipping has no cost.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get freeShipping;

  /// Checkout tax line label containing the tax rate as a percent.
  ///
  /// In en, this message translates to:
  /// **'Tax ({percentage}%)'**
  String taxWithRate(int percentage);

  /// Label for the final order amount before payment.
  ///
  /// In en, this message translates to:
  /// **'Order total'**
  String get orderTotal;

  /// Button to start a card payment.
  ///
  /// In en, this message translates to:
  /// **'Pay with card'**
  String get payWithCard;

  /// Label for a cart item's price multiplied by its quantity.
  ///
  /// In en, this message translates to:
  /// **'Item total'**
  String get itemTotal;

  /// Unit price of an item in the cart.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String unitPrice(String price);

  /// Tooltip for removing the last unit of a product from the cart.
  ///
  /// In en, this message translates to:
  /// **'Remove from cart'**
  String get removeFromCart;

  /// Title of the payment receipt screen.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmation'**
  String get paymentConfirmation;

  /// Heading on the receipt after successful payment.
  ///
  /// In en, this message translates to:
  /// **'Your payment was successful'**
  String get paymentSuccessful;

  /// Thank-you message on the payment receipt.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with Lenvilo.'**
  String get thankYouForShopping;

  /// Button to return to the store from the receipt.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get continueShopping;

  /// Heading above the payment receipt's order breakdown.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// Receipt line label that includes the applied promo code.
  ///
  /// In en, this message translates to:
  /// **'Coupon ({code})'**
  String couponWithCode(String code);

  /// Label for the receipt's tax line.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// Label for the amount already paid on the receipt.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// Label for the payment date on the receipt.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get receiptDate;

  /// Heading above the recipient and shipping address on the receipt.
  ///
  /// In en, this message translates to:
  /// **'Shipping to'**
  String get shippingTo;

  /// Accessibility label for the number of units of a product in checkout.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {quantity}'**
  String quantitySemantics(int quantity);

  /// Heading of the shipping address section in checkout.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get shippingAddress;

  /// Button to choose a different shipping address.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeShippingAddressButton;

  /// Accessibility label for the button that changes the shipping address.
  ///
  /// In en, this message translates to:
  /// **'Change shipping address'**
  String get changeShippingAddress;

  /// Accessibility label while shipping addresses are loading.
  ///
  /// In en, this message translates to:
  /// **'Loading addresses'**
  String get loadingAddresses;

  /// Message shown in checkout when no shipping address exists.
  ///
  /// In en, this message translates to:
  /// **'No shipping address yet. Add one in Profile settings.'**
  String get noShippingAddress;

  /// Sign-in error when the account email has not been verified.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your email before signing in.'**
  String get confirmEmailBeforeSignIn;

  /// Sign-in error when the account has been disabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get accountDisabled;

  /// Sign-in error when too many attempts were made.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManySignInAttempts;

  /// Sign-in error caused by a network issue.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get signInNetworkError;

  /// Sign-in error when the chosen provider is unavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign-in provider is currently unavailable.'**
  String get signInProviderUnavailable;

  /// Fallback error when sign-in fails.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again.'**
  String get signInFailed;

  /// Error when a settings preference cannot be saved on the device.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings on this device. Try again.'**
  String get settingsSaveFailed;

  /// Fallback error when a settings update fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update settings. Try again.'**
  String get settingsUpdateFailed;

  /// Error when access to the home banners is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view these banners.'**
  String get bannerAccessDenied;

  /// Fallback error when home banners cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load banners. Please try again.'**
  String get bannerLoadFailed;

  /// Error when access to store categories is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view these categories.'**
  String get categoryAccessDenied;

  /// Fallback error when store categories cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load categories. Please try again.'**
  String get categoryLoadFailed;

  /// Error when access to products is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view these products.'**
  String get productAccessDenied;

  /// Fallback error when products cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load products. Please try again.'**
  String get productLoadFailed;

  /// Error when access to the wishlist is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this wishlist.'**
  String get wishlistAccessDenied;

  /// Fallback error when the wishlist cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load your wishlist. Please try again.'**
  String get wishlistLoadFailed;

  /// Fallback error when a wishlist change fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update your wishlist. Please try again.'**
  String get wishlistUpdateFailed;

  /// Fallback error when saved addresses cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load your addresses. Please try again.'**
  String get addressLoadFailed;

  /// Fallback error when a shipping address cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save your address. Please try again.'**
  String get addressSaveFailed;

  /// Fallback error when a saved address cannot be removed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove your address. Please try again.'**
  String get addressDeleteFailed;

  /// Error when a previously saved address can no longer be found.
  ///
  /// In en, this message translates to:
  /// **'This address no longer exists.'**
  String get addressNotFound;

  /// Error when access to a saved address is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this address.'**
  String get addressAccessDenied;

  /// Fallback error when the user's profile cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get profileLoadFailed;

  /// Fallback error when an update to the profile cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Please try again.'**
  String get profileSaveFailed;

  /// Error when access to a profile is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this profile.'**
  String get profileAccessDenied;

  /// Error when the app cannot find the user's profile.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be found.'**
  String get profileNotFound;

  /// Error when an address is rejected as invalid.
  ///
  /// In en, this message translates to:
  /// **'Check the required fields and two-letter country code.'**
  String get invalidAddress;

  /// Fallback error when the entered coupon cannot be checked.
  ///
  /// In en, this message translates to:
  /// **'Could not check the coupon. Please try again.'**
  String get couponCheckFailed;

  /// Fallback error when the cart contents cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load your cart. Please try again.'**
  String get cartLoadFailed;

  /// Fallback error when a cart update fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update your cart. Please try again.'**
  String get cartUpdateFailed;

  /// Error when access to the cart is restricted.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this cart.'**
  String get cartAccessDenied;

  /// Error when a cart or coupon change prevents starting the payment.
  ///
  /// In en, this message translates to:
  /// **'Your cart or coupon changed. Refresh the cart and reapply your coupon.'**
  String get cartChangedBeforePayment;

  /// Error when the payment attempt fails.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Please try again.'**
  String get paymentFailed;

  /// Error when the payment process cannot start.
  ///
  /// In en, this message translates to:
  /// **'Could not start payment. Please try again.'**
  String get paymentStartFailed;

  /// Error when starting payment times out.
  ///
  /// In en, this message translates to:
  /// **'Payment took too long to start. Please try again.'**
  String get paymentStartTimedOut;

  /// Payment error when the applied coupon is no longer valid for the cart.
  ///
  /// In en, this message translates to:
  /// **'This coupon is no longer valid for your cart. Remove it or apply another code.'**
  String get paymentInvalidCoupon;

  /// Payment error when the amount after discounts is below or above the supported USD limits.
  ///
  /// In en, this message translates to:
  /// **'The payment total must be between \$0.50 and \$999,999.99 after discounts.'**
  String get paymentAmountOutOfRange;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'pl': return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
