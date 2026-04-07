/*
 * This file is part of wger Workout Manager <https://github.com/wger-project>.
 * Copyright (c) 2020 - 2026 wger Team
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

import 'dart:async';
import 'dart:math';
import 'package:flutter_html/flutter_html.dart';
import 'package:health/health.dart';
import 'package:wger/models/health_connect/health_connect_entry.dart';
import 'package:wger/models/health_connect/health_connect_import_structure.dart';

Future<HealthConnectImportStructure> extractHealthData(DateTime lastSyncDateTime) async
{
  final Health health = Health();

  // First check if Health Connect is available
  // final bool isHealthConnectAvailable = await health.isHealthConnectAvailable();
  // print('Health Connect available: $isHealthConnectAvailable');
  
  await health.configure();

  final types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.WORKOUT,
    HealthDataType.WEIGHT
  ];

  final bool granted = await health.requestAuthorization(types);

  // print('Health permissions granted: $granted');

  final HealthConnectImportStructure importStructure = HealthConnectImportStructure();

  if (!granted) 
  {
    return importStructure;
  }

  final now = DateTime.now();

  final List<HealthDataPoint> data =
      await health.getHealthDataFromTypes(endTime: now, startTime: lastSyncDateTime, types: types);

  // Just extract what the server's currently using first.
  for (final point in data) {
    final healthValue = point.value;

    late num? numericHealthValue = null;

    if (healthValue is NumericHealthValue){
      numericHealthValue = healthValue.numericValue;
    }

    if (numericHealthValue == null){
      continue;
    }

    switch(point.type)
    {
      case HealthDataType.STEPS:
        importStructure.weights.add(
          HealthConnectEntry(
            value: numericHealthValue.round(),
            date: point.dateFrom,
            source: point.sourceName
          )
        );
        break;
      case  HealthDataType.ACTIVE_ENERGY_BURNED:
        importStructure.energyBurned.add(
          HealthConnectEntry(
            value: numericHealthValue.round(),
            date: point.dateFrom,
            source: point.sourceName
          )
        );
        break;
      case HealthDataType.WEIGHT:
        importStructure.weights.add(
          HealthConnectEntry(
            value: numericHealthValue.round(),
            date: point.dateFrom,
            source: point.sourceName
          )
        );
        break;
      default:
        break;
    }
  }

  return importStructure;
  
  //print(data);

  //for (var point in data) {
  //  if (point.sourceName.contains("Polar"))
  //  {
  //    print("Source: ${point.sourceName}");
  //  }
  //}
}

Future<List<HealthConnectImportStructure>> batchHealthData(HealthConnectImportStructure data, int batchSize) async
{
    final List<HealthConnectImportStructure> batches = [];
    
    final int maxListLen = max(max(data.weights.length, data.energyBurned.length), data.steps.length);

    for (int i = 0; i < maxListLen; i += batchSize) {
      batches.add(
        HealthConnectImportStructure(
          weights:      i > data.weights.length      ? [] : data.weights.sublist(     i, i + batchSize > data.weights.length      ? data.weights.length      : i + batchSize), 
          steps:        i > data.steps.length        ? [] : data.steps.sublist(       i, i + batchSize > data.steps.length        ? data.steps.length        : i + batchSize), 
          energyBurned: i > data.energyBurned.length ? [] : data.energyBurned.sublist(i, i + batchSize > data.energyBurned.length ? data.energyBurned.length : i + batchSize)
        )
      );
    }

    return batches;
}

Future<void> fetchHealthData() async 
{
  final Health health = Health();
  final now = DateTime.now();
  final yesterday = now.subtract(Duration(days: 1));

  List<HealthDataPoint> data = await health.getHealthDataFromTypes(
    startTime: yesterday,
    endTime: now,
    types: [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED
    ],
  );

  for (var point in data) {
    print(point);
  }
}