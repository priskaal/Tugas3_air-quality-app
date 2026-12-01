import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/air_quality.dart';

class AirService {
  static const _base = 'https://api.waqi.info';

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('Gagal terhubung ke server');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama, coba lagi');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet');
    }
  }

      Future<AirQuality> fetchAirQuality(String city) async {
    final keyword = city.trim().toLowerCase();
    final q = Uri.encodeComponent(keyword);

    final search = await _get(
        Uri.parse('$_base/search/?token=$waqiToken&keyword=$q'));

    final list = (search['status'] == 'ok' && search['data'] is List)
        ? search['data'] as List
        : [];

    for (final item in list) {
      // hanya terima stasiun yang namanya mengandung kata yang dicari
      final stationName =
          (item['station']?['name'] ?? '').toString().toLowerCase();
      if (!stationName.contains(keyword)) continue;

      // lewati stasiun yang tidak punya angka AQI
      if (int.tryParse(item['aqi'].toString()) == null) continue;

      final feed = await _get(
          Uri.parse('$_base/feed/@${item['uid']}/?token=$waqiToken'));
      if (feed['status'] == 'ok') {
        return AirQuality.fromJson(feed['data']);
      }
    }

    throw Exception('Kota "$city" tidak ditemukan');
  }
}