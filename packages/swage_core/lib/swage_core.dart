/// Swage Core — foundation layer for the Swage meta-framework.
///
/// Provides:
/// - [SwageResult] — typed Result<T, E> for error handling without exceptions
/// - [SwageError] — structured error hierarchy
/// - [SwageDI] — dependency injection container (GetIt wrapper)
/// - [SwageLogger] — structured logging with levels
/// - [SwageErrorBoundary] — widget-level error catching
library swage_core;

export 'src/result/swage_result.dart';
export 'src/result/swage_error.dart';
export 'src/di/swage_di.dart';
export 'src/logging/swage_logger.dart';
export 'src/widgets/swage_error_boundary.dart';
