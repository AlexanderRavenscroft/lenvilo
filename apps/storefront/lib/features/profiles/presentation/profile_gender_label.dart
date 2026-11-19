import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/l10n/app_localizations.dart';

extension ProfileGenderLabel on ProfileGender {
  String label(AppLocalizations l10n) => switch (this) {
    ProfileGender.female => l10n.female,
    ProfileGender.male => l10n.male,
    ProfileGender.other => l10n.otherGender,
    ProfileGender.preferNotToSay => l10n.preferNotToSay,
  };
}
