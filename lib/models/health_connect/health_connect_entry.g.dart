// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_connect_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthConnectEntry _$HealthConnectEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'value', 'date']);
  return HealthConnectEntry(
    id: (json['id'] as num?)?.toInt(),
    value: stringToNum(json['value'] as String?),
    date: utcIso8601ToLocalDate(json['date'] as String),
  );
}

Map<String, dynamic> _$HealthConnectEntryToJson(HealthConnectEntry instance) => <String, dynamic>{
  'id': instance.id,
  'value': numToString(instance.value),
  'source': instance.source,
  'date': dateToUtcIso8601(instance.date),
};
