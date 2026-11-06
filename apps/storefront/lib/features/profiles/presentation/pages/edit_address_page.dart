import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/addresses/addresses_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_radius.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditAddressPage extends StatelessWidget {
  final UserAddress? address;

  const EditAddressPage({super.key, this.address});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>().state;
    if (session is! SessionAuthenticated) return const SizedBox.shrink();

    return BlocProvider(
      create: (context) => AddressesCubit(
        addressRepository: context.read<AddressRepository>(),
        userId: session.profile.id,
      ),
      child: EditAddressView(address: address),
    );
  }
}

class EditAddressView extends StatefulWidget {
  final UserAddress? address;

  const EditAddressView({super.key, this.address});

  @override
  State<EditAddressView> createState() => _EditAddressViewState();
}

class _EditAddressViewState extends State<EditAddressView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _street;
  late final TextEditingController _line2;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _postalCode;
  late final TextEditingController _country;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _name = TextEditingController(text: address?.recipientName);
    _phone = TextEditingController(text: address?.phoneNumber);
    _street = TextEditingController(text: address?.addressLine1);
    _line2 = TextEditingController(text: address?.addressLine2);
    _city = TextEditingController(text: address?.city);
    _state = TextEditingController(text: address?.state);
    _postalCode = TextEditingController(text: address?.postalCode);
    _country = TextEditingController(text: address?.countryCode);
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _phone,
      _street,
      _line2,
      _city,
      _state,
      _postalCode,
      _country,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<AddressesCubit, AddressesState>(
      listener: (context, state) {
        if (state.isSaving) {
          EasyLoading.show(
            status: 'Saving...',
            maskType: EasyLoadingMaskType.black,
          );
        } else if (state.savedAddress != null) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            'Address saved.',
            replacePrevious: true,
          );
          context.pop<UserAddress>(state.savedAddress);
        } else if (state.error != null) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            ProfileFailureMessageMapper.forAddressSave(state.error!),
            type: SnackBarType.error,
            replacePrevious: true,
          );
        }
      },
      builder: (context, state) {
        final isSaving = state.isSaving;
        return PopScope<UserAddress>(
          canPop: !isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                widget.address == null ? 'Add address' : 'Edit address',
              ),
              backgroundColor: colors.surface,
              foregroundColor: colors.onSurface,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  onPressed: isSaving ? null : () => context.pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Gap(AppSpacing.sm),
                        _field(
                          controller: _name,
                          label: 'Name',
                          icon: Icons.person_outline,
                          isSaving: isSaving,
                          autofillHints: const [AutofillHints.name],
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _phone,
                          label: 'Phone number',
                          icon: Icons.phone_android_outlined,
                          isSaving: isSaving,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                        ),
                        const Gap(AppSpacing.lg),
                        _pair(
                          _field(
                            controller: _street,
                            label: 'Street',
                            icon: Icons.location_on_outlined,
                            isSaving: isSaving,
                            autofillHints: const [
                              AutofillHints.streetAddressLine1,
                            ],
                          ),
                          _field(
                            controller: _postalCode,
                            label: 'Postal code',
                            icon: Icons.markunread_mailbox_outlined,
                            isSaving: isSaving,
                            optional: true,
                            autofillHints: const [AutofillHints.postalCode],
                          ),
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _line2,
                          label: 'Apartment, suite, etc.',
                          icon: Icons.apartment_outlined,
                          isSaving: isSaving,
                          optional: true,
                          autofillHints: const [
                            AutofillHints.streetAddressLine2,
                          ],
                        ),
                        const Gap(AppSpacing.lg),
                        _pair(
                          _field(
                            controller: _city,
                            label: 'City',
                            icon: Icons.location_city_outlined,
                            isSaving: isSaving,
                            autofillHints: const [AutofillHints.addressCity],
                          ),
                          _field(
                            controller: _state,
                            label: 'State',
                            icon: Icons.map_outlined,
                            isSaving: isSaving,
                            optional: true,
                            autofillHints: const [AutofillHints.addressState],
                          ),
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _country,
                          label: 'Country',
                          icon: Icons.public_outlined,
                          isSaving: isSaving,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.done,
                          validator: (value) =>
                              RegExp(r'^[A-Za-z]{2}$')
                                  .hasMatch(value?.trim() ?? '')
                              ? null
                              : 'Enter a two-letter country code.',
                        ),
                        const Gap(AppSpacing.xl),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          onPressed: isSaving ? null : _saveAddress,
                          child: Text(isSaving ? 'Saving...' : 'Save'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pair(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 320 ||
          MediaQuery.textScalerOf(context).scale(1) > 1.3) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const Gap(AppSpacing.lg), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const Gap(AppSpacing.lg),
          Expanded(child: second),
        ],
      );
    },
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isSaving,
    bool optional = false,
    TextInputType keyboardType = TextInputType.streetAddress,
    TextCapitalization textCapitalization = TextCapitalization.words,
    TextInputAction textInputAction = TextInputAction.next,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
  }) {
    final colors = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return TextFormField(
      controller: controller,
      enabled: !isSaving,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        hintText: label,
        errorMaxLines: 3,
        prefixIcon: Icon(icon, color: colors.onSurfaceVariant),
        filled: true,
        fillColor: colors.surfaceContainer,
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      validator:
          validator ??
          (value) => optional || (value?.trim().isNotEmpty ?? false)
              ? null
              : 'Enter ${label.toLowerCase()}.',
      onFieldSubmitted: textInputAction == TextInputAction.done
          ? (_) => _saveAddress()
          : null,
    );
  }

  void _saveAddress() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AddressesCubit>().saveAddress(
      UserAddress(
        id: widget.address?.id,
        recipientName: _name.text,
        phoneNumber: _phone.text,
        addressLine1: _street.text,
        addressLine2: _line2.text,
        city: _city.text,
        state: _state.text,
        postalCode: _postalCode.text,
        countryCode: _country.text,
      ),
    );
  }
}
