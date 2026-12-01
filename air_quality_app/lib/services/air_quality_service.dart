import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_quality.dart';

class AirQualityService {
  static const String _token = 'ae8028b6248b960911a2a09524e570992a958b2d';
  static const String _baseUrl = 'https://api.waqi.info';

  Future<AirQuality> fetchAirQuality(String city) async {
    try {
      final direct = await _getFeed('feed/${Uri.encodeComponent(city)}/');
      if (direct != null) return direct;

      final uid = await _searchStationUid(city);
      if (uid != null) {
        final byUid = await _getFeed('feed/@$uid/');
        if (byUid != null) return byUid;
      }

      throw Exception('Kota "$city" tidak ditemukan');
    } on TimeoutException {
      throw Exception('Koneksi timeout, coba lagi');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet');
    }
  }

  /// Mengembalikan null jika stasiun tidak ditemukan.
  Future<AirQuality?> _getFeed(String path) async {
    final uri = Uri.parse('$_baseUrl/$path?token=$_token');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] == 'ok') {
      return AirQuality.fromJson(body['data'] as Map<String, dynamic>);
    }

    final msg = body['data']?.toString() ?? '';
    if (msg == 'Unknown station') return null;
    throw Exception(msg.isEmpty ? 'Terjadi kesalahan' : msg);
  }

  Future<int?> _searchStationUid(String keyword) async {
    final uri = Uri.parse(
        '$_baseUrl/search/?token=$_token&keyword=${Uri.encodeComponent(keyword)}');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) return null;

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] != 'ok') return null;

    final list = body['data'] as List<dynamic>;
    if (list.isEmpty) return null;
    return list.first['uid'] as int?;
  }
}