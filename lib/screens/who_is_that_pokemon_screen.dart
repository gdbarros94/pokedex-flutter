import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/pokeapi_service.dart';
import '../models/pokemon.dart';

class WhoIsThatPokemonScreen extends StatefulWidget {
  const WhoIsThatPokemonScreen({super.key});

  @override
  State<WhoIsThatPokemonScreen> createState() => _WhoIsThatPokemonScreenState();
}

class _WhoIsThatPokemonScreenState extends State<WhoIsThatPokemonScreen> {
  final _api = PokeApiService();
  Pokemon? _target;
  bool _revealed = false;
  Timer? _timer;
  int _seconds = 15;

  @override
  void initState() {
    super.initState();
    _loadRandom();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadRandom() async {
    final names = await _api.fetchAllPokemonNames();
    final rnd = Random();
    final pick = names[rnd.nextInt(names.length)];
    final p = await _api.fetchPokemonByNameOrId(pick);
    setState(() {
      _target = p;
      _revealed = false;
      _seconds = 15;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 0) {
        t.cancel();
        setState(() => _revealed = true);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _target;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quem é esse Pokémon?'),
        actions: [
          IconButton(onPressed: _loadRandom, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Center(
        child: p == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      ColorFiltered(
                        colorFilter: ColorFilter.mode(Colors.black, _revealed ? BlendMode.dst : BlendMode.srcATop),
                        child: CachedNetworkImage(imageUrl: p.imageUrl, height: 240, fit: BoxFit.contain),
                      ),
                      if (!_revealed)
                        Positioned(
                          bottom: 8,
                          child: Text('$_seconds', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_revealed) ...[
                    Text(p.name.toUpperCase(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 6,
                      children: p.types.map((t) => Chip(label: Text(t.toUpperCase()))).toList(),
                    ),
                  ] else ...[
                    ElevatedButton(
                      onPressed: () => setState(() => _revealed = true),
                      child: const Text('Revelar'),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
