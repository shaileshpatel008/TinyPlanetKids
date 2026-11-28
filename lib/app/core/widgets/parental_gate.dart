import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../data/content/words.dart';
import '../../data/services/audio_service.dart';
import '../utils/responsive.dart';
import 'kid_widgets.dart';

/// "Grown-ups only" check required by Google Play Families and the Apple
/// Kids Category before purchases, external links, ratings and settings.
/// The question is written in words so pre-readers can't guess it.
class ParentalGate {
  static DateTime? _passedAt;

  /// Passing once covers the next 2 minutes (e.g. gate -> paywall -> buy).
  static bool get recentlyPassed => _passedAt != null && DateTime.now().difference(_passedAt!) < const Duration(minutes: 2);

  static Future<bool> ask({String reason = 'To continue, please answer:'}) async {
    if (recentlyPassed) return true;
    final ok = await Get.dialog<bool>(_GateDialog(reason: reason), barrierDismissible: true, barrierColor: Colors.black54) ?? false;
    if (ok) _passedAt = DateTime.now();
    return ok;
  }
}

class _GateDialog extends StatefulWidget {
  const _GateDialog({required this.reason});
  final String reason;
  @override
  State<_GateDialog> createState() => _GateDialogState();
}

class _GateDialogState extends State<_GateDialog> {
  final _rnd = math.Random();
  late int a, b;
  late bool times;
  String entry = '';
  int fails = 0;
  int shake = 0;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    times = _rnd.nextBool();
    a = times ? 3 + _rnd.nextInt(7) : 6 + _rnd.nextInt(13);
    b = times ? 3 + _rnd.nextInt(7) : 5 + _rnd.nextInt(13);
    entry = '';
  }

  int get answer => times ? a * b : a + b;
  String _w(int n) => n <= 20 ? numberWords[n] : '$n';

  void _key(String k) {
    if (k == '<') {
      if (entry.isNotEmpty) setState(() => entry = entry.substring(0, entry.length - 1));
      return;
    }
    if (entry.length >= 3) return;
    setState(() => entry += k);
    if (entry.length >= answer.toString().length) {
      if (int.tryParse(entry) == answer) {
        AudioService.to.play(Sfx.magic);
        Future.delayed(const Duration(milliseconds: 150), () => Get.back(result: true));
      } else {
        AudioService.to.play(Sfx.wrong);
        setState(() {
          fails++;
          shake++;
          if (fails >= 3) {
            fails = 0;
            _newQuestion();
          } else {
            entry = '';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1B2250);
    const accent = Color(0xFF4B4FD1);
    TextStyle f(double s, {Color c = ink, FontWeight w = FontWeight.w700, String fam = 'Nunito'}) => TextStyle(fontFamily: fam, fontSize: s.r, color: c, fontWeight: w);
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '<', '0'];
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 560.r,
          padding: EdgeInsets.fromLTRB(22.r, 16.r, 22.r, 16.r),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28.r)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(color: const Color(0xFFE3DEFF), borderRadius: BorderRadius.circular(14.r)),
                        child: Icon(Icons.lock_rounded, color: accent, size: 24.r),
                      ),
                      SizedBox(width: 10.r),
                      Text('Grown-ups only', style: f(22, fam: 'Fredoka')),
                    ]),
                    SizedBox(height: 10.r),
                    Text(widget.reason, style: f(14, c: const Color(0xFF4A5078))),
                    SizedBox(height: 6.r),
                    Text('What is ${_w(a)} ${times ? 'times' : 'plus'} ${_w(b)}?', style: f(22, c: accent, fam: 'Fredoka')),
                    SizedBox(height: 12.r),
                    Shake(
                      trigger: shake,
                      child: Container(
                        height: 54.r,
                        width: 150.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0xFFF4F5FB), borderRadius: BorderRadius.circular(16.r), border: Border.all(color: const Color(0xFFE1E4F2), width: 2)),
                        child: Text(entry.isEmpty ? ' ' : entry, style: f(30, fam: 'Fredoka')),
                      ),
                    ),
                    SizedBox(height: 10.r),
                    Text('Written in words so little ones can\'t guess it.', style: f(11, c: const Color(0xFF5A607F))),
                    SizedBox(height: 6.r),
                    TextButton(onPressed: () => Get.back(result: false), child: Text('Cancel', style: f(14, c: accent))),
                  ],
                ),
              ),
              SizedBox(width: 12.r),
              SizedBox(
                width: 210.r,
                child: Wrap(
                  spacing: 8.r,
                  runSpacing: 8.r,
                  children: [
                    for (final k in keys)
                      Bouncy(
                        onTap: () => _key(k),
                        semanticLabel: k == '<' ? 'Delete' : k,
                        child: Container(
                          width: 62.r,
                          height: 52.r,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: const Color(0xFFF4F5FB), borderRadius: BorderRadius.circular(14.r), border: Border.all(color: const Color(0xFFE1E4F2))),
                          child: k == '<' ? Icon(Icons.backspace_rounded, color: ink, size: 22.r) : Text(k, style: f(24, fam: 'Fredoka')),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().scaleXY(begin: 0.9, end: 1, duration: 220.ms, curve: Curves.easeOutBack).fadeIn(duration: 160.ms),
      ),
    );
  }
}
