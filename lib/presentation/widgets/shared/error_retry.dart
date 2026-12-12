import 'package:cinemapedia_app/config/utils/data_response.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The error of a section that failed to load, with a button to try again.
class ErrorRetry extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;

  const ErrorRetry({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final message = error is DataException && error.message != null
        ? error.message!
        : 'unexpectedError'.tr();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
