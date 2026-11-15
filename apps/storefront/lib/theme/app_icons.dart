import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

abstract final class AppIcons {
  // Navigation
  static const IconData back = Symbols.arrow_back_rounded;
  static const IconData next = Symbols.chevron_right_rounded;
  static const IconData close = Symbols.close_rounded;
  static const IconData home = Symbols.home_rounded;
  static const IconData store = Symbols.storefront_rounded;
  static const IconData wishlist = Symbols.favorite_rounded;
  static const IconData profile = Symbols.person_rounded;

  // Shopping
  static const IconData cart = Symbols.shopping_bag_rounded;
  static const IconData search = Symbols.search_rounded;
  static const IconData add = Symbols.add_rounded;
  static const IconData remove = Symbols.remove_rounded;
  static const IconData payment = Symbols.credit_card_rounded;
  static const IconData verified = Symbols.verified_rounded;
  static const IconData imageUnavailable = Symbols.image_not_supported_rounded;

  // Actions
  static const IconData delete = Symbols.delete_rounded;

  // Addresses
  static const IconData phone = Symbols.call_rounded;
  static const IconData address = Symbols.location_on_rounded;
  static const IconData postalCode = Symbols.markunread_mailbox_rounded;
  static const IconData apartment = Symbols.apartment_rounded;
  static const IconData city = Symbols.location_city_rounded;
  static const IconData region = Symbols.map_rounded;
  static const IconData country = Symbols.public_rounded;

  // Settings
  static const IconData autoplay = Symbols.autoplay_rounded;
  static const IconData language = Symbols.language_rounded;
  static const IconData themeSystem = Symbols.contrast_rounded;
  static const IconData themeLight = Symbols.light_mode_rounded;
  static const IconData themeDark = Symbols.dark_mode_rounded;

  // Feedback
  static const IconData check = Symbols.check_rounded;
  static const IconData info = Symbols.info_rounded;
  static const IconData error = Symbols.error_rounded;
}

abstract final class AppIconSizes {
  static const double xSmall = 16;
  static const double small = 20;
  static const double medium = 24;
  static const double large = 28;
  static const double xLarge = 36;
  static const double hero = 48;
}
