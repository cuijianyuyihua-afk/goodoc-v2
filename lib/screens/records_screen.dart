import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/demo_models.dart';
import '../providers/app_store.dart';
import '../services/demo_api.dart';
import '../widgets/common.dart';
import 'record_detail_screen.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  void _open(
    BuildContext context,
    AppStore store,
    MedicalRecord record,
    bool wide,
  ) {
    store.selectRecord(record.id);
    if (!wide) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RecordDetailScreen(record: record),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final query = store.records;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DemoNotice(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: SectionTitle('나의 진료기록', subtitle: '진료·처방·진료비·조제비 통합 조회'),
              ),
              IconButton(
                tooltip: '데이터 다시 불러오기',
                icon: const Icon(Icons.refresh),
                onPressed: () => store.loadRecords(),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                '데모 상태:',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
              for (final mode in RecordsDemoMode.values)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(switch (mode) {
                    RecordsDemoMode.normal => '정상',
                    RecordsDemoMode.empty => '빈 목록',
                    RecordsDemoMode.error => '오류',
                  }),
                  selected: store.recordMode == mode,
                  onSelected: (_) => store.loadRecords(mode),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (var i = 0; i < 4; i++)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(['전체', '진료', '처방', '비용'][i]),
                  selected: store.recordFilter == i,
                  onSelected: (_) => store.selectFilter(i),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: QueryView<MedicalRecord>(
              query: query,
              onRetry: () => store.loadRecords(RecordsDemoMode.normal),
              emptyMessage: '아직 표시할 진료기록이 없습니다.',
              builder: (records) => LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 850;
                  final selected = records.firstWhere(
                    (r) => r.id == store.selectedRecordId,
                    orElse: () => records.first,
                  );
                  final items = ListView.separated(
                    padding: const EdgeInsets.fromLTRB(2, 2, 8, 20),
                    itemCount: records.length,
                    separatorBuilder: (_, i) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => RecordInfoCard(
                      record: records[i],
                      filter: store.recordFilter,
                      onOpen: () => _open(context, store, records[i], wide),
                    ),
                  );
                  if (!wide) return items;
                  return Row(
                    children: [
                      SizedBox(width: 410, child: items),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 24),
                          children: [
                            RecordDetailContent(
                              key: ValueKey(selected.id),
                              record: selected,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RecordInfoCard extends StatelessWidget {
  const RecordInfoCard({
    super.key,
    required this.record,
    required this.filter,
    required this.onOpen,
  });
  final MedicalRecord record;
  final int filter;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final selected = store.selectedRecordId == record.id;
    final expanded = store.expandedRecords.contains(record.id);
    return AnimatedContainer(
      duration: motionDuration(context),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: selected ? brandBlue : const Color(0xFFE1E8F1),
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        record.date,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ColoredLabel(record.status),
                    const Spacer(),
                    IconButton(
                      tooltip: '복약 안내 보기',
                      // A-5: IconButton — 복약 정보 안내 버튼 (P07)
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        showDragHandle: true,
                        builder: (ctx) => SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '복약 정보 안내',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 11),
                                Text('처방: ${record.prescription}'),
                                const SizedBox(height: 10),
                                const Text(
                                  '가상 데이터입니다. 실제 복약 방법은 의사·약사의 안내를 우선하세요.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(height: 15),
                              ],
                            ),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.medication_outlined,
                          color: brandBlue),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onOpen,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_hospital_outlined,
                        color: brandBlue,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.hospital,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              record.department,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.blueGrey),
                    ],
                  ),
                ),
                const Divider(height: 23),
                // A-3: Card — 진료·처방·조제비 통합 카드 (P07)
                if (filter == 0 || filter == 3)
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
                      Expanded(
                        child: KeyValue(
                          label: '합계',
                          value: won(record.totalCost),
                          emphasis: true,
                        ),
                      ),
                    ],
                  ),
                if (filter == 1)
                  KeyValue(label: '진료 내용', value: record.diagnosis),
                if (filter == 2)
                  KeyValue(label: '처방 내용', value: record.prescription),
                const SizedBox(height: 11),
                // P02: Match medical terminology to everyday language.
                // S3: Provider 상태 + AnimatedSize — 의료 용어 설명 (P02)
                if (filter != 3) ...[
                  TextButton.icon(
                    onPressed: () => store.toggleRecord(record.id),
                    icon:
                        Icon(expanded ? Icons.expand_less : Icons.expand_more),
                    label: const Text('쉬운 의료 설명'),
                  ),
                  AnimatedSize(
                    duration: motionDuration(context),
                    curve: Curves.easeOut,
                    alignment: Alignment.topLeft,
                    child: expanded
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.diagnosisSimple,
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                record.diagnosisEn,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('상세 확인'),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}
