import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../models/galon_model.dart';

class GalonApiService extends GetxService {
  final Dio _dio = Dio();
  final String baseUrl = "https://691a90072d8d7855756f30f3.mockapi.io/galonapi";

  Future<List<GalonModel>> fetchGalons() async {
    try {
      final response = await _dio.get(baseUrl);
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => GalonModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error Fetching API: $e");
      return [];
    }
  }
}
