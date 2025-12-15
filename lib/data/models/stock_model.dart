import 'package:hive/hive.dart';

part 'stock_model.g.dart';

@HiveType(typeId: 1)
class StockModel extends HiveObject {
  @HiveField(0)
  String itemName;
  @HiveField(1)
  int quantity;

  StockModel({required this.itemName, required this.quantity});
}

class StockAdapter extends TypeAdapter<StockModel> {
  @override
  final int typeId = 1;

  @override
  StockModel read(BinaryReader reader) =>
      StockModel(itemName: reader.read(), quantity: reader.read());

  @override
  void write(BinaryWriter writer, StockModel obj) {
    writer.write(obj.itemName);
    writer.write(obj.quantity);
  }
}
