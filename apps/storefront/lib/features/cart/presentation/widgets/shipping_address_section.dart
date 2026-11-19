import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/addresses/addresses_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/features/profiles/presentation/widgets/address_selection_sheet.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class ShippingAddressSection extends StatelessWidget {
  final ValueChanged<UserAddress?> onChanged;

  const ShippingAddressSection({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>().state;
    if (session is! SessionAuthenticated) return const SizedBox.shrink();
    return BlocProvider(
      create: (context) => AddressesCubit(
        addressRepository: context.read<AddressRepository>(),
        userId: session.profile.id,
      )..loadAddresses(),
      child: _ShippingAddressView(onChanged: onChanged),
    );
  }
}

class _ShippingAddressView extends StatefulWidget {
  final ValueChanged<UserAddress?> onChanged;

  const _ShippingAddressView({required this.onChanged});

  @override
  State<_ShippingAddressView> createState() => _ShippingAddressViewState();
}

class _ShippingAddressViewState extends State<_ShippingAddressView> {
  UserAddress? _selectedAddress;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AddressesCubit, AddressesState>(
        listener: (context, state) {
          if (state is AddressesLoaded || state is AddressesFailure) {
            widget.onChanged(_selectedAddress ?? state.addresses.firstOrNull);
          }
        },
        builder: (context, state) {
          final theme = Theme.of(context);
          final address = _selectedAddress ?? state.addresses.firstOrNull;
          final isLoading = state is AddressesLoading;
          final error = state is AddressesFailure ? state.code : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).shippingAddress,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  TextButton(
                    onPressed: isLoading ? null : () => _changeAddress(address),
                    child: Text(
                      AppLocalizations.of(context).changeShippingAddressButton,
                      semanticsLabel: AppLocalizations.of(context)
                          .changeShippingAddress,
                    ),
                  ),
                ],
              ),
              const Gap(AppSpacing.sm),
              if (isLoading)
                LinearProgressIndicator(
                  semanticsLabel: AppLocalizations.of(context).loadingAddresses,
                )
              else if (error != null && address == null) ...[
                Text(
                  ProfileFailureMessageMapper.forAddressLoad(
                    AppLocalizations.of(context),
                    error,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: context.read<AddressesCubit>().loadAddresses,
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ),
              ] else if (address == null)
                Text(AppLocalizations.of(context).noShippingAddress)
              else ...[
                Text(address.recipientName, style: theme.textTheme.bodyMedium),
                const Gap(AppSpacing.md),
                _addressLine(AppIcons.phone, address.phoneNumber),
                const Gap(AppSpacing.md),
                _addressLine(AppIcons.address, address.formattedAddress),
              ],
            ],
          );
        },
      );

  Widget _addressLine(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        size: AppIconSizes.small,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const Gap(AppSpacing.md),
      Expanded(
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );

  Future<void> _changeAddress(UserAddress? currentAddress) async {
    final address = await AddressSelectionSheet.show(
      context,
      selectedId: currentAddress?.id,
    );
    if (mounted && address != null) {
      setState(() => _selectedAddress = address);
      widget.onChanged(address);
    }
  }
}
