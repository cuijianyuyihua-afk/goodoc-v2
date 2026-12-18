import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goodoc_v2/main.dart';
import 'package:goodoc_v2/services/demo_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('home navigation and invalid plan form', (tester) async {
    await tester.pumpWidget(
      GoodocV2App(
        api: DemoApi(
          baseUrl: 'http://demo.invalid',
          client: MockClient((_) async => http.Response('[]', 200)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('굿닥 v2'), findsWidgets);
    expect(find.text('진료기록 바로가기'), findsOneWidget);
    await tester.tap(find.text('복약정보'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('savePlan')));
    await tester.pumpAndSettle();
    expect(find.text('일정 이름을 입력하세요.'), findsOneWidget);
    expect(find.textContaining('HH:mm'), findsWidgets);
    // Dispose the foreground timer before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('phone layout, record detail, errors and glossary state',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    http.Response jsonResponse(Object value, [int status = 200]) =>
        http.Response(jsonEncode(value), status,
            headers: {'content-type': 'application/json; charset=utf-8'});
    await tester.pumpWidget(GoodocV2App(
        api: DemoApi(
            baseUrl: 'http://demo.invalid',
            client: MockClient((request) async {
              switch (request.url.path) {
                case '/records':
                  return jsonResponse([
                    {
                      'id': 'r1',
                      'date': '2026.10.15',
                      'hospital': '가상병원',
                      'department': '내과',
                      'status': '진료 완료',
                      'diagnosis': '가상 진료',
                      'diagnosisSimple': '설명',
                      'diagnosisEn': 'Example',
                      'doctorNote': '가상',
                      'prescription': '가상',
                      'consultationCost': 1000,
                      'pharmacyCost': 500
                    }
                  ]);
                case '/intentionallyMissingRecords':
                  return jsonResponse({}, 404);
                case '/plans':
                  return jsonResponse([
                    {'id': 'p1', 'name': '가상 일정', 'time': '09:00'}
                  ]);
                case '/glossary':
                  return jsonResponse([
                    {
                      'id': 'g1',
                      'term': '조제비',
                      'simple': '쉬운 설명',
                      'english': 'Dispensing fee'
                    }
                  ]);
                default:
                  return jsonResponse([]);
              }
            }))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('진료기록 바로가기'));
    await tester.pumpAndSettle();
    expect(find.text('가상병원'), findsOneWidget);
    await tester.tap(find.text('상세 확인'));
    await tester.pumpAndSettle();
    expect(find.text('진료기록 상세'), findsOneWidget);
    expect(find.text('1,500원'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('빈 목록'));
    await tester.pumpAndSettle();
    expect(find.text('아직 표시할 진료기록이 없습니다.'), findsOneWidget);
    await tester.tap(find.text('오류'));
    await tester.pumpAndSettle();
    expect(find.textContaining('404'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('가상병원'), findsOneWidget);
    await tester.tap(find.text('의료설명'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('조제비'));
    await tester.pumpAndSettle();
    expect(find.text('EN: Dispensing fee'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('EN: Dispensing fee'), findsNothing);
    await tester.tap(find.text('복약정보'));
    await tester.pumpAndSettle();
    expect(find.text('09:00  가상 일정'), findsOneWidget);
    await tester.tap(find.text('의료설명'));
    await tester.pumpAndSettle();
    expect(find.text('쉬운 설명'), findsOneWidget);
    expect(find.text('EN: Dispensing fee'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
