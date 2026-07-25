import 'package:url_launcher/url_launcher.dart';

/// [launchUrl] that never throws. url_launcher reports failure two ways —
/// a `false` return on some platforms, a [PlatformException] on others —
/// and no tap handler should crash over which one it got. Returns true
/// only when the URL actually opened.
Future<bool> safeLaunchUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}
