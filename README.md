<a id="readme-top"></a>

<div align="center">
	<a href="https://github.com/AlexanderRavenscroft/lenvilo">
		<img src="docs/assets/app-icon.png" alt="Lenvilo logo" width="80" height="80">
	</a>

  <h3 align="center">Lenvilo</h3>

  <p align="center">
    	A Flutter portfolio project spanning a mobile storefront, a web admin panel, and Stripe test checkout.
    	<br />
    	<a href="#about-the-project">Project Overview</a>
    	&middot;
    	<a href="#usage">Usage</a>
  </p>
</div>

<br>
<img src="docs/assets/readme-banner.png" alt="Lenvilo storefront and admin panel banner" width="100%">

<details>
	<summary>Table of Contents</summary>
	<ol>
		<li><a href="#about-the-project">About the Project</a></li>
		<li><a href="#built-with">Built With</a></li>
		<li><a href="#getting-started">Getting Started</a></li>
		<li><a href="#usage">Usage</a></li>
		<li><a href="#how-the-project-works">How the Project Works</a></li>
		<li><a href="#license">License</a></li>
		<li><a href="#contact">Contact</a></li>
		<li><a href="#acknowledgments">Acknowledgments</a></li>
	</ol>
</details>

## About the Project

### The Challenge

I wanted to build both sides of an online shop as a solo Flutter project. The challenge was to make a mobile storefront and a web admin panel work with the same catalog while handling two different sign-in flows and carrying a purchase from cart to fulfillment.

### What I Accomplished

- **Built the Android and iOS storefront.** Customers sign in with Google or Facebook, search and filter products, save items to a wishlist, manage shipping addresses, and build a cart. The storefront supports English, Polish, and Spanish, with local preferences for theme, language, and banner autoplay.
- **Built a web admin panel backed by the same catalog.** An admin can manage products, categories, brands, home banners, and promo codes. Catalog changes are reflected in the storefront, and admins can review paid orders and update their fulfillment status.
- **Connected checkout to Stripe in test mode.** The storefront validates the shipping address and coupon, compares its expected total with the amount returned by a Supabase Edge Function, and presents Stripe PaymentSheet. A successful test payment produces a receipt, and paid orders are visible in the admin panel.
- **Kept app state and data access separate.** Cubits manage state, repositories handle persistence, and GoRouter handles navigation. Shared Dart packages hold catalog models and logging used by both apps.

> **Demo availability.** Lenvilo's hosted backend is on the Supabase Free plan. Supabase can automatically pause Free projects that see too little database activity over seven days, so expect the demo to pause between uses. While paused, sign-in, live data, and checkout are unavailable. The project owner can restore access by selecting **Resume project** in the Supabase Dashboard. [Supabase project pausing](https://supabase.com/docs/guides/platform/free-project-pausing)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Built With

- [![Flutter][Flutter-badge]][Flutter-url] and [![Dart][Dart-badge]][Dart-url] - application framework and language.
- [![Flutter Bloc][Bloc-badge]][Bloc-url] - state management.
- [![GoRouter][GoRouter-badge]][GoRouter-url] - navigation in both apps and session-based redirects in the storefront.
- [![Supabase][Supabase-badge]][Supabase-url] - database, authentication, and Edge Functions.
- [![Stripe][Stripe-badge]][Stripe-url] - test payments through PaymentSheet.
- [![Shared Preferences][Preferences-badge]][Preferences-url] - local storefront preferences.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting Started

### Prerequisites

- [Git](https://git-scm.com/).
- [Flutter SDK](https://docs.flutter.dev/install) with bundled Dart satisfying `>=3.13.2 <4.0.0`.
- Android SDK and an Android emulator or device for Android development, or macOS with Xcode and an iOS simulator or device for iOS development.
- Chrome for running the admin website locally.
- Access to an active Supabase project configured for Lenvilo. Storefront sign-in requires the configured OAuth providers, and checkout requires the `create-payment` Edge Function and Stripe test credentials.

The storefront targets Android and iOS. The admin panel targets the web.

### Installation

Clone the repository and copy the example configuration to the repository root.

```sh
git clone https://github.com/AlexanderRavenscroft/lenvilo.git
cd lenvilo
cp .env.example .env
```

Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` in `.env` for both apps. For the storefront, also set `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `AUTH_REDIRECT_URL`, and `STRIPE_PUBLISHABLE_KEY`. Register the storefront redirect URL in Supabase and use a Stripe test publishable key. This repository contains the Flutter clients. Running a separate instance requires setting up the Supabase schema, access policies, and server-side payment code separately.

Install dependencies and run the storefront.

```sh
cd apps/storefront
flutter pub get
flutter run
```

If Flutter prompts you to choose a device, select your Android or iOS device or simulator. To run the admin panel, start from the repository root in a separate terminal.

```sh
cd apps/admin
flutter pub get
flutter run -d chrome
```

### Admin Sign-In

If you run the admin panel against your own configured Supabase project, create an email and password user under **Authentication → Users** in the Supabase Dashboard and confirm the email. Set the admin flag from a trusted environment with `supabase.auth.admin.updateUserById(userId, { app_metadata: { is_admin: true } })`, using the new user's ID. Keep the project secret key in that environment. Sign in to the admin panel with the email and password you created. [Supabase Auth Admin API](https://supabase.com/docs/reference/javascript/auth-admin-updateuserbyid)

The screenshots below show the admin panel. To ask about live access, use the contact details at the end of this README.

### Generated Files

From `apps/storefront`, regenerate translations after changing the ARB files in `lib/l10n/`.

```sh
flutter gen-l10n
```

Run the following command from the same directory after changing `flutter_launcher_icons.yaml` or the storefront launcher images.

```sh
dart run flutter_launcher_icons
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

In the storefront, sign in with Google or Facebook to browse the catalog, save products to your wishlist, or add them to your cart. At checkout, you can choose a shipping address, apply a promo code, and use a [Stripe test card](https://docs.stripe.com/testing#cards) to see the receipt.

The admin panel is where you add products, organize them by category and brand, and manage home banners and promo codes. Open **Orders** to review paid orders and update their fulfillment status.

<p align="center">
	<img src="docs/assets/screenshots/admin-home-banners.png" alt="Lenvilo admin home banners" width="100%">
	<img src="docs/assets/screenshots/admin-orders.png" alt="Lenvilo admin orders" width="100%">
	<img src="docs/assets/screenshots/admin-products.png" alt="Lenvilo admin products" width="100%">
</p>

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## How the Project Works

### Project Structure

The storefront groups features such as `store`, `cart`, and `profiles` into `data`, `domain`, and `presentation` layers. The admin panel keeps each feature's page, Cubit, repository, and widgets together and shares editor UI across catalog features.

| Location                                                                                                          | Responsibility                                                                      |
| ----------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| [apps/storefront/lib/main.dart](apps/storefront/lib/main.dart)                                                    | Load configuration, initialize Supabase, and open local preferences.                |
| [apps/storefront/lib/features/](apps/storefront/lib/features/)                                                    | Customer authentication, catalog, wishlist, cart, checkout, profiles, and settings. |
| [apps/storefront/lib/l10n/](apps/storefront/lib/l10n/)                                                            | English, Polish, and Spanish ARB files and generated translations.                  |
| [apps/admin/lib/main.dart](apps/admin/lib/main.dart)                                                              | Load configuration and start the admin website with a Supabase client.              |
| [apps/admin/lib/features/](apps/admin/lib/features/)                                                              | Admin sign-in, catalog and promotion management, and order fulfillment.             |
| [lib/lenvilo_config.dart](lib/lenvilo_config.dart)                                                                | Shared `.env` location and configuration validation for both apps.                  |
| [packages/lenvilo_catalog/](packages/lenvilo_catalog/) and [packages/lenvilo_logging/](packages/lenvilo_logging/) | Shared catalog models and logging.                                                  |
| [apps/storefront/test/](apps/storefront/test/) and [apps/admin/test/](apps/admin/test/)                           | Focused tests for storefront state and checkout, and admin forms and save flows.    |

### Core Mechanics

1. **Authentication and routing.** The storefront's [SessionCubit](apps/storefront/lib/app/session/session_cubit.dart) resolves the customer session and profile, and GoRouter redirects based on that state. The admin panel's [AuthCubit](apps/admin/lib/features/auth/cubits/auth/auth_cubit.dart) verifies the admin flag before the shell shows the management screens.
2. **Catalog and customer data.** [StoreRepositoryImpl](apps/storefront/lib/features/store/data/store_repository_impl.dart) reads products, categories, and banners from Supabase. Storefront repositories persist each customer's wishlist, cart, profile, and addresses. Admin repositories update the catalog and promotions that the storefront reads.
3. **Checkout and orders.** [CheckoutCubit](apps/storefront/lib/features/cart/presentation/cubits/checkout/checkout_cubit.dart) validates the shipping address and coupon and calculates the expected total. [StripePaymentRepository](apps/storefront/lib/features/cart/data/stripe_payment_repository.dart) calls the `create-payment` Edge Function, checks the returned amount and currency, and opens Stripe PaymentSheet. The storefront shows a receipt after payment, and the admin panel reads paid orders from Supabase.
4. **State and preferences.** Widgets observe Cubit state and delegate user actions to Cubits, which call repositories for data. The storefront stores theme and language preferences locally with Shared Preferences.

### Where to Start

- To trace a purchase, start with the [checkout flow](apps/storefront/lib/features/cart/presentation/cubits/checkout/) and then open the [admin orders feature](apps/admin/lib/features/orders/).
- To see how the apps share catalog data, compare the [admin product repository](apps/admin/lib/features/products/products_repository.dart) and the [storefront catalog repository](apps/storefront/lib/features/store/data/store_repository_impl.dart).
- To see how I tested the two flows, start with the [storefront checkout tests](apps/storefront/test/features/cart/checkout_cubit_test.dart) and the [admin catalog save tests](apps/admin/test/widgets/catalog_save_flow_test.dart).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Contact

[Alexander Ravenscroft](https://github.com/AlexanderRavenscroft) - [alex.ravenscroft.dev@gmail.com](mailto:alex.ravenscroft.dev@gmail.com)

Project - [Lenvilo](https://github.com/AlexanderRavenscroft/lenvilo)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Acknowledgments

- [Material Symbols](https://fonts.google.com/icons) - storefront icons.
- [Material Icons](https://api.flutter.dev/flutter/material/Icons-class.html) - admin icons.
- [Online shopping](https://lottiefiles.com/free-animation/online-shopping-4zbJWjfAWB) by Muhammad Tahir - Lottie onboarding animation.
- [Shopping bag](https://lottiefiles.com/free-animation/shopping-bag-WjAOPr7V8K) by Mahendra - Lottie onboarding animation.
- [Tourists on the road](https://lottiefiles.com/free-animation/tourists-on-the-road-YaBjdnFQAA) by Md. Imam Hossain - Lottie onboarding animation.
- The Żappka app’s profile screen served as a design reference for Lenvilo’s storefront profile.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

[Flutter-badge]: https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white
[Flutter-url]: https://flutter.dev/
[Dart-badge]: https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white
[Dart-url]: https://dart.dev/
[Bloc-badge]: https://img.shields.io/badge/Flutter_Bloc-1565C0?style=for-the-badge
[Bloc-url]: https://bloclibrary.dev/
[GoRouter-badge]: https://img.shields.io/badge/GoRouter-00796B?style=for-the-badge
[GoRouter-url]: https://pub.dev/packages/go_router
[Supabase-badge]: https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white
[Supabase-url]: https://supabase.com/
[Stripe-badge]: https://img.shields.io/badge/Stripe-635BFF?style=for-the-badge&logo=stripe&logoColor=white
[Stripe-url]: https://stripe.com/
[Preferences-badge]: https://img.shields.io/badge/Shared_Preferences-6A1B9A?style=for-the-badge
[Preferences-url]: https://pub.dev/packages/shared_preferences
