import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/banner_item.dart';
import '../models/result.dart';

class ApiService {
  ApiService({required this.baseUrl});

  final String baseUrl;

  Future<LotteryResult> fetchLatestResult() async {
    final response = await http.get(Uri.parse('$baseUrl/api/results'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load results');
    }
    final data = json.decode(response.body) as Map<String, dynamic>;
    return LotteryResult.fromJson(data);
  }

  Future<List<LotteryResult>> fetchHistory() async {
    final response = await http.get(Uri.parse('$baseUrl/api/history'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load history');
    }
    final data = json.decode(response.body) as List<dynamic>;
    return data
        .map((item) => LotteryResult.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<BannerItem>> fetchBanners() async {
    final response = await http.get(Uri.parse('$baseUrl/api/banners'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load banners');
    }
    final data = json.decode(response.body) as Map<String, dynamic>;
    final banners = data['banners'] as List<dynamic>;
    return banners
        .map((item) => BannerItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
