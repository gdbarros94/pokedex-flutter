import 'package:flutter/material.dart';
import '../services/pokeapi_service.dart';
import '../models/filters.dart';

typedef OnApplyFilters = void Function(PokeFilters);

class CategoryMenuButton extends StatefulWidget {
  final OnApplyFilters onApply;
  const CategoryMenuButton({super.key, required this.onApply});

  @override
  State<CategoryMenuButton> createState() => _CategoryMenuButtonState();
}

class _CategoryMenuButtonState extends State<CategoryMenuButton> {
  final _api = PokeApiService();
  final Set<String> _selectedTypes = {};
  String? _selectedGeneration;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.menu, color: Colors.white),
      tooltip: 'Categorias e Filtros',
      onPressed: _openMenu,
    );
  }

  void _openMenu() async {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FutureBuilder(
            future: Future.wait([
              _api.fetchAllTypes(),
              _api.fetchAllGenerations(),
            ]),
            builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()));
              }
              final types = (snapshot.data![0] as List<String>);
              final gens = (snapshot.data![1] as List<String>);
              return SizedBox(
                width: 520,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Categorias / Filtros', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 12),
                      const Text('Tipos:'),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: types.map((t) {
                          final selected = _selectedTypes.contains(t);
                          return FilterChip(
                            label: Text(t),
                            selected: selected,
                            onSelected: (v) {
                              setState(() {
                                if (v) {
                                  _selectedTypes.add(t);
                                } else {
                                  _selectedTypes.remove(t);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      const Text('Geração:'),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedGeneration,
                        hint: const Text('Selecione uma geração'),
                        items: [
                          const DropdownMenuItem<String>(value: null, child: Text('--- nenhuma ---')),
                          ...gens.map((g) => DropdownMenuItem<String>(value: g, child: Text(g.toUpperCase()))),
                        ],
                        onChanged: (v) {
                          setState(() {
                            _selectedGeneration = v;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedTypes.clear();
                                _selectedGeneration = null;
                              });
                            },
                            child: const Text('Limpar'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              widget.onApply(PokeFilters(types: _selectedTypes, generation: _selectedGeneration));
                              Navigator.of(context).pop();
                            },
                            child: const Text('Aplicar'),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
