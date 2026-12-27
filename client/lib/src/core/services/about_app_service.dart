import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class AboutAppService {
  String version;

  Widget appIcon;

  Uri githubUrl;
  Uri termsOfServiceUrl;
  Uri privacyPolicyUrl;

  final void Function(Uri) _launchUrl;

  AboutAppService({
    required this.version,
    required this.appIcon,
    required this.githubUrl,
    required this.termsOfServiceUrl,
    required this.privacyPolicyUrl,
    required void Function(Uri) urlLauncher,
  }) : _launchUrl = urlLauncher;

  Future<void> showAboutDialog(BuildContext context) async {
    final texts = Translations.of(context).core;
    final textTheme = TextTheme.of(context);

    return showDialog<void>(
      context: context,
      builder: (_) => SessionReplayUnmask(
        child: AboutDialog(
          applicationIcon: appIcon,
          applicationName: texts.about.appName,
          applicationVersion: version,
          children: [
            Text(texts.about.rights),
            RichText(
              text: TextSpan(
                style: textTheme.bodyMedium,
                children: [
                  texts.about.openSource(
                    sourceLink: (text) => _linkTo(githubUrl, text, textTheme),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            RichText(
              text: TextSpan(
                style: textTheme.bodyMedium,
                children: [
                  texts.about.legal(
                    termsLink: (text) =>
                        _linkTo(termsOfServiceUrl, text, textTheme),
                    privacyLink: (text) =>
                        _linkTo(privacyPolicyUrl, text, textTheme),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _linkTo(Uri url, String text, TextTheme textTheme) => TextSpan(
    text: text,
    style: textTheme.bodyMedium?.copyWith(color: Colors.blue),
    recognizer: TapGestureRecognizer()..onTap = () => _launchUrl(url),
  );
}
