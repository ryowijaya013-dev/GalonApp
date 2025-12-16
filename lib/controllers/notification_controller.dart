import 'package:get/get.dart';

class NotificationController extends GetxController {
  var lastPayload = ''.obs;

  void setPayload(String payload) {
    lastPayload.value = payload;
  }
}
