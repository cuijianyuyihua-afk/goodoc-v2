import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/demo_models.dart';

enum RecordsDemoMode { normal, empty, error }

class DemoApi {
  DemoApi({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? defaultBaseUrl;
  final http.Client _client;
  final String baseUrl;
  static const String customBaseUrl = String.fromEnvironment('API_BASE_URL');
  static String get defaultBaseUrl {
    if (customBaseUrl.isNotEmpty) return customBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  Uri _uri(String resource) =>
      Uri.parse('${baseUrl.replaceFirst(RegExp(r"/+$"), "")}/$resource');
  static const _timeout = Duration(seconds: 8);
  static const _headers = {'Content-Type': 'application/json; charset=utf-8'};

  Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));
  void _check(http.Response response, String resource) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode} — $resource');
    }
  }

  Future<List<T>> _getList<T>(
    String resource,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final response = await _client.get(_uri(resource)).timeout(_timeout);
    _check(response, resource);
    final data = _decode(response);
    if (data is! List) throw const FormatException('JSON 리스트가 아닙니다.');
    return data.map((e) => parse(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<MedicalRecord>> getRecords(RecordsDemoMode mode) => _getList(
      switch (mode) {
        RecordsDemoMode.normal => 'records',
        RecordsDemoMode.empty => 'emptyRecords',
        RecordsDemoMode.error => 'intentionallyMissingRecords',
      },
      MedicalRecord.fromJson);

  Future<List<MedicalTerm>> getGlossary() =>
      _getList('glossary', MedicalTerm.fromJson);
  Future<List<MedicineInfo>> getMedicines() =>
      _getList('medicines', MedicineInfo.fromJson);
  Future<List<MedicationPlan>> getPlans() =>
      _getList('plans', MedicationPlan.fromJson);

  Future<MedicationPlan> savePlan(MedicationPlan plan) async {
    final resource =
        plan.id.isEmpty ? 'plans' : 'plans/${Uri.encodeComponent(plan.id)}';
    final body = jsonEncode(plan.toJson());
    final response = await (plan.id.isEmpty
            ? _client.post(_uri(resource), headers: _headers, body: body)
            : _client.patch(_uri(resource), headers: _headers, body: body))
        .timeout(_timeout);
    _check(response, resource);
    return MedicationPlan.fromJson(
      Map<String, dynamic>.from(_decode(response) as Map),
    );
  }

  Future<void> deletePlan(String id) async {
    final resource = 'plans/${Uri.encodeComponent(id)}';
    _check(await _client.delete(_uri(resource)).timeout(_timeout), resource);
  }

  void close() => _client.close();
}
