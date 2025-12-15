import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/stock_model.dart';

class LocalStorageService extends GetxService {
  late Box<StockModel> stockBox;

  Future<LocalStorageService> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(StockAdapter());
    stockBox = await Hive.openBox<StockModel>('depo_stock');
    return this;
  }
}
