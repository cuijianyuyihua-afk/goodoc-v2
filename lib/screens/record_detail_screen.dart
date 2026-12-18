import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_store.dart';

import '../models/demo_models.dart';
import '../widgets/common.dart';

class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({super.key, required this.record});
  final MedicalRecord record;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('진료기록 상세')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const DemoNotice(),
                const SizedBox(height: 15),
                RecordDetailContent(record: record),
              ],
            ),
          ),
        ),
      );
}

class RecordDetailContent extends StatelessWidget {
  const RecordDetailContent({super.key, required this.record});
  final MedicalRecord record;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('진료 정보 통합 조회', subtitle: '기록·처방·비용 상세 내용'),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ColoredLabel(record.status, icon: Icons.check_circle_outline),
                  const SizedBox(height: 14),
                  Text(
                    record.hospital,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${record.date}  ·  ${record.department}',
                    style: const TextStyle(color: Colors.blueGrey),
                  ),
                  const Divider(height: 28),
                  KeyValue(label: '진료 내용 (원문 예시)', value: record.diagnosis),
                  const SizedBox(height: 12),
                  KeyValue(label: '처방 정보 (가상)', value: record.prescription),
                  const SizedBox(height: 12),
                  KeyValue(label: '의료진 안내 (가상)', value: record.doctorNote),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '비용 한눈에 보기',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: KeyValue(
                          label: '진료비',
                          value: won(record.consultationCost),
                        ),
                      ),
                      Expanded(
                        child: KeyValue(
                          label: '조제비',
                          value: won(record.pharmacyCost),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  KeyValue(
                    label: '비용 합계',
                    value: won(record.totalCost),
                    emphasis: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          // A-4: ExpansionTile — 쉬운 의료 용어 설명 (P02)
          Card(
            child: ExpansionTile(
              initiallyExpanded: true,
              title: const Text(
                '쉬운 의료 설명 / Easy explanation',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(record.diagnosisSimple),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    record.diagnosisEn,
                    style: const TextStyle(color: Colors.blueGrey),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    final store = context.read<AppStore>();
                    if (Navigator.of(context).canPop())
                      Navigator.of(context).pop();
                    store.selectPage(3);
                  },
                  icon: const Icon(Icons.medication_outlined),
                  label: const Text('복약 일정 관리로 이동'),
                ),
                OutlinedButton.icon(
                  onPressed: () => showMedicalWarning(context),
                  icon: const Icon(Icons.warning_amber_outlined),
                  label: const Text('의료 정보 주의 문구 보기'),
                ),
              ],
            ),
          ),
        ],
      );
}
