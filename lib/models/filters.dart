class PokeFilters {
  final Set<String> types;
  final String? generation;

  const PokeFilters({this.types = const {}, this.generation});

  bool get isEmpty => types.isEmpty && generation == null;

  PokeFilters copyWith({Set<String>? types, String? generation}) {
    return PokeFilters(
      types: types ?? this.types,
      generation: generation ?? this.generation,
    );
  }
}
