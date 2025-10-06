import 'package:flutter/material.dart';
import '../models/favorites_manager.dart';
import 'detail.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    final favs = FavoritesManager.instance.favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favs.isEmpty
          ? const Center(child: Text('No favorites yet'))
          : ListView.builder(
              itemCount: favs.length,
              itemBuilder: (context, i) {
                final c = favs[i];
                return Card(
                  child: ListTile(
                    leading: c.flagsPng != null
                        ? Image.network(c.flagsPng!, width: 50)
                        : const SizedBox(width: 50),
                    title: Text(c.name),
                    subtitle: Text(c.region),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DetailPage(country: c)),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
