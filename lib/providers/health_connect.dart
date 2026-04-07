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

import 'dart:math' as math;
import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:wger/core/exceptions/http_exception.dart';
import 'package:wger/helpers/consts.dart';
import 'package:wger/helpers/health_connect.dart';
import 'package:wger/models/health_connect/health_connect_entry.dart';
import 'package:wger/models/health_connect/health_connect_import_structure.dart';
import 'package:wger/providers/base_provider.dart';

import 'package:wger/providers/auth.dart';
import 'package:wger/providers/helpers.dart';

class HealthConnectProvider with ChangeNotifier {
  final _logger = Logger('HealthConnectProvider');

  final WgerBaseProvider baseProvider;
  AuthProvider? auth;
  late http.Client client;

  static const HEALTH_CONNECT_URL = 'healthconnectentry';
  static const HEALTH_CONNECT_IMPORT_URL = '/api/v2/thirdparty-integration/import-health-connect/';
  static const HEALTH_CONNECT_LAST_SYNC_TIME_URL = '/api/v2/thirdparty-integration/get-last-health-connect-sync-time';

  List<HealthConnectEntry> _entries = [];

  HealthConnectProvider(
    this.baseProvider, {
    this.auth,
    http.Client? client,
  }) : client = client ?? http.Client();

  List<HealthConnectEntry> get items {
    return [..._entries];
  }

  set items(List<HealthConnectEntry> entries) {
    _entries = entries;
  }

  /// Clears all lists
  void clear() {
    _entries = [];
  }

  /// Returns the latest (newest) weight entry or null if there are none
  HealthConnectEntry? getNewestEntry() {
    return _entries.isNotEmpty ? _entries.first : null;
  }

  HealthConnectEntry findById(int id) {
    return _entries.firstWhere((plan) => plan.id == id);
  }

  HealthConnectEntry? findByDate(DateTime date) {
    try {
      return _entries.firstWhere((plan) => plan.date == date);
    } on StateError {
      return null;
    }
  }

  Future<List<HealthConnectEntry>> fetchAndSetEntries() async {
    _logger.info('Fetching all body weight entries');

    // Process the response
    final data = await baseProvider.fetchPaginated(
      baseProvider.makeUrl(
        HEALTH_CONNECT_URL,
        query: {'ordering': '-date', 'limit': API_MAX_PAGE_SIZE},
      ),
    );
    _entries = [];
    for (final entry in data) {
      _entries.add(HealthConnectEntry.fromJson(entry));
    }

    notifyListeners();
    return _entries;
  }

  Future<bool> importHealthData() async {
    // Create entry and return it
    final Uri lastHealthConnectSyncUri = Uri(scheme: 'http', host: '192.168.1.151', port:8000, path: HEALTH_CONNECT_LAST_SYNC_TIME_URL);

    //final lastHealthConnectSyncUri = Uri.parse(
    //  "http://localhost:8000/api/v2/thirdparty-integration/get-last-health-connect-sync-time/"
    //);

    final lastSyncDateTimeResponse = await getLastHealthConnectSync(lastHealthConnectSyncUri);

    final DateTime lastSyncDateTime = DateTime.parse(lastSyncDateTimeResponse['last_sync_time']);

    final HealthConnectImportStructure importStructure = await extractHealthData(lastSyncDateTime);

    const int batchSize = 50;

    final List<HealthConnectImportStructure> batchedImportStructures = await batchHealthData(importStructure, batchSize);

    print(batchedImportStructures);

    for(int i = 0; i < batchedImportStructures.length; i++)
    {
      final HealthConnectImportStructure batchedImportStructure = batchedImportStructures[i];

      print(batchedImportStructure.toJson());

      // final batchResponse = await baseProvider.post(batchedImportStructure.toJson(), baseProvider.makeUrl(HEALTH_CONNECT_IMPORT_URL));
    }

    //final data = await baseProvider.post(entries.toJson(), baseProvider.makeUrl(HEALTH_CONNECT_URL));
    //final HealthConnectEntry weightEntry = HealthConnectEntry.fromJson(data);
    //_entries.add(weightEntry);
    //_entries.sort((a, b) => b.date.compareTo(a.date));

    notifyListeners();
    return true;
  }

  /// Update an existing weight entry
  Future<void> editEntry(HealthConnectEntry entry) async {
    await baseProvider.patch(
      entry.toJson(),
      baseProvider.makeUrl(HEALTH_CONNECT_URL, id: entry.id),
    );
    notifyListeners();
  }

  Future<void> deleteEntry(int id) async {
    // Send the request and remove the entry from the list...
    final existingEntryIndex = _entries.indexWhere((element) => element.id == id);
    final existingHealthConnectEntry = _entries[existingEntryIndex];
    _entries.removeAt(existingEntryIndex);
    notifyListeners();

    final response = await baseProvider.deleteRequest(HEALTH_CONNECT_URL, id);

    // ...but that didn't work, put it back again
    if (response.statusCode >= 400) {
      _entries.insert(existingEntryIndex, existingHealthConnectEntry);
      notifyListeners();
      throw WgerHttpException(response);
    }
  }

  /// Fetch and retrieve the overview list of objects, returns the JSON parsed response
  /// with a simple retry mechanism for transient errors.
  Future<dynamic> getLastHealthConnectSync(
    Uri uri, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(milliseconds: 250),
    Duration timeout = DEFAULT_TIMEOUT,
    String? language,
  }) async {
    int attempt = 0;
    final random = math.Random();

    Future<void> wait(String reason) async {
      final backoff = (initialDelay.inMilliseconds * math.pow(2, attempt - 1)).toInt();
      final jitter = random.nextInt((backoff * 0.25).toInt() + 1); // up to 25% jitter
      final delay = backoff + jitter;
      _logger.info('Retrying fetch for $uri, attempt $attempt (${delay}ms), reason: $reason');

      await Future.delayed(Duration(milliseconds: delay));
    }

    while (true) {
      try {
        final response = await client
            .get(uri, headers: baseProvider.getDefaultHeaders(includeAuth: true, language: language))
            .timeout(timeout);

        if (response.statusCode >= 400) {
          // Retry on server errors (5xx); e.g. 502 might be transient
          if (response.statusCode >= 500 && attempt < maxRetries) {
            attempt++;
            await wait('status code ${response.statusCode}');
            continue;
          }
          throw WgerHttpException(response);
        }

        return json.decode(utf8.decode(response.bodyBytes)) as dynamic;
      } catch (e) {
        final isRetryable =
            e is SocketException || e is http.ClientException || e is TimeoutException;
        if (isRetryable && attempt < maxRetries) {
          attempt++;
          await wait(e.toString());
          continue;
        }

        rethrow;
      }
    }
  }
}
