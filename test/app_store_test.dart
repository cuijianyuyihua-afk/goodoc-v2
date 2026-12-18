import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:goodoc_v2/models/demo_models.dart';
import 'package:goodoc_v2/providers/app_store.dart';
import 'package:goodoc_v2/services/demo_api.dart';

http.Response response(Object value, [int code = 200]) => http.Response(
      jsonEncode(value),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('name/time/note validation and due state', () {
    expect(MedicationPlan.validateName('   '), isNotNull);
    expect(MedicationPlan.validateTime('25:99'), isNotNull);
    expect(MedicationPlan.validateTime('9:00'), isNotNull);
    expect(MedicationPlan.validateTime('09:00'), isNull);
    expect(
      MedicationPlan.validateNote(List.filled(101, 'x').join()),
      isNotNull,
    );
    const plan = MedicationPlan(id: 'p1', name: 'A', time: '09:00');
    expect(plan.isDue(DateTime(2026, 12, 18, 8, 59)), false);
    expect(plan.isDue(DateTime(2026, 12, 18, 9)), true);
    final completed = plan.copyWith(completedOn: '2026-12-18');
    expect(completed.isDue(DateTime(2026, 12, 18, 12)), false);
    expect(completed.isDue(DateTime(2026, 12, 19, 12)), true);
  });

  test('GET success, empty, error and retry', () async {
    final store = AppStore(
      DemoApi(
        baseUrl: 'http://demo.invalid',
        client: MockClient((request) async {
          return switch (request.url.path) {
            '/records' => response([
                {
                  'id': 'r1',
                  'hospital': '가상병원',
                  'consultationCost': 500,
                  'pharmacyCost': 200,
                },
              ]),
            '/emptyRecords' => response([]),
            _ => response({'error': 'not found'}, 404),
          };
        }),
      ),
    );
    addTearDown(store.dispose);
    final task = store.loadRecords();
    expect(store.records.status, LoadStatus.loading);
    await task;
    expect(store.records.status, LoadStatus.ready);
    expect(store.records.items.single.totalCost, 700);
    await store.loadRecords(RecordsDemoMode.empty);
    expect(store.records.items, isEmpty);
    await store.loadRecords(RecordsDemoMode.error);
    expect(store.records.status, LoadStatus.error);
    expect(store.records.error, contains('404'));
    await store.loadRecords(RecordsDemoMode.normal);
    expect(store.records.items.single.id, 'r1');
    store.selectRecord('r1');
    store.selectFilter(3);
    store.toggleRecord('r1');
    expect(store.selectedRecordId, 'r1');
    expect(store.recordFilter, 3);
    expect(store.expandedRecords, contains('r1'));
  });

  test('late response does not overwrite latest query', () async {
    final old = Completer<http.Response>();
    final store = AppStore(
      DemoApi(
        baseUrl: 'http://demo.invalid',
        client: MockClient((request) {
          return request.url.path == '/records'
              ? old.future
              : Future.value(response([]));
        }),
      ),
    );
    addTearDown(store.dispose);
    final a = store.loadRecords();
    await store.loadRecords(RecordsDemoMode.empty);
    old.complete(
      response([
        {'id': 'old'},
      ]),
    );
    await a;
    expect(store.recordMode, RecordsDemoMode.empty);
    expect(store.records.items, isEmpty);
  });

  test('create, update, failure keeps prior item, delete', () async {
    final calls = <String>[];
    final store = AppStore(
      DemoApi(
        baseUrl: 'http://demo.invalid',
        client: MockClient((request) async {
          calls.add(request.method);
          if (request.method == 'GET') return response([]);
          if (request.method == 'DELETE') return http.Response('', 204);
          final body = jsonDecode(request.body) as Map;
          if (body['name'] == 'fail') return response({}, 500);
          return response({
            'id': 'server-id',
            ...body,
          }, request.method == 'POST' ? 201 : 200);
        }),
      ),
    );
    addTearDown(store.dispose);
    await store.loadPlans();
    await store.savePlan(
      const MedicationPlan(id: '', name: '예시', time: '09:00'),
    );
    final saved = store.plans.items.single;
    expect(saved.id, 'server-id');
    await store.savePlan(saved.copyWith(time: '10:00'));
    expect(store.plans.items.single.time, '10:00');
    await expectLater(
      store.savePlan(saved.copyWith(name: 'fail')),
      throwsException,
    );
    expect(store.plans.items.single.name, '예시');
    expect(store.writing, false);
    await store.deletePlan(saved.id);
    expect(store.plans.items, isEmpty);
    expect(calls, ['GET', 'POST', 'PATCH', 'PATCH', 'DELETE']);
  });
}
