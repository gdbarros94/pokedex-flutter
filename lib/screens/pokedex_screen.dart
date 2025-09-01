import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../providers/pokemon_provider.dart';
import '../widgets/pokemon_card.dart';
import '../widgets/pokedex_frame.dart';
import '../widgets/category_menu.dart';
import 'pokemon_detail_screen.dart';
import 'history_screen.dart';
import '../providers/selection_provider.dart';
import '../services/history_service.dart';
import '../widgets/retro_screen.dart';
import 'who_is_that_pokemon_screen.dart';


class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _retro = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PokemonProvider>(context, listen: false).fetchPokemons();
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      Provider.of<PokemonProvider>(context, listen: false)
          .fetchPokemons(search: value.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final isWide = MediaQuery.of(context).size.width >= 900 && MediaQuery.of(context).orientation == Orientation.landscape;
  return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
      child: PokedexFrame(
    loading: Provider.of<PokemonProvider>(context).loading,
    child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Buscar Pokémon',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CategoryMenuButton(
                        onApply: (filters) {
                          Provider.of<PokemonProvider>(context, listen: false).applyFilters(filters);
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Histórico',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const HistoryScreen()),
                          );
                        },
                        icon: const Icon(Icons.history),
                      ),
                      IconButton(
                        tooltip: 'Tela retrô',
                        onPressed: () => setState(() => _retro = !_retro),
                        icon: Icon(_retro ? Icons.tv : Icons.tv_off),
                      ),
                      IconButton(
                        tooltip: 'Quem é esse Pokémon?',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const WhoIsThatPokemonScreen()),
                          );
                        },
                        icon: const Icon(Icons.help_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Consumer<PokemonProvider>(
                      builder: (context, provider, _) {
                        if (provider.loading) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (provider.error != null) {
                          return Center(child: Text('Erro: ${provider.error}'));
                        } else if (provider.pokemons.isEmpty) {
                          return const Center(child: Text('Nenhum Pokémon encontrado.'));
                        }
                        if (!isWide) {
                          return RetroScreen(
                            enabled: _retro,
                            child: MasonryGridView.count(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            itemCount: provider.pokemons.length,
                            itemBuilder: (context, index) {
                              return PokemonCard(pokemon: provider.pokemons[index]);
                            },
                          ),
                          );
                        }
                        // Split view landscape/wide
                        final selection = context.read<SelectionProvider>();
                        if (selection.selected == null && provider.pokemons.isNotEmpty) {
                          selection.select(provider.pokemons.first);
                        }
                        return RetroScreen(
                          enabled: _retro,
                          child: Row(
                          children: [
                            // List side
                            Expanded(
                              flex: 2,
                              child: MasonryGridView.count(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                itemCount: provider.pokemons.length,
                                itemBuilder: (context, index) {
                                  final p = provider.pokemons[index];
                                  return PokemonCard(
                                    pokemon: p,
                                    onTap: () async {
                                      await HistoryService().addViewed(p);
                                      context.read<SelectionProvider>().select(p);
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Details side
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.black, width: 3),
                                ),
                                child: Consumer<SelectionProvider>(
                                  builder: (context, sel, _) {
                                    final s = sel.selected;
                                    if (s == null) return const Center(child: Text('Selecione um Pokémon'));
                                    return PokemonDetailScreen(pokemon: s);
                                  },
                                ),
                              ),
                            ),
                          ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
