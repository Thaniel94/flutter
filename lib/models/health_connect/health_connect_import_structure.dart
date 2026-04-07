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
import 'package:wger/models/health_connect/health_connect_entry.dart';

part 'health_connect_import_structure.g.dart';

@JsonSerializable(explicitToJson: true)
class HealthConnectImportStructure 
{
  final List<HealthConnectEntry> weights;

  final List<HealthConnectEntry> steps;

  @JsonKey(name: 'energy_burned')
  final List<HealthConnectEntry> energyBurned;

  final bool finished = false;

  HealthConnectImportStructure({
    List<HealthConnectEntry>? weights,
    List<HealthConnectEntry>? steps,
    List<HealthConnectEntry>? energyBurned,
  })  : weights = weights ?? [],
        steps = steps ?? [],
        energyBurned = energyBurned ?? [];

  // Boilerplate
  factory HealthConnectImportStructure.fromJson(Map<String, dynamic> json) => _$HealthConnectImportStructureFromJson(json);

  Map<String, dynamic> toJson() => _$HealthConnectImportStructureToJson(this);
}
