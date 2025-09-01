import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../screens/pokemon_detail_screen.dart';
import '../services/history_service.dart';

class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;
  final VoidCallback? onTap;
  const PokemonCard({super.key, required this.pokemon, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bg = const Color(0xFFe53935);
    if (pokemon.types.isNotEmpty) {
      bg = _typeColor(pokemon.types.first);
    }
    return InkWell(
      borderRadius: BorderRadius.circular(20),
    onTap: () async {
        if (onTap != null) {
      onTap!();
        } else {
      // Record history on open
      await HistoryService().addViewed(pokemon);
      Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PokemonDetailScreen(pokemon: pokemon),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Detalhe superior
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 8, right: 8),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.blue[300],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.yellow[700],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green[400],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                  ),
                ],
              ),
            ),
            // Imagem
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: AspectRatio(
                aspectRatio: 1.2,
                child: CachedNetworkImage(
                  imageUrl: pokemon.imageUrl,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            // Display digital
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                pokemon.name.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00FF41),
                  fontFamily: 'Courier',
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            // Tipos
            Wrap(
              spacing: 4,
              children: pokemon.types
                  .map((type) => Chip(
                        label: Text(type.toUpperCase()),
                        backgroundColor: Colors.black.withOpacity(0.35),
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                        shape: StadiumBorder(side: BorderSide(color: Colors.white.withOpacity(0.6))),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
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
      return const Color(0xFFe53935);
  }
}
