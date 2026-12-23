import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'state.dart';

/// Where the hosted copies of docs/privacy-policy.html and
/// docs/terms-of-service.html live (e.g. GitHub Pages or Firebase Hosting).
/// PLACEHOLDER: replace with the real site before release; the same privacy
/// URL must be entered in Play Console › App content › Privacy policy.
const kLegalBaseUrl = 'https://mamajourney.example.com';
Uri get termsUrl => Uri.parse('$kLegalBaseUrl/terms-of-service.html');
Uri get privacyUrl => Uri.parse('$kLegalBaseUrl/privacy-policy.html');

/// Opens a legal page in the browser; tells the user if that fails.
Future<void> openLegalPage(BuildContext context, MamaState s, Uri url) async {
  var ok = false;
  try {
    ok = await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(
              s.t('Không mở được liên kết.', 'Could not open the link.'))));
  }
}
