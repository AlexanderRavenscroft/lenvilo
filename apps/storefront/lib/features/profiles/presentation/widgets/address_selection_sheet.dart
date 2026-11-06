import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/addresses/addresses_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class AddressSelectionSheet extends StatefulWidget {
  final String? selectedId;

  const AddressSelectionSheet({super.key, this.selectedId});

  static Future<UserAddress?> show(
    BuildContext context, {
    String? selectedId,
  }) => showModalBottomSheet<UserAddress>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (context) {
      final session = context.read<SessionCubit>().state;
      if (session is! SessionAuthenticated) return const SizedBox.shrink();
      return BlocProvider(
        create: (context) => AddressesCubit(
          addressRepository: context.read<AddressRepository>(),
          userId: session.profile.id,
        )..loadAddresses(),
        child: AddressSelectionSheet(selectedId: selectedId),
      );
    },
  );

  @override
  State<AddressSelectionSheet> createState() => _AddressSelectionSheetState();
}

class _AddressSelectionSheetState extends State<AddressSelectionSheet> {
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AddressesCubit, AddressesState>(
        builder: (context, state) {
          final addresses = state.addresses;
          final isLoaded = !state.isLoading && state.error == null;
          final selected = isLoaded ? _selectedAddress(addresses) : null;

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Select Address',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Gap(AppSpacing.sm),
                    Flexible(
                      child: _buildAddresses(state, addresses, selected),
                    ),
                    const Gap(AppSpacing.lg),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      onPressed: selected == null
                          ? null
                          : () => Navigator.of(context).pop(selected),
                      child: const Text('Select address'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _buildAddresses(
    AddressesState state,
    List<UserAddress> addresses,
    UserAddress? selected,
  ) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(heightFactor: 1, child: CircularProgressIndicator()),
      );
    }
    if (state.error != null) {
      final error = state.error!;
      return Center(
        heightFactor: 1,
        child: SingleChildScrollView(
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
    if (addresses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Text(
          'No saved addresses yet. Add one in Profile settings.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return RadioGroup<UserAddress>(
      groupValue: selected,
      onChanged: (address) => setState(() => _selectedId = address?.id),
      child: ListView.separated(
        shrinkWrap: true,
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: addresses.length,
        separatorBuilder: (context, index) => const Gap(AppSpacing.sm),
        itemBuilder: (context, index) {
          final address = addresses[index];
          return RadioListTile<UserAddress>(
            value: address,
            contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            title: Text(
              address.recipientName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            subtitle: Text(
              '${address.phoneNumber}\n${address.formattedAddress}',
            ),
          );
        },
      ),
    );
  }

  UserAddress? _selectedAddress(List<UserAddress> addresses) {
    for (final address in addresses) {
      if (address.id == _selectedId) return address;
    }
    return addresses.firstOrNull;
  }
}
