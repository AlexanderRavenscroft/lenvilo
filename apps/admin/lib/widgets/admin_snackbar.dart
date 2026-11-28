import 'dart:async';

import 'package:admin/theme/app_radius.dart';
import 'package:admin/theme/app_spacing.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class AdminSnackbar extends StatefulWidget {
  final Widget child;

  const AdminSnackbar({super.key, required this.child});

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    context.findAncestorStateOfType<_AdminSnackbarState>()!._show(
      message,
      isError: isError,
    );
  }

  @override
  State<AdminSnackbar> createState() => _AdminSnackbarState();
}

class _AdminSnackbarState extends State<AdminSnackbar> {
  Timer? _timer;
  ({String message, bool isError})? _notice;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (notice != null)
          IgnorePointer(
            child: SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.lg),
              child: Align(
                alignment: kIsWeb
                    ? Alignment.topCenter
                    : Alignment.bottomCenter,
                child: _buildNotice(notice.message, notice.isError),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNotice(String message, bool isError) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.surfaceContainerLowest,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.md,
              children: [
                Icon(
                  isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: isError ? colors.error : colors.primary,
                ),
                Flexible(child: Text(message)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _show(String message, {required bool isError}) {
    _timer?.cancel();
    setState(() => _notice = (message: message, isError: isError));
    _timer = Timer(const Duration(seconds: 4), () {
      setState(() => _notice = null);
    });
  }
}
