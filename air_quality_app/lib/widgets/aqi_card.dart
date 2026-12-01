import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../utils/aqi_helper.dart';

class AqiCard extends StatelessWidget {
  final AirQuality data;
  const AqiCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final info = getAqiInfo(data.aqi);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: info.color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(data.city,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 8),
              Text('${data.aqi}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 72, fontWeight: FontWeight.bold)),
              const Text('AQI', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(info.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(info.advice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _detail('PM2.5', data.pm25?.toStringAsFixed(0) ?? '-'),
            _detail('PM10', data.pm10?.toStringAsFixed(0) ?? '-'),
            _detail('Suhu', data.temperature != null ? '${data.temperature!.toStringAsFixed(0)}°C' : '-'),
            _detail('Kelembapan', data.humidity != null ? '${data.humidity!.toStringAsFixed(0)}%' : '-'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Polutan dominan: ${data.dominantPollutant.toUpperCase()}'),
        Text('Update: ${data.updatedAt}',
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _detail(String label, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
