import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../services/air_quality_service.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _service = AirQualityService();
  final _storage = StorageService();

  Future<AirQuality>? _future;
  String _currentCity = '';
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  /// Saat aplikasi dibuka: muat kota terakhir + riwayat dari SharedPreferences
  Future<void> _loadSavedData() async {
    final last = await _storage.getLastCity();
    final history = await _storage.getHistory();
    if (!mounted) return;
    setState(() => _history = history);
    if (last != null && last.isNotEmpty) {
      _controller.text = last;
      _search(last);
    }
  }

  void _search(String city) {
    city = city.trim();
    if (city.isEmpty) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _currentCity = city;
      _future = _service.fetchAirQuality(city).then((data) async {
        // Simpan hanya jika request berhasil
        await _storage.saveLastCity(city);
        await _storage.addHistory(city);
        final h = await _storage.getHistory();
        if (mounted) setState(() => _history = h);
        return data;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Air Quality App')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Cari kota (mis. Makassar, Jakarta)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _search(_controller.text),
                ),
              ),
            ),
            if (_history.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Riwayat:', style: TextStyle(color: Colors.grey)),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await _storage.clearHistory();
                      setState(() => _history = []);
                    },
                    child: const Text('Hapus'),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: _history
                    .map((c) => ActionChip(
                          label: Text(c),
                          onPressed: () {
                            _controller.text = c;
                            _search(c);
                          },
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 20),
            _buildResult(),
          ],
        ),
      ),
    );
  }

  /// FutureBuilder menangani 3 state: Loading, Error, Success
  Widget _buildResult() {
    if (_future == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(child: Text('Masukkan nama kota untuk melihat kualitas udara.')),
      );
    }

    return FutureBuilder<AirQuality>(
      future: _future,
      builder: (context, snapshot) {
        // 1. LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. ERROR
        if (snapshot.hasError) {
          final msg = snapshot.error.toString().replaceFirst('Exception: ', '');
          return Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 56, color: Colors.red),
                const SizedBox(height: 12),
                Text(msg, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _search(_currentCity),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        // 3. SUCCESS
        return AqiCard(data: snapshot.data!);
      },
    );
  }
}
