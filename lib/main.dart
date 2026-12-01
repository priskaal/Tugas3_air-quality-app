import 'package:flutter/material.dart';
import 'models/air_quality.dart';
import 'services/air_service.dart';
import 'services/storage_service.dart';

void main() => runApp(const AirQualityApp());

class AirQualityApp extends StatelessWidget {
  const AirQualityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air Quality App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController();
  final _airService = AirService();
  final _storage = StorageService();
  Future<AirQuality>? _future;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Local Storage: muat kota terakhir saat aplikasi dibuka
  Future<void> _loadLastCity() async {
    final city = await _storage.getLastCity();
    if (city != null && city.isNotEmpty) {
      _controller.text = city;
      _search(city, save: false);
    }
  }

  void _search(String city, {bool save = true}) {
    final name = city.trim();
    if (name.isEmpty) return;
    if (save) _storage.saveLastCity(name);
    setState(() {
      _future = _airService.fetchAirQuality(name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Air Quality App')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Nama kota',
                hintText: 'contoh: jakarta, makassar',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _search(_controller.text),
                ),
              ),
              onSubmitted: _search,
            ),
            const SizedBox(height: 24),
            Expanded(child: _buildResult()),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    if (_future == null) {
      return const Center(child: Text('Cari kota untuk melihat AQI'));
    }

    return FutureBuilder<AirQuality>(
      future: _future,
      builder: (context, snapshot) {
        // 1. LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. ERROR
        if (snapshot.hasError) {
          final msg =
              snapshot.error.toString().replaceFirst('Exception: ', '');
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 8),
                Text(msg,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        }

        // 3. SUCCESS
        final data = snapshot.data!;
        return SingleChildScrollView(
          child: Card(
            color: data.color.withOpacity(0.15),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(data.city,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text('${data.aqi}',
                      style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                          color: data.color)),
                  Text(data.category,
                      style: const TextStyle(fontSize: 20),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text('Polutan dominan: ${data.dominantPollutant}'),
                  const SizedBox(height: 4),
                  Text('Diperbarui: ${data.time}',
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
