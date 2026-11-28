import 'package:flutter/material.dart';

import '../../data/content/library.dart';
import '../../data/models/child_profile.dart';
import '../theme/kid_theme.dart';
import 'kid_widgets.dart';

/// The child's face for the given theme: buddy (Dream Worlds) or avatar.
Widget childFace(ChildProfile p, KidTheme t, double size, {Color? ring}) {
  final b = t.usesBuddies ? buddyById(p.buddy) : avatarById(p.avatar);
  final hat = hats.where((h) => h.$1 == p.hat).map((h) => h.$2).firstOrNull;
  return ProfileFace(asset: b.asset, bg: t.usesBuddies ? b.color.withValues(alpha: 0.4) : b.color, size: size, hatEmoji: hat, ring: ring);
}
