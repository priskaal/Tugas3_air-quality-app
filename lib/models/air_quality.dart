import 'package:flutter/material.dart';

class AirQuality {
  final String city;
  final int aqi;
  final String dominantPollutant;
  final String time;

  AirQuality({
    required this.city,
    required this.aqi,
    required this.dominantPollutant,
    required this.time,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    return AirQuality(
      city: json['city']?['name']?.toString() ?? '-',
      aqi: int.tryParse(json['aqi'].toString()) ?? -1,
      dominantPollutant: json['dominentpol']?.toString() ?? '-',
      time: json['time']?['s']?.toString() ?? '-',
    );
  }

  String get category {
    if (aqi < 0) return 'Data tidak tersedia';
    if (aqi <= 50) return 'Baik';
    if (aqi <= 100) return 'Sedang';
    if (aqi <= 150) return 'Tidak sehat bagi kelompok sensitif';
    if (aqi <= 200) return 'Tidak sehat';
    if (aqi <= 300) return 'Sangat tidak sehat';
    return 'Berbahaya';
  }

  Color get color {
    if (aqi < 0) return Colors.grey;
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.amber.shade700;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.brown;
  }
}
