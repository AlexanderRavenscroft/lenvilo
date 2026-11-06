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
import 'package:storefront/shared/widgets/app_tile.dart';
import 'package:storefront/theme/app_radius.dart';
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
    appBar: AppBar(title: const Text('Addresses')),
    body: SafeArea(
      child: BlocBuilder<AddressesCubit, AddressesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null) {
            final error = state.error!;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ProfileFailureMessageMapper.forAddressLoad(error),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: context.read<AddressesCubit>().loadAddresses,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final addresses = state.addresses;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (addresses.isEmpty) const Text('No saved addresses yet.'),
              for (final address in addresses) ...[
                AppTile(
                  title: address.recipientName,
                  subtitle:
                      '${address.phoneNumber}\n${address.formattedAddress}',
                  trailingLabel: 'Edit',
                  onPressed: () => _editAddress(context, address),
                ),
                const Gap(AppSpacing.lg),
              ],
              if (addresses.isEmpty) const Gap(AppSpacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                onPressed: () => _editAddress(context),
                child: const Text('Add new address'),
              ),
            ],
          );
        },
      ),
    ),
  );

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
