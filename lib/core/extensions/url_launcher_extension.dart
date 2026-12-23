import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n_extension.dart';

extension BuildContextUrlLauncher on BuildContext {
  /// Opens [url] in the browser or a matching app; shows a SnackBar on failure.
  Future<void> openExternalUrl(String url) async {
    bool opened;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (opened || !mounted) return;
    ScaffoldMessenger.of(
      this,
    ).showSnackBar(SnackBar(content: Text(l10n.linkOpenFailed)));
  }
}
