import 'package:flutter/material.dart';
import '../services/pokeapi_service.dart';
import '../models/pokemon.dart';
import '../screens/pokemon_detail_screen.dart';
import '../services/history_service.dart';
import 'package:provider/provider.dart';
import '../providers/selection_provider.dart';

enum RelatedKind { type, ability, move }

class RelatedInfoChip extends StatefulWidget {
  final String label;
  final RelatedKind kind;
  final int excludeId;
  final EdgeInsetsGeometry? margin;
  const RelatedInfoChip({super.key, required this.label, required this.kind, required this.excludeId, this.margin});

  @override
  State<RelatedInfoChip> createState() => _RelatedInfoChipState();
}

class _RelatedInfoChipState extends State<RelatedInfoChip> {
  final _api = PokeApiService();

  Future<List<Pokemon>> _fetchRelated() async {
    switch (widget.kind) {
      case RelatedKind.type:
        return _api.relatedByType(widget.label, excludeId: widget.excludeId);
      case RelatedKind.ability:
        return _api.relatedByAbility(widget.label, excludeId: widget.excludeId);
      case RelatedKind.move:
        return _api.relatedByMove(widget.label, excludeId: widget.excludeId);
    }
  }

  void _showDialog() async {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FutureBuilder<List<Pokemon>>(
            future: _fetchRelated(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
              }
              final list = snapshot.data ?? [];
              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Nenhum outro Pokémon relacionado encontrado.'),
                );
              }
              return SizedBox(
                width: 340,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final p = list[index];
                    return ListTile(
                      leading: Image.network(p.imageUrl, height: 40, width: 40, errorBuilder: (_, __, ___) => const Icon(Icons.pets)),
                      title: Text(p.name.toUpperCase()),
                      subtitle: Text('#${p.id} • ${p.types.join(', ')}'),
                      onTap: () async {
                        Navigator.of(context).pop();
                        await HistoryService().addViewed(p);
                        if (!context.mounted) return;
                        final isWide = MediaQuery.of(context).size.width >= 900 && MediaQuery.of(context).orientation == Orientation.landscape;
                        if (isWide) {
                          SelectionProvider? sel;
                          try {
                            sel = context.read<SelectionProvider>();
                          } catch (_) {
                            sel = null;
                          }
                          if (sel != null) {
                            sel.select(p);
                          } else {
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => PokemonDetailScreen(pokemon: p)));
                          }
                        } else {
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => PokemonDetailScreen(pokemon: p)));
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = Chip(label: Text(widget.label));
    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: GestureDetector(
        onLongPress: _showDialog,
        child: chip,
      ),
    );
  }
}
