import 'package:get/get.dart';
import '../../controllers/depo_controller.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Controller utama Depo
    Get.put(DepoController(), permanent: true);

    // Controller untuk lokasi GPS / Network
    Get.put(LocationController(), permanent: true);
    // Controller untuk profil pengguna
    Get.put(ProfileController(), permanent: true);
  }
}
