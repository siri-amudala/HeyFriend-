import 'dart:async';
import 'package:flutter/foundation.dart';

class GroqRateLimitException implements Exception {
  const GroqRateLimitException();
  @override
  String toString() => "I'm temporarily busy. Please try again in a few moments.";
}

/// Helper utility to run an asynchronous action with automatic retry for transient errors.
Future<T> runWithRetry<T>({
  required Future<T> Function() action,
  required bool Function(dynamic error) shouldRetry,
  int maxAttempts = 2,
  Duration delay = const Duration(milliseconds: 1500),
}) async {
  int attempts = 0;
  while (true) {
    attempts++;
    try {
      return await action();
    } catch (e) {
      if (attempts >= maxAttempts || !shouldRetry(e)) {
        rethrow;
      }
      if (kDebugMode) {
        debugPrint('Temporary error encountered: $e. Retrying in ${delay.inMilliseconds}ms (Attempt $attempts of $maxAttempts)...');
      }
      await Future.delayed(delay);
    }
  }
}

/// Detects if an error is a Gemini API quota-exceeded error.
bool isGeminiQuotaExceeded(dynamic error) {
  final errStr = error.toString().toLowerCase();
  return errStr.contains('resource_exhausted') ||
      errStr.contains('quota') ||
      errStr.contains('429') ||
      errStr.contains('rate limit');
}

/// Detects if an error from Groq represents a rate limit exceeded.
bool isGroqRateLimitExceeded(dynamic error, {String? body}) {
  final errStr = error.toString().toLowerCase();
  final bodyStr = body?.toLowerCase() ?? '';
  return errStr.contains('429') ||
      errStr.contains('rate limit') ||
      bodyStr.contains('429') ||
      bodyStr.contains('rate_limit');
}
