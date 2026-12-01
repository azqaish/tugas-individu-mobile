class AirQuality {
  final String city;
  final int aqi;
  final String dominantPollutant;
  final double? pm25;
  final double? pm10;
  final double? temperature;
  final double? humidity;
  final String updatedAt;

  AirQuality({
    required this.city,
    required this.aqi,
    required this.dominantPollutant,
    this.pm25,
    this.pm10,
    this.temperature,
    this.humidity,
    required this.updatedAt,
  });

  /// Mengambil nilai angka dari objek "iaqi", mis. {"pm25": {"v": 57}}
  static double? _iaqi(Map<String, dynamic>? iaqi, String key) {
    final v = iaqi?[key]?['v'];
    if (v == null) return null;
    return double.tryParse(v.toString());
  }

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final iaqi = json['iaqi'] as Map<String, dynamic>?;
    return AirQuality(
      city: json['city']?['name']?.toString() ?? '-',
      aqi: int.tryParse(json['aqi'].toString()) ?? 0,
      dominantPollutant: json['dominentpol']?.toString() ?? '-',
      pm25: _iaqi(iaqi, 'pm25'),
      pm10: _iaqi(iaqi, 'pm10'),
      temperature: _iaqi(iaqi, 't'),
      humidity: _iaqi(iaqi, 'h'),
      updatedAt: json['time']?['s']?.toString() ?? '-',
    );
  }
}
