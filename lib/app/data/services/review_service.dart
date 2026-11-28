import 'package:get/get.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Ratings are only ever requested from grown-ups inside the Parent Zone
/// (kids' category rules), at a happy moment, at most once every 90 days.
class ReviewService extends GetxService {
  static ReviewService get to => Get.find();
  final _review = InAppReview.instance;

  Future<void> maybeAskParent() async {
    final st = StorageService.to.read<Map>(Keys.reviewState) ?? {};
    final last = DateTime.tryParse(st['last'] as String? ?? '');
    final opens = ((st['opens'] as num?) ?? 0).toInt() + 1;
    await StorageService.to.write(Keys.reviewState, {...st, 'opens': opens});

    final played = ProfileService.to.profiles.fold<int>(0, (s, p) => s + p.progress.length);
    final due = last == null || DateTime.now().difference(last).inDays >= 90;
    if (!due || opens < 3 || played < 5) return;
    try {
      if (await _review.isAvailable()) {
        await _review.requestReview();
        await StorageService.to.write(Keys.reviewState, {'opens': opens, 'last': DateTime.now().toIso8601String()});
      }
    } catch (_) {}
  }

  /// "Rate us" button in Settings – always opens the store page.
  Future<void> openStorePage() async {
    try {
      await _review.openStoreListing(appStoreId: AppConfig.appStoreId.isEmpty ? null : AppConfig.appStoreId);
    } catch (_) {
      await launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=${AppConfig.bundleId}'), mode: LaunchMode.externalApplication);
    }
  }
}
