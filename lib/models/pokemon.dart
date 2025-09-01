class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final String shinyImageUrl;
  final List<String> types;
  final int height;
  final int weight;
  final int baseExperience;
  final List<String> abilities;
  final List<Map<String, dynamic>> stats;
  final List<String> heldItems;
  final List<String> moves;
  final String cryUrl;
  final Map<String, dynamic> sprites;

  Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.shinyImageUrl,
    required this.types,
    required this.height,
    required this.weight,
    required this.baseExperience,
    required this.abilities,
    required this.stats,
    required this.heldItems,
    required this.moves,
    required this.cryUrl,
    required this.sprites,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      id: json['id'],
      name: json['name'],
      imageUrl: json['sprites']['other']['official-artwork']['front_default'] ?? '',
      shinyImageUrl: json['sprites']['other']['official-artwork']['front_shiny'] ?? '',
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      height: json['height'],
      weight: json['weight'],
      baseExperience: json['base_experience'] ?? 0,
      abilities: (json['abilities'] as List)
          .map((a) => a['ability']['name'] as String)
          .toList(),
      stats: (json['stats'] as List)
          .map((s) => {
                'name': s['stat']['name'],
                'base': s['base_stat'],
                'effort': s['effort'],
              })
          .toList(),
      heldItems: (json['held_items'] as List)
          .map((i) => i['item']['name'] as String)
          .toList(),
      moves: (json['moves'] as List)
          .map((m) => m['move']['name'] as String)
          .toList(),
      cryUrl: json['cries'] != null ? (json['cries']['latest'] ?? '') : '',
      sprites: json['sprites'] ?? {},
    );
  }
}
