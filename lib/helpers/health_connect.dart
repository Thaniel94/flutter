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
import 'package:health/health.dart';

Future<void> importHealthData() async
{
  final Health health = Health();
  
  final types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.WORKOUT
  ];

  bool granted = await health.requestAuthorization(types);

  print("Health permissions granted: $granted");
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