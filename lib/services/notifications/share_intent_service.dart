import 'dart:async';
import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../../core/utils/url_utils.dart';
import '../../features/dashboard/presentation/main_shell.dart';
import '../../features/scanner/presentation/url_scanner_screen.dart';

class ShareIntentService {
  ShareIntentService._();

  static StreamSubscription? _intentSubscription;

  static void init(BuildContext context) {
    // Listen to media/text shared while app is in memory
    _intentSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      _processSharedFiles(context, value);
    }, onError: (err) {
      // Intent error handling
    });

    // Handle initial intent when app is opened from closed state
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      _processSharedFiles(context, value);
    });
  }

  static void _processSharedFiles(BuildContext context, List<SharedMediaFile> files) {
    if (files.isEmpty) return;

    for (final file in files) {
      final path = file.path;
      if (UrlUtils.isValidUrl(path)) {
        final normalized = UrlUtils.normalizeUrl(path);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MainShell(
              initialIndex: 1, // Scanner tab
            ),
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UrlScannerScreen(initialUrl: normalized),
          ),
        );
        break;
      }
    }
  }

  static void dispose() {
    _intentSubscription?.cancel();
  }
}
