import 'package:admin/features/auth/auth_repository.dart';
import 'package:admin/features/auth/cubits/login/login_cubit.dart';
import 'package:admin/theme/app_radius.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read<AuthRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final login = context.watch<LoginCubit>().state;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: _form(theme, login),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(ThemeData theme, LoginState login) {
    final submitting = login is LoginSubmitting;
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Image.asset(
                  'assets/lenvilo.png',
                  width: 48,
                  height: 48,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Lenvilo Admin',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            TextFormField(
              controller: _email,
              enabled: !submitting,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: (value) => value?.trim().contains('@') == true
                  ? null
                  : 'Enter your email.',
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _password,
              enabled: !submitting,
              obscureText: _hidePassword,
              enableInteractiveSelection: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  tooltip: _hidePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              validator: (value) =>
                  value?.isNotEmpty == true ? null : 'Enter your password.',
              onFieldSubmitted: (_) => _signIn(),
            ),
            if (login case LoginFailure(:final message)) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: submitting ? null : _signIn,
                child: Text(submitting ? 'Signing in…' : 'Sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signIn() async {
    final login = context.read<LoginCubit>();
    if (login.state is LoginSubmitting || !_formKey.currentState!.validate()) {
      return;
    }
    await login.signIn(email: _email.text, password: _password.text);
  }
}
