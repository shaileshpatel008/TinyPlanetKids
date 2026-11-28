import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Thin wrapper around GetStorage. Everything is stored locally on the
/// device; nothing about the child is sent to a server.
class StorageService extends GetxService {
  static StorageService get to => Get.find();

  static const _box = 'tiny_planet_kids';
  late final GetStorage _s;

  Future<StorageService> init() async {
    await GetStorage.init(_box);
    _s = GetStorage(_box);
    return this;
  }

  T? read<T>(String key) => _s.read<T>(key);
  Future<void> write(String key, Object? value) => _s.write(key, value);
  Future<void> remove(String key) => _s.remove(key);
  Future<void> erase() => _s.erase();
}

class Keys {
  static const profiles = 'profiles';
  static const currentProfile = 'current_profile';
  static const settings = 'settings';
  static const entitlement = 'entitlement';
  static const onboarded = 'onboarded';
  static const reviewState = 'review_state';
}
