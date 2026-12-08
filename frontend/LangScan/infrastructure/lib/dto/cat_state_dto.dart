import 'package:domain/entities/home/cat_state.dart';

class CatStateDto {
  final double thirst;
  final double hunger;
  final double boredom;
  final String lastUpdatedIso;

  CatStateDto({
    required this.thirst,
    required this.hunger,
    required this.boredom,
    required this.lastUpdatedIso,
  });

  factory CatStateDto.fromDomain(CatState s) => CatStateDto(
        thirst: s.thirst,
        hunger: s.hunger,
        boredom: s.boredom,
        lastUpdatedIso: s.lastUpdated.toUtc().toIso8601String(),
      );

  factory CatStateDto.fromJson(Map<String, dynamic> json) => CatStateDto(
        thirst: (json['thirst'] as num).toDouble(),
        hunger: (json['hunger'] as num).toDouble(),
        boredom: (json['boredom'] as num).toDouble(),
        lastUpdatedIso: json['lastUpdated'] as String,
      );

  Map<String, dynamic> toJson() => {
        'thirst': thirst,
        'hunger': hunger,
        'boredom': boredom,
        'lastUpdated': lastUpdatedIso,
      };

  CatState toDomain() => CatState(
        thirst: thirst,
        hunger: hunger,
        boredom: boredom,
        lastUpdated: DateTime.parse(lastUpdatedIso).toLocal(),
      );
}