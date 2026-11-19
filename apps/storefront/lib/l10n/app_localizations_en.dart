// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lenvilo';

  @override
  String get homeLabel => 'Home';

  @override
  String get storeTabLabel => 'Store';

  @override
  String get wishlistLabel => 'Wishlist';

  @override
  String get profileTabLabel => 'Profile';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving...';

  @override
  String get edit => 'Edit';

  @override
  String get remove => 'Remove';

  @override
  String get browseProducts => 'Browse products';

  @override
  String get enterFullNameError => 'Enter your full name.';

  @override
  String get signInAgain => 'Please sign in again.';

  @override
  String get networkErrorRetry => 'Check your internet connection and try again.';

  @override
  String get sessionCheckFailed => 'Could not check your session. Please try again.';

  @override
  String get onboardingDiscoverTitle => 'Discover your next favorite';

  @override
  String get onboardingDiscoverDescription => 'Explore new arrivals and find everyday essentials that fit your style.';

  @override
  String get onboardingRefreshTitle => 'Step into something new';

  @override
  String get onboardingRefreshDescription => 'Refresh your rotation with standout picks for wherever the day takes you.';

  @override
  String get onboardingFavoritesTitle => 'Make it yours';

  @override
  String get onboardingFavoritesDescription => 'Discover pieces you love and save your favorites for your next visit.';

  @override
  String get signInLoading => 'Loading...';

  @override
  String continueWithProvider(String providerName) {
    return 'Continue with $providerName';
  }

  @override
  String get appSettings => 'App settings';

  @override
  String get themeLabel => 'Theme';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageSpanish => 'Español';

  @override
  String get autoplayBanners => 'Autoplay banners';

  @override
  String get autoplayBannersDescription => 'Rotate home banners automatically';

  @override
  String get aboutLenvilo => 'About Lenvilo';

  @override
  String get aboutLenviloSubtitle => 'App information and open-source licenses';

  @override
  String get selectTheme => 'Select theme';

  @override
  String get selectLanguage => 'Select language';

  @override
  String aboutCopyright(int year) {
    return '© $year Lenvilo';
  }

  @override
  String get aboutLenviloDescription => 'Discover new arrivals, save your favorites, and find everyday essentials with Lenvilo.';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get wishlistEmpty => 'Your wishlist is empty. Tap a heart to save a product.';

  @override
  String get searchProducts => 'Search products';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No products match your search.';

  @override
  String get noProducts => 'No products available yet.';

  @override
  String get noCategoryProducts => 'No products in this category yet.';

  @override
  String get productTitle => 'Product';

  @override
  String get productNotFound => 'Product not found';

  @override
  String get productUnavailable => 'This product is unavailable.';

  @override
  String get back => 'Back';

  @override
  String discountBadge(int percentage) {
    return '$percentage% OFF';
  }

  @override
  String get stockLabel => 'Stock: ';

  @override
  String get inStock => 'In stock';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get productDescription => 'Description';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String get addingToCart => 'Adding...';

  @override
  String get loadingCart => 'Loading cart...';

  @override
  String get retryLoadingCart => 'Retry loading cart';

  @override
  String get addToBag => 'Add to bag';

  @override
  String get retryLoadingWishlist => 'Retry loading wishlist';

  @override
  String get removeFromWishlist => 'Remove from wishlist';

  @override
  String get addToWishlist => 'Add to wishlist';

  @override
  String get allCategories => 'All';

  @override
  String get verifiedBrand => 'Verified brand';

  @override
  String get latestProducts => 'Latest Products';

  @override
  String get viewAll => 'View all';

  @override
  String get accountDetails => 'Account details';

  @override
  String get fullName => 'Full name';

  @override
  String get genderLabel => 'Gender';

  @override
  String get notSet => 'Not set';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get otherGender => 'Other';

  @override
  String get preferNotToSay => 'Prefer not to say';

  @override
  String get addressesTitle => 'Addresses';

  @override
  String get addNewAddress => 'Add new address';

  @override
  String get deleteAddress => 'Delete address';

  @override
  String get noSavedAddresses => 'No saved addresses yet.';

  @override
  String get selectAddressTitle => 'Select Address';

  @override
  String get selectAddressAction => 'Select address';

  @override
  String get noSavedShippingAddresses => 'No saved addresses yet. Add one in Profile settings.';

  @override
  String get yourFavorites => 'Your favorites';

  @override
  String get savedFinds => 'Saved finds';

  @override
  String get yourCart => 'Your cart';

  @override
  String get settingsSection => 'Settings';

  @override
  String get savedAddresses => 'Saved addresses';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get storeHome => 'Store home';

  @override
  String get reviewCheckout => 'Review checkout';

  @override
  String get signOut => 'Sign out';

  @override
  String get welcome => 'Welcome!';

  @override
  String welcomeByName(String firstName) {
    return 'Welcome, $firstName!';
  }

  @override
  String get genderUpdated => 'Gender updated.';

  @override
  String get editGender => 'Edit gender';

  @override
  String get addressSaved => 'Address saved.';

  @override
  String get addAddress => 'Add address';

  @override
  String get editAddress => 'Edit address';

  @override
  String get addressName => 'Name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get street => 'Street';

  @override
  String get postalCode => 'Postal code';

  @override
  String get apartment => 'Apartment, suite, etc.';

  @override
  String get city => 'City';

  @override
  String get addressState => 'State';

  @override
  String get country => 'Country';

  @override
  String get countryCodeError => 'Enter a two-letter country code.';

  @override
  String requiredAddressField(String field) {
    return 'Enter $field.';
  }

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get editFullName => 'Edit full name';

  @override
  String get enterFullNameHint => 'Enter your full name';

  @override
  String get myCart => 'My cart';

  @override
  String get loadingCartSemantics => 'Loading cart';

  @override
  String checkoutWithTotal(String total) {
    return 'Checkout $total';
  }

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptyDescription => 'Add products to your cart to get started.';

  @override
  String get orderReview => 'Order review';

  @override
  String appliedCoupon(String code, int percentage) {
    return '$code: $percentage% off matching product';
  }

  @override
  String get preparingPayment => 'Preparing payment...';

  @override
  String get finishingCheckout => 'Finishing checkout...';

  @override
  String get paidCartNotCleared => 'Payment succeeded, but your cart could not be cleared. Remove the purchased items before paying again.';

  @override
  String get invalidCouponCode => 'This coupon code is not valid.';

  @override
  String get couponProductMissing => 'This coupon applies to a product that is not in your cart.';

  @override
  String get couponProductRemoved => 'The coupon product is no longer in your cart.';

  @override
  String get missingShippingAddress => 'Add a shipping address in Profile settings before paying.';

  @override
  String get paymentCompletionFailed => 'Could not complete payment. Please try again.';

  @override
  String get checkoutUnknownError => 'Something went wrong. Please try again.';

  @override
  String get promoCodeHint => 'Have a promo code? Enter here';

  @override
  String get checkingCoupon => 'Checking...';

  @override
  String get applyCoupon => 'Apply';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get couponDiscount => 'Coupon discount';

  @override
  String get shipping => 'Shipping';

  @override
  String get freeShipping => 'Free';

  @override
  String taxWithRate(int percentage) {
    return 'Tax ($percentage%)';
  }

  @override
  String get orderTotal => 'Order total';

  @override
  String get payWithCard => 'Pay with card';

  @override
  String get itemTotal => 'Item total';

  @override
  String unitPrice(String price) {
    return '$price each';
  }

  @override
  String get removeFromCart => 'Remove from cart';

  @override
  String get paymentConfirmation => 'Payment confirmation';

  @override
  String get paymentSuccessful => 'Your payment was successful';

  @override
  String get thankYouForShopping => 'Thank you for shopping with Lenvilo.';

  @override
  String get continueShopping => 'Continue shopping';

  @override
  String get orderSummary => 'Order summary';

  @override
  String couponWithCode(String code) {
    return 'Coupon ($code)';
  }

  @override
  String get tax => 'Tax';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get receiptDate => 'Date';

  @override
  String get shippingTo => 'Shipping to';

  @override
  String quantitySemantics(int quantity) {
    return 'Quantity: $quantity';
  }

  @override
  String get shippingAddress => 'Shipping address';

  @override
  String get changeShippingAddressButton => 'Change';

  @override
  String get changeShippingAddress => 'Change shipping address';

  @override
  String get loadingAddresses => 'Loading addresses';

  @override
  String get noShippingAddress => 'No shipping address yet. Add one in Profile settings.';

  @override
  String get confirmEmailBeforeSignIn => 'Please confirm your email before signing in.';

  @override
  String get accountDisabled => 'This account has been disabled.';

  @override
  String get tooManySignInAttempts => 'Too many attempts. Try again later.';

  @override
  String get signInNetworkError => 'Check your internet connection.';

  @override
  String get signInProviderUnavailable => 'This sign-in provider is currently unavailable.';

  @override
  String get signInFailed => 'Could not sign in. Try again.';

  @override
  String get settingsSaveFailed => 'Could not save settings on this device. Try again.';

  @override
  String get settingsUpdateFailed => 'Could not update settings. Try again.';

  @override
  String get bannerAccessDenied => 'You do not have permission to view these banners.';

  @override
  String get bannerLoadFailed => 'Could not load banners. Please try again.';

  @override
  String get categoryAccessDenied => 'You do not have permission to view these categories.';

  @override
  String get categoryLoadFailed => 'Could not load categories. Please try again.';

  @override
  String get productAccessDenied => 'You do not have permission to view these products.';

  @override
  String get productLoadFailed => 'Could not load products. Please try again.';

  @override
  String get wishlistAccessDenied => 'You do not have permission to access this wishlist.';

  @override
  String get wishlistLoadFailed => 'Could not load your wishlist. Please try again.';

  @override
  String get wishlistUpdateFailed => 'Could not update your wishlist. Please try again.';

  @override
  String get addressLoadFailed => 'Could not load your addresses. Please try again.';

  @override
  String get addressSaveFailed => 'Could not save your address. Please try again.';

  @override
  String get addressDeleteFailed => 'Could not remove your address. Please try again.';

  @override
  String get addressNotFound => 'This address no longer exists.';

  @override
  String get addressAccessDenied => 'You do not have permission to access this address.';

  @override
  String get profileLoadFailed => 'Could not load your profile. Please try again.';

  @override
  String get profileSaveFailed => 'Could not save your profile. Please try again.';

  @override
  String get profileAccessDenied => 'You do not have permission to access this profile.';

  @override
  String get profileNotFound => 'Your profile could not be found.';

  @override
  String get invalidAddress => 'Check the required fields and two-letter country code.';

  @override
  String get couponCheckFailed => 'Could not check the coupon. Please try again.';

  @override
  String get cartLoadFailed => 'Could not load your cart. Please try again.';

  @override
  String get cartUpdateFailed => 'Could not update your cart. Please try again.';

  @override
  String get cartAccessDenied => 'You do not have permission to access this cart.';

  @override
  String get cartChangedBeforePayment => 'Your cart or coupon changed. Refresh the cart and reapply your coupon.';

  @override
  String get paymentFailed => 'Payment failed. Please try again.';

  @override
  String get paymentStartFailed => 'Could not start payment. Please try again.';

  @override
  String get paymentStartTimedOut => 'Payment took too long to start. Please try again.';

  @override
  String get paymentInvalidCoupon => 'This coupon is no longer valid for your cart. Remove it or apply another code.';

  @override
  String get paymentAmountOutOfRange => 'The payment total must be between \$0.50 and \$999,999.99 after discounts.';
}
