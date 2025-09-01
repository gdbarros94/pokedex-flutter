import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'themes/pokedex_theme.dart';
import 'providers/pokemon_provider.dart';
import 'screens/pokedex_screen.dart';
import 'providers/selection_provider.dart';


void main() {
  runApp(const PokedexApp());
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PokemonProvider()),
  ChangeNotifierProvider(create: (_) => SelectionProvider()),
      ],
      child: MaterialApp(
        title: 'Pokédex',
        theme: PokedexTheme.theme,
        home: const PokedexScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
