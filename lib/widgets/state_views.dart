import 'package:flutter/material.dart';

import '../services/api_exception.dart';

/// Loading indicator (DH-04).
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Loading countries...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}

/// Error message + Retry button (DH-03).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  IconData get _icon => switch (error.type) {
        ApiErrorType.noInternet || ApiErrorType.timeout => Icons.wifi_off,
        ApiErrorType.invalidKey => Icons.key_off,
        ApiErrorType.quotaReached || ApiErrorType.rateLimited =>
          Icons.hourglass_empty,
        ApiErrorType.serverDown => Icons.cloud_off,
        _ => Icons.error_outline,
      };

  /// Extra tip for the errors the user can fix.
  String? get _hint => switch (error.type) {
        ApiErrorType.invalidKey =>
          'Check RC_API_KEY. On Chrome, add localhost to the allowed origins of your key.',
        ApiErrorType.quotaReached =>
          'The free plan allows 1,000 requests per month.',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = _hint;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (hint != null) ...[
              const SizedBox(height: 8),
              Text(hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the search/filter gives nothing.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.search_off});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
