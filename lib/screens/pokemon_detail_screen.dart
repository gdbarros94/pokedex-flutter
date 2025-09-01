import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../widgets/related_info_chip.dart';
import '../services/pokeapi_service.dart';
import '../services/favorites_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PokemonDetailScreen extends StatefulWidget {
  final Pokemon pokemon;
  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  late final AudioPlayer _player;
  bool _playing = false;
  final _api = PokeApiService();
  Map<String, dynamic>? _species;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerComplete.listen((event) {
      setState(() => _playing = false);
    });
  _loadSpecies();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadSpecies() async {
    final s = await _api.fetchSpecies(widget.pokemon.id);
    if (mounted) {
      setState(() => _species = s);
    }
  }

  @override
  Widget build(BuildContext context) {
  final pokemon = widget.pokemon;
  return Scaffold(
      appBar: AppBar(
        title: Text(pokemon.name.toUpperCase()),
        backgroundColor: const Color(0xFFCC0000),
        actions: [
          FutureBuilder<bool>(
            future: FavoritesService().isFavorite(pokemon.id),
            builder: (context, snapshot) {
              final fav = snapshot.data == true;
              return IconButton(
                tooltip: fav ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                onPressed: () async {
                  await FavoritesService().toggle(pokemon.id);
                  if (mounted) setState(() {});
                },
                icon: Icon(fav ? Icons.star : Icons.star_border),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CachedNetworkImage(
              imageUrl: pokemon.imageUrl,
              height: 180,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              'ID: #${pokemon.id}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: pokemon.types
                  .map((type) => Chip(
                        label: Text(type.toUpperCase()),
                        backgroundColor: _typeColor(type),
                        labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            // Placeholder para mais detalhes
            _DetailsSection(pokemon: pokemon, onPlayCry: _toggleCry, playing: _playing),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleCry() async {
    final url = widget.pokemon.cryUrl;
    if (url.isEmpty) return;
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    try {
      await _player.play(UrlSource(url));
      setState(() => _playing = true);
    } catch (_) {
      // swallow errors to keep UX smooth
    }
  }

  String _flavorText() {
    final entries = (_species?['flavor_text_entries'] as List?) ?? const [];
    // Prefer en, fallback to first
    final en = entries.firstWhere(
      (e) => (e['language']?['name']) == 'en',
      orElse: () => entries.isNotEmpty ? entries.first : null,
    );
    if (en == null) return '';
    final text = (en['flavor_text'] as String?) ?? '';
    return text.replaceAll('\n', ' ').replaceAll('\f', ' ');
  }

}

class _DetailsSection extends StatelessWidget {
  final Pokemon pokemon;
  final VoidCallback onPlayCry;
  final bool playing;
  const _DetailsSection({required this.pokemon, required this.onPlayCry, required this.playing});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                const Text('Normal'),
                CachedNetworkImage(
                  imageUrl: pokemon.imageUrl,
                  height: 64,
                ),
              ],
            ),
            const SizedBox(width: 24),
            if (pokemon.shinyImageUrl.isNotEmpty)
              Column(
                children: [
                  const Text('Shiny'),
                  CachedNetworkImage(
                    imageUrl: pokemon.shinyImageUrl,
                    height: 64,
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _InfoTile(label: 'Altura', value: '${pokemon.height / 10} m'),
            _InfoTile(label: 'Peso', value: '${pokemon.weight / 10} kg'),
            _InfoTile(label: 'XP Base', value: '${pokemon.baseExperience}'),
          ],
        ),
        const SizedBox(height: 16),
  // Entrada da Pokédex (sem áudio)
  if (context.findAncestorStateOfType<_PokemonDetailScreenState>()?._species != null) ...[
          Text('Entrada da Pokédex:', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(context.findAncestorStateOfType<_PokemonDetailScreenState>()!._flavorText()),
          const SizedBox(height: 16),
        ],
        Text('Habilidades:', style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          children: pokemon.abilities
              .map((a) => RelatedInfoChip(label: a, kind: RelatedKind.ability, excludeId: pokemon.id))
              .toList(),
        ),
        const SizedBox(height: 16),
  _TypeEffectiveness(types: pokemon.types),
  const SizedBox(height: 16),
        Text('Status Base:', style: Theme.of(context).textTheme.titleMedium),
        ...pokemon.stats.map((s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 100, child: Text(s['name'])),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (s['base'] as int) / 255,
                      minHeight: 8,
                      backgroundColor: Colors.grey[300],
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${s['base']}'),
                ],
              ),
            )),
        const SizedBox(height: 16),
        if (pokemon.heldItems.isNotEmpty) ...[
          Text('Itens Segurados:', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: pokemon.heldItems.map((i) => Chip(label: Text(i))).toList(),
          ),
          const SizedBox(height: 16),
        ],
        Text('Movimentos:', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(
          height: 60,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: pokemon.moves
                .take(20)
                .map((m) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: RelatedInfoChip(label: m, kind: RelatedKind.move, excludeId: pokemon.id),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        if (pokemon.cryUrl.isNotEmpty)
          Row(
            children: [
              const Icon(Icons.volume_up),
              TextButton.icon(
                onPressed: onPlayCry,
                icon: Icon(playing ? Icons.stop : Icons.play_arrow),
                label: Text(playing ? 'Parar' : 'Ouvir Cry'),
              ),
            ],
          ),
        const SizedBox(height: 16),
  // Evolution chain summary
  _EvolutionStrip(pokemonId: pokemon.id),
  const SizedBox(height: 16),
        Text('Sprites:', style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          children: [
            if (pokemon.sprites['front_default'] != null)
              Image.network(pokemon.sprites['front_default'], height: 48),
            if (pokemon.sprites['back_default'] != null)
              Image.network(pokemon.sprites['back_default'], height: 48),
            if (pokemon.sprites['front_shiny'] != null)
              Image.network(pokemon.sprites['front_shiny'], height: 48),
            if (pokemon.sprites['back_shiny'] != null)
              Image.network(pokemon.sprites['back_shiny'], height: 48),
          ],
        ),
        const SizedBox(height: 16),
        Text('Tipos:', style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          children: pokemon.types
              .map((t) => RelatedInfoChip(label: t, kind: RelatedKind.type, excludeId: pokemon.id))
              .toList(),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 16)),
      ],
    );
  }
}

Color _typeColor(String type) {
  switch (type.toLowerCase()) {
    case 'fire':
      return const Color(0xFFEE8130);
    case 'water':
      return const Color(0xFF6390F0);
    case 'grass':
      return const Color(0xFF7AC74C);
    case 'electric':
      return const Color(0xFFF7D02C);
    case 'ice':
      return const Color(0xFF96D9D6);
    case 'fighting':
      return const Color(0xFFC22E28);
    case 'poison':
      return const Color(0xFFA33EA1);
    case 'ground':
      return const Color(0xFFE2BF65);
    case 'flying':
      return const Color(0xFFA98FF3);
    case 'psychic':
      return const Color(0xFFF95587);
    case 'bug':
      return const Color(0xFFA6B91A);
    case 'rock':
      return const Color(0xFFB6A136);
    case 'ghost':
      return const Color(0xFF735797);
    case 'dragon':
      return const Color(0xFF6F35FC);
    case 'dark':
      return const Color(0xFF705746);
    case 'steel':
      return const Color(0xFFB7B7CE);
    case 'fairy':
      return const Color(0xFFD685AD);
    default:
      return Colors.grey;
  }
}

class _EvolutionStrip extends StatelessWidget {
  final int pokemonId;
  const _EvolutionStrip({required this.pokemonId});

  @override
  Widget build(BuildContext context) {
    final api = PokeApiService();
    return FutureBuilder<Map<String, dynamic>>(
      future: api.fetchEvolutionChainBySpecies(pokemonId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final data = snapshot.data ?? {};
        if (data.isEmpty) return const SizedBox.shrink();
        final chain = data['chain'];
        if (chain == null) return const SizedBox.shrink();
        final names = _flattenChain(chain);
        if (names.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Evolução:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < names.length; i++) ...[
                    Chip(label: Text(names[i].toUpperCase())),
                    if (i < names.length - 1) const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward),
                    ),
                  ]
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static List<String> _flattenChain(Map<String, dynamic> node) {
    final out = <String>[];
    void walk(Map<String, dynamic> n) {
      final species = n['species']?['name'] as String?;
      if (species != null) out.add(species);
      final evolves = (n['evolves_to'] as List?) ?? const [];
      if (evolves.isNotEmpty) {
        walk(evolves.first as Map<String, dynamic>);
      }
    }
    walk(node);
    return out;
  }
}

class _TypeEffectiveness extends StatelessWidget {
  final List<String> types;
  const _TypeEffectiveness({required this.types});

  @override
  Widget build(BuildContext context) {
    if (types.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Future.wait(types.map((t) async {
        final url = '${PokeApiService.baseUrl}/type/${t.toLowerCase()}';
        final resp = await http.get(Uri.parse(url));
        if (resp.statusCode != 200) return {};
        return json.decode(resp.body) as Map<String, dynamic>;
      })),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final list = snapshot.data?.whereType<Map<String, dynamic>>().toList() ?? [];
        if (list.isEmpty) return const SizedBox.shrink();
        // Compute multipliers combining types
        final mult = <String, double>{};
        void apply(Map<String, dynamic> data) {
          final dmg = data['damage_relations'] as Map<String, dynamic>;
          void mark(String key, double m) {
            for (final e in (dmg[key] as List)) {
              final name = e['name'] as String;
              mult[name] = (mult[name] ?? 1.0) * m;
            }
          }
          mark('double_damage_from', 2.0);
          mark('half_damage_from', 0.5);
          mark('no_damage_from', 0.0);
        }
        for (final d in list) apply(d);
        // Build chips for >1, <1, ==0
        List<Widget> section(String title, bool Function(double) pred, Color color) {
          final names = mult.entries.where((e) => pred(e.value)).map((e) => e.key).toList()..sort();
          if (names.isEmpty) return [];
          return [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: names.map((n) => Chip(label: Text(n.toUpperCase()), backgroundColor: color, labelStyle: const TextStyle(color: Colors.white))).toList(),
            ),
            const SizedBox(height: 10),
          ];
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...section('Fraquezas', (v) => v > 1.0, Colors.redAccent),
            ...section('Resistências', (v) => v > 0 && v < 1.0, Colors.green),
            ...section('Imunidades', (v) => v == 0.0, Colors.blueGrey),
          ],
        );
      },
    );
  }
}

// scan overlay removido a pedido
