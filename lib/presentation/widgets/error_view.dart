import 'package:flutter/material.dart';

import '../../core/errors.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, title) = _categorize(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              _messageOf(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  (IconData, String) _categorize(Object error) {
    return switch (error) {
      NetworkException() => (Icons.wifi_off, 'No internet'),
      ApiException() => (Icons.cloud_off, 'API error'),
      UnknownException() => (Icons.help_outline, 'Unknown error'),
      _ => (Icons.error_outline, 'Error'),
    };
  }

  String _messageOf(Object error) {
    if (error is NotesException) return error.message;
    return error.toString();
  }
}
