import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/app_routing.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/addresses/addresses_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_message_view.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>().state;
    if (session is! SessionAuthenticated) return const SizedBox.shrink();
    return BlocProvider(
      create: (context) => AddressesCubit(
        addressRepository: context.read<AddressRepository>(),
        userId: session.profile.id,
      )..loadAddresses(),
      child: const _AddressesView(),
    );
  }
}

class _AddressesView extends StatelessWidget {
  const _AddressesView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).addressesTitle)),
    body: SafeArea(
      child: BlocConsumer<AddressesCubit, AddressesState>(
        listener: (context, state) {
          if (state is! AddressDeleteFailure) {
            return;
          }
          AppSnackBar.showSnackBar(
            context,
            ProfileFailureMessageMapper.forAddressDelete(
              AppLocalizations.of(context),
              state.code,
            ),
            type: SnackBarType.error,
          );
        },
        builder: (context, state) {
          if (state is AddressesLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AddressesFailure) {
            final error = state.code;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: AppMessageView(
                  message: ProfileFailureMessageMapper.forAddressLoad(
                    AppLocalizations.of(context),
                    error,
                  ),
                  onRetry: context.read<AddressesCubit>().loadAddresses,
                  padding: EdgeInsets.zero,
                ),
              ),
            );
          }
          final addresses = state.addresses;
          final isDeleting = state is AddressDeleting;
          if (addresses.isEmpty) return _buildEmpty(context);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              for (final address in addresses) ...[
                AppTile(
                  title: address.recipientName,
                  subtitle:
                      '${address.phoneNumber}\n${address.formattedAddress}',
                  trailing: _buildDeleteButton(context, address, isDeleting),
                  onPressed: isDeleting
                      ? null
                      : () => _editAddress(context, address),
                ),
                const Gap(AppSpacing.lg),
              ],
              FilledButton(
                onPressed: isDeleting ? null : () => _editAddress(context),
                child: Text(AppLocalizations.of(context).addNewAddress),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _buildDeleteButton(
    BuildContext context,
    UserAddress address,
    bool isDeleting,
  ) {
    final addressId = address.id;
    return IconButton(
      tooltip: AppLocalizations.of(context).deleteAddress,
      color: Theme.of(context).colorScheme.error,
      onPressed: isDeleting || addressId == null
          ? null
          : () => context.read<AddressesCubit>().deleteAddress(addressId),
      icon: const Icon(AppIcons.delete, size: AppIconSizes.large),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.address,
              size: AppIconSizes.hero,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const Gap(AppSpacing.lg),
            Text(
              AppLocalizations.of(context).noSavedAddresses,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.xl),
            FilledButton(
              onPressed: () => _editAddress(context),
              child: Text(AppLocalizations.of(context).addNewAddress),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editAddress(
    BuildContext context, [
    UserAddress? address,
  ]) async {
    final cubit = context.read<AddressesCubit>();
    final saved = await context.pushNamed<UserAddress>(
      AppRoute.editAddress.name,
      extra: address,
    );
    if (context.mounted && saved != null) await cubit.loadAddresses();
  }
}
