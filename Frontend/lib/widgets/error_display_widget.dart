// ─────────────────────────────────────────────────────────────────────────────
// ErrorDisplayWidget — friendly error state with icon, message, and retry.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

class ErrorDisplayWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorDisplayWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = _iconForMessage(message);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.55,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Animated icon container ─────────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: Icon(
                  iconData,
                  size: 52,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 24),

              // ── Error message ────────────────────────────────────────────
              Text(
                _titleForMessage(message),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              Text(
                message,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // ── Retry button ─────────────────────────────────────────────
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForMessage(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('internet') || lower.contains('network') || lower.contains('socket')) {
      return Icons.wifi_off_rounded;
    }
    if (lower.contains('not found') || lower.contains('city')) {
      return Icons.location_off_rounded;
    }
    if (lower.contains('api key') || lower.contains('invalid')) {
      return Icons.key_off_rounded;
    }
    if (lower.contains('timeout') || lower.contains('timed out')) {
      return Icons.timer_off_rounded;
    }
    if (lower.contains('rate limit')) {
      return Icons.block_rounded;
    }
    return Icons.cloud_off_rounded;
  }

  String _titleForMessage(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('internet') || lower.contains('network')) {
      return 'No Connection';
    }
    if (lower.contains('not found') || lower.contains('city')) {
      return 'City Not Found';
    }
    if (lower.contains('api key') || lower.contains('invalid')) {
      return 'API Key Error';
    }
    if (lower.contains('timeout')) {
      return 'Request Timeout';
    }
    if (lower.contains('rate limit')) {
      return 'Rate Limited';
    }
    return 'Something Went Wrong';
  }
}
