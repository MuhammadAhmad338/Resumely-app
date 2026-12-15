import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows the bundled privacy policy (assets/legal/privacy_policy.md).
/// The same file generates docs/privacy-policy.html for the store listing.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const asset = 'assets/legal/privacy_policy.md';

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(
      settings: const RouteSettings(name: 'privacy_policy'),
      builder: (_) => const PrivacyPolicyScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Privacy policy'),
        shape: const Border(bottom: BorderSide(color: Color(0xFFE6E5EF))),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text("Couldn't load the privacy policy."),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Markdown(
            data: snapshot.data!,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 48),
            onTapLink: (_, href, _) {
              if (href != null) {
                launchUrl(
                  Uri.parse(href),
                  mode: LaunchMode.externalApplication,
                );
              }
            },
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              h1: theme.textTheme.headlineSmall,
              h2: theme.textTheme.titleMedium?.copyWith(height: 2.2),
              p: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF4A4960),
              ),
              listBullet: theme.textTheme.bodyMedium,
              a: TextStyle(
                color: theme.colorScheme.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          );
        },
      ),
    );
  }
}
