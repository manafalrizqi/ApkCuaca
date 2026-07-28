import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../providers/settings_provider.dart';
import 'glass_card.dart';
import 'package:provider/provider.dart';

/// Renders descriptive errors with graphical indicators and a reload trigger.
class ErrorStateView extends StatelessWidget {
  final String errorType;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.errorType,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final lang = settings.locale.languageCode;

    // Resolve error details (Icon, Title, Description)
    IconData errorIcon = Icons.error_outline_rounded;
    String errorMsg = AppConstants.get('error_unknown', lang);

    if (errorType.contains('GPS_DISABLED')) {
      errorIcon = Icons.gps_off_rounded;
      errorMsg = AppConstants.get('error_gps_disabled', lang);
    } else if (errorType.contains('PERMISSION_DENIED')) {
      errorIcon = Icons.location_off_rounded;
      errorMsg = AppConstants.get('error_permission_denied', lang);
    } else if (errorType.contains('PERMISSION_DENIED_FOREVER')) {
      errorIcon = Icons.location_off_rounded;
      errorMsg = AppConstants.get('error_permission_forever', lang);
    } else if (errorType.contains('TIMEOUT')) {
      errorIcon = Icons.timer_off_rounded;
      errorMsg = AppConstants.get('error_timeout', lang);
    } else if (errorType.contains('SERVER_ERROR')) {
      errorIcon = Icons.cloud_off_rounded;
      errorMsg = AppConstants.get('error_server', lang);
    } else if (errorType.contains('NO_CONNECTION_AND_NO_CACHE') || errorType.contains('TIMEOUT_OR_NETWORK_ERROR')) {
      errorIcon = Icons.wifi_off_rounded;
      errorMsg = AppConstants.get('error_no_connection', lang);
    } else if (errorType.contains('NO_CACHE')) {
      errorIcon = Icons.folder_off_rounded;
      errorMsg = AppConstants.get('error_empty', lang);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: GlassCard(
          height: 280,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                errorIcon,
                color: textColor.withValues(alpha: 0.8),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                errorMsg,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.white24 : Colors.black12,
                  foregroundColor: textColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                  AppConstants.get('retry', lang),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
