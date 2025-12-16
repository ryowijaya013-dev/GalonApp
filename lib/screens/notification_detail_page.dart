import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationDetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final payload = Get.arguments ?? 'Tidak ada data';

    return Scaffold(
      appBar: AppBar(title: Text('Detail Notifikasi')),
      body: Center(
        child: Text(
          'Payload: $payload',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
