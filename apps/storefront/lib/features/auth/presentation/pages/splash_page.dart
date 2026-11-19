import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:storefront/app/session/session_cubit.dart';
import 'package:storefront/l10n/app_localizations.dart';
import 'package:storefront/theme/app_spacing.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        return Scaffold(
          body: Center(
            child: state is SessionAuthFailure
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context).sessionCheckFailed,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const Gap(AppSpacing.lg),
                        FilledButton(
                          onPressed: () => context.read<SessionCubit>().retry(),
                          child: Text(AppLocalizations.of(context).tryAgain),
                        ),
                      ],
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
