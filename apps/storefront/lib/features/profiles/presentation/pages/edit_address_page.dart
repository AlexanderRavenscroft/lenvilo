import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:storefront/features/profiles/presentation/cubits/edit_address/edit_address_cubit.dart';
import 'package:storefront/features/profiles/presentation/profile_failure_message_mapper.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/shared/widgets/app_snack_bar.dart';
import 'package:storefront/theme/app_icons.dart';
import 'package:storefront/theme/app_spacing.dart';

class EditAddressPage extends StatelessWidget {
  final UserAddress? address;

  const EditAddressPage({super.key, this.address});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>().state;
    if (session is! SessionAuthenticated) return const SizedBox.shrink();

    return BlocProvider(
      create: (context) => EditAddressCubit(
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
  bool _hasSubmitted = false;
  late final TextEditingController _recipientNameController;
  late final TextEditingController _phoneNumberController;
  late final TextEditingController _addressLine1Controller;
  late final TextEditingController _addressLine2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _regionController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryCodeController;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _recipientNameController = TextEditingController(
      text: address?.recipientName,
    );
    _phoneNumberController = TextEditingController(text: address?.phoneNumber);
    _addressLine1Controller = TextEditingController(
      text: address?.addressLine1,
    );
    _addressLine2Controller = TextEditingController(
      text: address?.addressLine2,
    );
    _cityController = TextEditingController(text: address?.city);
    _regionController = TextEditingController(text: address?.state);
    _postalCodeController = TextEditingController(text: address?.postalCode);
    _countryCodeController = TextEditingController(text: address?.countryCode);
  }

  @override
  void dispose() {
    for (final controller in [
      _recipientNameController,
      _phoneNumberController,
      _addressLine1Controller,
      _addressLine2Controller,
      _cityController,
      _regionController,
      _postalCodeController,
      _countryCodeController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditAddressCubit, EditAddressState>(
      listener: (context, state) {
        if (state is EditAddressSaving) {
          EasyLoading.show(
            status: AppLocalizations.of(context).saving,
            maskType: EasyLoadingMaskType.black,
          );
        } else if (state is EditAddressSuccess) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            AppLocalizations.of(context).addressSaved,
          );
          context.pop<UserAddress>(state.address);
        } else if (state is EditAddressFailure) {
          EasyLoading.dismiss();
          AppSnackBar.showSnackBar(
            context,
            ProfileFailureMessageMapper.forAddressSave(
              AppLocalizations.of(context),
              state.code,
            ),
            type: SnackBarType.error,
          );
        }
      },
      builder: (context, state) {
        final isSaving = state is EditAddressSaving;
        return PopScope<UserAddress>(
          canPop: !isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                widget.address == null
                    ? AppLocalizations.of(context).addAddress
                    : AppLocalizations.of(context).editAddress,
              ),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  onPressed: isSaving ? null : () => context.pop(),
                  tooltip: AppLocalizations.of(context).close,
                  icon: const Icon(AppIcons.close),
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
                  autovalidateMode: _hasSubmitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          controller: _recipientNameController,
                          label: AppLocalizations.of(context).addressName,
                          icon: AppIcons.profile,
                          isSaving: isSaving,
                          autofillHints: const [AutofillHints.name],
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _phoneNumberController,
                          label: AppLocalizations.of(context).phoneNumber,
                          icon: AppIcons.phone,
                          isSaving: isSaving,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                        ),
                        const Gap(AppSpacing.lg),
                        _pair(
                          _field(
                            controller: _addressLine1Controller,
                            label: AppLocalizations.of(context).street,
                            icon: AppIcons.address,
                            isSaving: isSaving,
                            autofillHints: const [
                              AutofillHints.streetAddressLine1,
                            ],
                          ),
                          _field(
                            controller: _postalCodeController,
                            label: AppLocalizations.of(context).postalCode,
                            icon: AppIcons.postalCode,
                            isSaving: isSaving,
                            optional: true,
                            autofillHints: const [AutofillHints.postalCode],
                          ),
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _addressLine2Controller,
                          label: AppLocalizations.of(context).apartment,
                          icon: AppIcons.apartment,
                          isSaving: isSaving,
                          optional: true,
                          autofillHints: const [
                            AutofillHints.streetAddressLine2,
                          ],
                        ),
                        const Gap(AppSpacing.lg),
                        _pair(
                          _field(
                            controller: _cityController,
                            label: AppLocalizations.of(context).city,
                            icon: AppIcons.city,
                            isSaving: isSaving,
                            autofillHints: const [AutofillHints.addressCity],
                          ),
                          _field(
                            controller: _regionController,
                            label: AppLocalizations.of(context).addressState,
                            icon: AppIcons.region,
                            isSaving: isSaving,
                            optional: true,
                            autofillHints: const [AutofillHints.addressState],
                          ),
                        ),
                        const Gap(AppSpacing.lg),
                        _field(
                          controller: _countryCodeController,
                          label: AppLocalizations.of(context).country,
                          icon: AppIcons.country,
                          isSaving: isSaving,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.done,
                          validator: (value) =>
                              RegExp(r'^[A-Za-z]{2}$')
                                  .hasMatch(value?.trim() ?? '')
                              ? null
                              : AppLocalizations.of(context).countryCodeError,
                        ),
                        const Gap(AppSpacing.xl),
                        FilledButton(
                          onPressed: isSaving ? null : _saveAddress,
                          child: Text(
                            isSaving
                                ? AppLocalizations.of(context).saving
                                : AppLocalizations.of(context).save,
                          ),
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
      ),
      validator:
          validator ??
          (value) => optional || (value?.trim().isNotEmpty ?? false)
              ? null
              : AppLocalizations.of(context)
                    .requiredAddressField(label.toLowerCase()),
      onFieldSubmitted: textInputAction == TextInputAction.done
          ? (_) => _saveAddress()
          : null,
    );
  }

  void _saveAddress() {
    if (!_hasSubmitted) setState(() => _hasSubmitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<EditAddressCubit>().saveAddress(
      UserAddress(
        id: widget.address?.id,
        recipientName: _recipientNameController.text,
        phoneNumber: _phoneNumberController.text,
        addressLine1: _addressLine1Controller.text,
        addressLine2: _addressLine2Controller.text,
        city: _cityController.text,
        state: _regionController.text,
        postalCode: _postalCodeController.text,
        countryCode: _countryCodeController.text,
      ),
    );
  }
}
