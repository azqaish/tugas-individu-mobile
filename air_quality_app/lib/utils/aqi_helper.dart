import 'package:flutter/material.dart';

class AqiInfo {
  final String label;
  final String advice;
  final Color color;
  const AqiInfo(this.label, this.advice, this.color);
}

AqiInfo getAqiInfo(int aqi) {
  if (aqi <= 50) {
    return const AqiInfo('Baik', 'Udara bersih, aman untuk beraktivitas di luar.', Color(0xFF2E9E5B));
  } else if (aqi <= 100) {
    return const AqiInfo('Sedang', 'Kualitas udara dapat diterima. Kelompok sensitif perlu berhati-hati.', Color(0xFFE0B400));
  } else if (aqi <= 150) {
    return const AqiInfo('Tidak Sehat bagi Kelompok Sensitif', 'Kurangi aktivitas berat di luar ruangan.', Color(0xFFF08A24));
  } else if (aqi <= 200) {
    return const AqiInfo('Tidak Sehat', 'Gunakan masker saat di luar ruangan.', Color(0xFFD93B3B));
  } else if (aqi <= 300) {
    return const AqiInfo('Sangat Tidak Sehat', 'Hindari aktivitas di luar ruangan.', Color(0xFF8E3FA8));
  }
  return const AqiInfo('Berbahaya', 'Tetap di dalam ruangan, tutup jendela.', Color(0xFF7E0023));
}
