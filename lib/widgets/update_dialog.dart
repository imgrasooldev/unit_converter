import 'package:material_ui/material_ui.dart';

import '../update.dart';

bool _dialogOpen = false;

/// Shows the update box for [info].
///
/// A required update cannot be closed: the only button opens the Play Store,
/// and the box stays until the new version is installed. An optional update
/// can be put off with "Later", which hides it until the next version.
Future<void> showUpdateDialog(
  BuildContext context,
  UpdateInfo info,
  UpdateChecker updates,
) async {
  if (_dialogOpen) {
    return;
  }
  final required = updateNeedFor(info, updates.build) == UpdateNeed.required;
  _dialogOpen = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: !required,
      builder: (context) => PopScope(
        canPop: !required,
        child: AlertDialog(
          icon: const Icon(Icons.system_update_rounded),
          title: Text(required ? 'Update required' : 'Update available'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                required
                    ? 'This version of Unit Converter is no longer '
                          'supported. Please install the new version '
                          '${info.latestVersion} from Google Play to keep '
                          'using the app.'
                    : 'Version ${info.latestVersion} is ready on Google Play. '
                          'You have $appVersion.',
              ),
              if (info.message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  info.message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
          actions: [
            if (!required)
              TextButton(
                onPressed: () {
                  updates.skip(info);
                  Navigator.of(context).pop();
                },
                child: const Text('Later'),
              ),
            FilledButton.icon(
              onPressed: () async {
                final opened = await openStorePage();
                if (!required && context.mounted) {
                  Navigator.of(context).pop();
                }
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Open Google Play to update the app'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.shop_rounded),
              label: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  } finally {
    _dialogOpen = false;
  }
}

/// Settings → Check for updates: always says what it found.
Future<void> checkForUpdateNow(
  BuildContext context,
  UpdateChecker updates,
) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    const SnackBar(
      content: Text('Checking for updates…'),
      duration: Duration(seconds: 1),
    ),
  );
  final info = await updates.check(manual: true);
  if (!context.mounted) {
    return;
  }
  messenger.hideCurrentSnackBar();
  if (info != null) {
    await showUpdateDialog(context, info, updates);
  } else {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          updates.lastCheckFailed
              ? "Couldn't check. Connect to the internet and try again."
              : 'You have the latest version ($appVersion).',
        ),
      ),
    );
  }
}
