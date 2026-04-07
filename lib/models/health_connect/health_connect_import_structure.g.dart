// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_connect_import_structure.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthConnectImportStructure _$HealthConnectImportStructureFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'value', 'date']);
  return HealthConnectImportStructure(
    weights: json['weights'] as List<HealthConnectEntry>,
    steps: json['steps'] as List<HealthConnectEntry>,
    energyBurned: json['energy_burned'] as List<HealthConnectEntry>,
  );
}

Map<String, dynamic> _$HealthConnectImportStructureToJson(HealthConnectImportStructure instance) => <String, dynamic>{
      'weights': instance.weights.map((e) => e.toJson()).toList(),
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'energy_burned': instance.energyBurned.map((e) => e.toJson()).toList(),
      'finished': instance.finished,
};
