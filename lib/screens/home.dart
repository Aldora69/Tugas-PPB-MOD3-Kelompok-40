import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import '../models/country.dart';
import '../models/favorites_manager.dart';
import 'detail.dart';
import '../models/theme_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Country>> countriesFuture;
  String _query = '';
  bool _sortAsc = true;

  @override
  void initState() {
    super.initState();
    countriesFuture = fetchCountries();
  }

  Future<List<Country>> fetchCountries() async {
    final uri = Uri.parse('https://www.apicountries.com/countries');
    final request = await HttpClient().getUrl(uri);
    final response = await request.close();

    if (response.statusCode == 200) {
      final respBody = await response.transform(utf8.decoder).join();
      final List<dynamic> jsonData = jsonDecode(respBody);
      return jsonData.map((j) => Country.fromJson(j)).toList();
    } else {
      throw Exception('Failed to load countries: ${response.statusCode}');
    }
  }

  void _toggleFavorite(Country c) {
    setState(() {
      FavoritesManager.instance.toggle(c);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countries'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: const Icon(Icons.brightness_6),
            onPressed: () => ThemeManager.instance.toggle(),
          ),
          IconButton(
            tooltip: 'Sort A-Z / Z-A',
            icon: Icon(_sortAsc ? Icons.sort_by_alpha : Icons.sort),
            onPressed: () => setState(() => _sortAsc = !_sortAsc),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search countries by name or region',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Country>>(
        future: countriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No countries found'));
          }
          final list = snapshot.data!;
          final filtered = _query.isEmpty
              ? list
              : list.where((c) {
                  final name = c.name.toLowerCase();
                  final region = c.region.toLowerCase();
                  return name.contains(_query) || region.contains(_query);
                }).toList();

          filtered.sort((a, b) => _sortAsc ? a.name.compareTo(b.name) : b.name.compareTo(a.name));

          return ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final country = filtered[i];
              final isFav = FavoritesManager.instance.isFavorite(country);
              return Card(
                child: ListTile(
                  leading: country.flagsPng != null
                      ? Image.network(country.flagsPng!, width: 50)
                      : const SizedBox(width: 50),
                  title: Text(country.name),
                  subtitle: Text(country.region),
                  trailing: IconButton(
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                    onPressed: () => _toggleFavorite(country),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(country: country),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
