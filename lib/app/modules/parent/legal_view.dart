import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/responsive.dart';

/// Bundled privacy policy / terms (works offline), with a link to the
/// hosted version. Only reachable from the Parent Zone.
class LegalView extends StatelessWidget {
  const LegalView({super.key});

  bool get isPrivacy => Get.arguments != 'terms';

  @override
  Widget build(BuildContext context) {
    final title = isPrivacy ? 'Privacy policy' : 'Terms & conditions';
    final url = isPrivacy ? AppConfig.privacyPolicyUrl : AppConfig.termsUrl;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(title, style: const TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.w600, color: Color(0xFF1B2250))),
        actions: [
          TextButton.icon(
            onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Open online'),
          ),
        ],
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/legal/${isPrivacy ? 'privacy_policy' : 'terms'}.md'),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 820.r),
              child: ListView(padding: EdgeInsets.all(20.r), children: _render(snap.data!)),
            ),
          );
        },
      ),
    );
  }

  /// Tiny markdown renderer: #, ##, - bullets, **bold** lines and paragraphs.
  List<Widget> _render(String md) {
    const ink = Color(0xFF1B2250);
    final out = <Widget>[];
    for (final raw in md.split('\n')) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        out.add(SizedBox(height: 6.r));
      } else if (line.startsWith('# ')) {
        out.add(Text(line.substring(2), style: TextStyle(fontFamily: 'Fredoka', fontSize: 26.r, fontWeight: FontWeight.w700, color: ink)));
      } else if (line.startsWith('## ')) {
        out.add(Padding(padding: EdgeInsets.only(top: 10.r), child: Text(line.substring(3), style: TextStyle(fontFamily: 'Fredoka', fontSize: 18.r, fontWeight: FontWeight.w600, color: ink))));
      } else if (line.startsWith('- ')) {
        out.add(Padding(
          padding: EdgeInsets.only(left: 8.r, top: 2.r),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('•  ', style: TextStyle(fontSize: 14.r, color: ink)),
            Expanded(child: Text(line.substring(2).replaceAll('**', ''), style: TextStyle(fontSize: 14.r, color: ink, height: 1.45))),
          ]),
        ));
      } else {
        final bold = line.startsWith('**') && line.endsWith('**');
        out.add(Text(line.replaceAll('**', ''), style: TextStyle(fontSize: 14.r, color: ink, height: 1.45, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)));
      }
    }
    return out;
  }
}
