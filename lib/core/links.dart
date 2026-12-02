import 'package:url_launcher/url_launcher.dart';

import 'content.dart';

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(uri, webOnlyWindowName: '_blank');
}

Future<void> openWhatsApp(String message) {
  final text = Uri.encodeComponent(message);
  return openUrl('https://wa.me/${SiteConfig.whatsappNumber}?text=$text');
}

Future<void> openMail({required String subject, required String body}) async {
  final uri = Uri.parse(
    'mailto:${SiteConfig.email}?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
  );
  await launchUrl(uri);
}
