import 'package:flutter/material.dart';
import 'widget/navigation.dart';
import 'models/favorites_manager.dart';
import 'models/theme_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesManager.instance.init();
  await ThemeManager.instance.init();
  runApp(const CountryApp());
}

class CountryApp extends StatelessWidget {
  const CountryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeManager.instance.isDark,
      builder: (context, isDark, _) {
        return MaterialApp(
          title: 'ApiCountries Demo',
          debugShowCheckedModeBanner: false,
          theme: isDark
              ? ThemeData.dark()
              : ThemeData(primarySwatch: Colors.blue),
          home: const NavigationPage(),
        );
      },
    );
  }
}
