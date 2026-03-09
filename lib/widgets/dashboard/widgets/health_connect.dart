/*
 * This file is part of wger Workout Manager <https://github.com/wger-project>.
 * Copyright (c)  2026 wger Team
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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wger/helpers/health_connect.dart';
import 'package:wger/providers/health_connect.dart';
import 'package:wger/providers/user.dart';
import 'package:wger/widgets/measurements/charts.dart';
import 'package:wger/widgets/measurements/helpers.dart';

class DashboardHealthConnectWidget extends StatelessWidget {
  const DashboardHealthConnectWidget();
  
  @override
  Widget build(BuildContext context) {
    final profile = context.read<UserProvider>().profile;
    final healthConnectProvider = context.read<HealthConnectProvider>();

    final (entriesAll, entries7dAvg) = sensibleRange(
      healthConnectProvider.items.map((e) => MeasurementChartEntry(e.healthconnect, e.date)).toList(),
    );

    return Consumer<HealthConnectProvider>(
      builder: (context, _, _) => Card(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () async {
                await importHealthData();
              },
              child: Text("Test Health Connect"),
            )
          ],
        ),
      ),
    );
  }
}
