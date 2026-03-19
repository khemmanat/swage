import 'package:flutter/material.dart';
import '../logging/swage_logger.dart';

final _log = SwageLogger('SwageErrorBoundary');

/// A widget that catches Flutter rendering errors and shows a fallback UI.
///
/// Wrap screens or feature subtrees to prevent a single widget failure
/// from crashing the entire app.
///
/// ```dart
/// SwageErrorBoundary(
///   fallback: (error) => ErrorScreen(message: error.toString()),
///   child: PortfolioScreen(),
/// )
/// ```
class SwageErrorBoundary extends StatefulWidget {
  const SwageErrorBoundary({
    super.key,
    required this.child,
    this.fallback,
    this.onError,
  });

  final Widget child;

  /// Widget shown when an error is caught. Receives the caught error.
  final Widget Function(Object error)? fallback;

  /// Called when an error is caught — use to report to Crashlytics etc.
  final void Function(Object error, StackTrace stackTrace)? onError;

  @override
  State<SwageErrorBoundary> createState() => _SwageErrorBoundaryState();
}

class _SwageErrorBoundaryState extends State<SwageErrorBoundary> {
  Object? _error;

  @override
  void initState() {
    super.initState();
    // Override Flutter's error handler within this subtree
    FlutterError.onError = (details) {
      _log.error(
        'Caught Flutter error in boundary',
        error: details.exception,
        stackTrace: details.stack,
      );
      widget.onError?.call(details.exception, details.stack ?? StackTrace.empty);
      setState(() => _error = details.exception);
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.fallback?.call(_error!) ??
          _DefaultErrorWidget(error: _error!);
    }
    return widget.child;
  }
}

class _DefaultErrorWidget extends StatelessWidget {
  const _DefaultErrorWidget({required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 48),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
