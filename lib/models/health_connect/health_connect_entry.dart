/*
 * This file is part of wger Workout Manager <https://github.com/wger-project>.
 * Copyright (C) 2020, 2021 wger Team
 *
 * wger Workout Manager is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import 'package:json_annotation/json_annotation.dart';
import 'package:wger/helpers/json.dart';

part 'health_connect_entry.g.dart';

@JsonSerializable()
class HealthConnectEntry {
  @JsonKey(required: true)
  int? id;

  // @JsonKey(required: true, fromJson: stringToNum, toJson: numToString)
  // late num healthconnect = 0;

  @JsonKey(required: true, fromJson: utcIso8601ToLocalDate, toJson: dateToUtcIso8601)
  late DateTime date;

  @JsonKey(required: true)
  late int? value;

  // 'source' here does *not* does not determine the 'IntegrationSources' 
  // foreign key for health connect on the backend (this will always be 'health_connect').
  // It's just the health connect api's version of 'source', which is mapped to the 'IntegrationSources' table
  // for deduplication (Apparently health connect does not offer the ability to 
  // aggregate sources on its side on flutter.)
  @JsonKey(required: true)
  late String source;

  HealthConnectEntry({this.id, value, DateTime? date, String? source}) {
    this.date = date ?? DateTime.now();
    this.source = source ?? 'unknown';
    this.value = value;
  }

  HealthConnectEntry copyWith({int? id, int? value, DateTime? date, String? source}) => HealthConnectEntry(
    id: id,
    value: value ?? this.value,
    date: date ?? this.date,
    source: source ?? this.source
  );

  // Boilerplate
  factory HealthConnectEntry.fromJson(Map<String, dynamic> json) => _$HealthConnectEntryFromJson(json);

  Map<String, dynamic> toJson() => _$HealthConnectEntryToJson(this);
}
