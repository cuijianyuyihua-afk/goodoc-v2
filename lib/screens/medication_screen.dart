import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/demo_models.dart';
import '../providers/app_store.dart';
import '../widgets/common.dart';

class MedicationScreen extends StatelessWidget {
  const MedicationScreen({super.key});

  Future<void> _edit(BuildContext context, [MedicationPlan? plan]) async {
    final store = context.read<AppStore>();
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PlanEditor(store: store, plan: plan),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('복약 일정이 서버에 저장되었습니다.')));
    }
  }

  Future<void> _change(
    BuildContext context,
    Future<void> Function() action,
    String message,
  ) async {
    try {
      await action();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('서버 저장에 실패했습니다. 목록을 새로고침한 후 다시 시도하세요.')),
        );
      }
    }
  }

  Future<void> _delete(BuildContext context, MedicationPlan plan) async {
    final store = context.read<AppStore>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('일정을 삭제할까요?'),
        content: Text(plan.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await _change(context, () => store.deletePlan(plan.id), '일정이 삭제되었습니다.');
    }
  }

  void _showMedicine(BuildContext context, MedicineInfo medicine) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                medicine.name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 15),
              KeyValue(label: '기록 날짜', value: medicine.date),
              const SizedBox(height: 14),
              KeyValue(label: '복약 일정 예시', value: medicine.schedule),
              const SizedBox(height: 14),
              Text(medicine.description),
              const SizedBox(height: 14),
              const DemoNotice(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final editable = store.plans.status == LoadStatus.ready && !store.writing;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const DemoNotice(),
            const SizedBox(height: 19),
            const SectionTitle(
              '복약 일정 관리',
              subtitle: '가상 일정의 기록 및 확인 · 실제 복약 지시가 아닙니다.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: editable ? () => _edit(context) : null,
                  icon: const Icon(Icons.add),
                  label: const Text('일정 추가'),
                ),
                OutlinedButton.icon(
                  onPressed: store.writing ? null : store.loadPlans,
                  icon: const Icon(Icons.refresh),
                  label: const Text('새로고침'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TodayPlanSummary(onOpen: null),
            const SizedBox(height: 12),
            if (store.writing) const LinearProgressIndicator(),
            QueryView<MedicationPlan>(
              query: store.plans,
              onRetry: store.loadPlans,
              emptyMessage: '저장된 일정이 없습니다. 일정 추가를 눌러 보세요.',
              builder: (items) => PlanClock(
                builder: (now) {
                  final plans = [...items]
                    ..sort((a, b) => a.time.compareTo(b.time));
                  return Column(
                    children: [
                      for (final plan in plans)
                        Padding(
                          key: ValueKey(plan.id),
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AnimatedContainer(
                            duration: motionDuration(context),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                              color: plan.isCompleted(now)
                                  ? const Color(0xFFEAF7F0)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: plan.isDue(now)
                                    ? brandBlue
                                    : const Color(0xFFE1E8F1),
                              ),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      plan.isCompleted(now)
                                          ? Icons.check_circle
                                          : Icons.schedule,
                                      color: brandBlue,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '${plan.time}  ${plan.name}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: '일정 수정',
                                      onPressed: editable
                                          ? () => _edit(context, plan)
                                          : null,
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    IconButton(
                                      tooltip: '일정 삭제',
                                      onPressed: editable
                                          ? () => _delete(context, plan)
                                          : null,
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                                if (plan.note.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Text(plan.note),
                                  ),
                                const SizedBox(height: 5),
                                Text(
                                  plan.isCompleted(now)
                                      ? '오늘 확인 완료'
                                      : plan.isDue(now)
                                          ? '확인할 시간이 지났습니다'
                                          : '확인 예정',
                                  style: TextStyle(
                                    color: plan.isDue(now)
                                        ? brandBlue
                                        : Colors.blueGrey,
                                  ),
                                ),
                                Material(
                                    type: MaterialType.transparency,
                                    child: CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text('오늘 일정 확인'),
                                      value: plan.isCompleted(now),
                                      onChanged: editable
                                          ? (checked) => _change(
                                                context,
                                                () => store.savePlan(
                                                  plan.copyWith(
                                                    completedOn: checked == true
                                                        ? MedicationPlan
                                                            .dateKey(
                                                            DateTime.now(),
                                                          )
                                                        : '',
                                                  ),
                                                ),
                                                checked == true
                                                    ? '오늘 일정 확인 완료'
                                                    : '오늘 확인을 취소했습니다.',
                                              )
                                          : null,
                                    )),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 26),
            const SectionTitle('처방 후 복약 정보', subtitle: '기존 진료기록과 연결된 가상 안내'),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: const Text('복약 일정 예시 보기'),
                value: store.showMedicineSchedule,
                onChanged: store.setMedicineSchedule,
              ),
            ),
            const SizedBox(height: 12),
            QueryView<MedicineInfo>(
              query: store.medicines,
              onRetry: store.loadMedicines,
              emptyMessage: '등록된 복약 정보가 없습니다.',
              builder: (items) => Column(
                children: [
                  for (final medicine in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.medication_outlined,
                            color: brandBlue,
                          ),
                          title: Text(
                            medicine.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            store.showMedicineSchedule
                                ? '${medicine.date} · ${medicine.schedule}'
                                : medicine.date,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showMedicine(context, medicine),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showMedicalWarning(context),
              icon: const Icon(Icons.info_outline),
              label: const Text('복약 안내 및 의료 정보 주의사항'),
            ),
          ],
        ),
      ),
    );
  }
}

// Refresh the foreground clock every 15 seconds. No background/OS notification.
class PlanClock extends StatefulWidget {
  const PlanClock({super.key, required this.builder});
  final Widget Function(DateTime) builder;
  @override
  State<PlanClock> createState() => _PlanClockState();
}

class _PlanClockState extends State<PlanClock> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(DateTime.now());
}

class TodayPlanSummary extends StatelessWidget {
  const TodayPlanSummary({super.key, this.onOpen});
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final query = store.plans;
    return PlanClock(
      builder: (now) {
        final ready = query.status == LoadStatus.ready;
        final total = ready ? query.items.length : 0;
        final done =
            ready ? query.items.where((p) => p.isCompleted(now)).length : 0;
        final due = ready ? query.items.where((p) => p.isDue(now)).length : 0;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_none, color: brandBlue),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '오늘 일정 알림',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (onOpen != null)
                      TextButton(onPressed: onOpen, child: const Text('일정 보기')),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: motionDuration(context),
                  child: Text(
                    ready
                        ? '확인 $done/$total건 · 시간이 지난 미확인 일정 $due건'
                        : query.status == LoadStatus.error
                            ? '서버 연결 실패 · 새로고침이 필요합니다.'
                            : '일정을 불러오는 중...',
                    key: ValueKey('${query.status}:$done:$total:$due'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 8),
                if (ready)
                  LinearProgressIndicator(value: total == 0 ? 0 : done / total),
                const SizedBox(height: 8),
                const Text(
                  '앱 안에서만 표시되는 알림입니다. 푸시·의료 판단 기능은 없습니다.',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
                if (query.status == LoadStatus.error)
                  TextButton(
                    onPressed: store.loadPlans,
                    child: const Text('다시 시도'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PlanEditor extends StatefulWidget {
  const PlanEditor({super.key, required this.store, this.plan});
  final AppStore store;
  final MedicationPlan? plan;
  @override
  State<PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<PlanEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _time;
  late final TextEditingController _note;
  bool _saving = false;
  String? _error;
  bool _requiresRefresh = false;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.plan?.name ?? '');
    _time = TextEditingController(text: widget.plan?.time ?? '');
    _note = TextEditingController(text: widget.plan?.note ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _time.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _requiresRefresh || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.plan;
      await widget.store.savePlan(
        MedicationPlan(
          id: existing?.id ?? '',
          name: _name.text.trim(),
          time: _time.text.trim(),
          note: _note.text.trim(),
          completedOn: existing?.completedOn ?? '',
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _requiresRefresh = true;
          _error = '저장에 실패했습니다. 닫은 뒤 목록을 새로고침해 저장 여부를 확인하세요.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.plan == null ? '복약 일정 추가' : '복약 일정 수정'),
        content: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '수업용 가상 일정만 입력하세요. 실제 처방·개인정보 입력 금지.',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('planName'),
                  controller: _name,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: '일정 이름 (필수)',
                    hintText: '예: 예시 약품 A',
                    border: OutlineInputBorder(),
                  ),
                  validator: MedicationPlan.validateName,
                  maxLength: 30,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('planTime'),
                  controller: _time,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: '확인 시간 (필수)',
                    hintText: '09:00',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: '시간 선택',
                      onPressed: _saving
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                                builder: (context, child) => MediaQuery(
                                  data: MediaQuery.of(context)
                                      .copyWith(alwaysUse24HourFormat: true),
                                  child: child!,
                                ),
                              );
                              if (picked != null && mounted) {
                                _time.text =
                                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                              }
                            },
                      icon: const Icon(Icons.access_time),
                    ),
                  ),
                  validator: MedicationPlan.validateTime,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _note,
                  enabled: !_saving,
                  maxLength: 100,
                  maxLines: 2,
                  validator: MedicationPlan.validateNote,
                  decoration: const InputDecoration(
                    labelText: '메모 (선택)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                if (_saving) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            key: const ValueKey('savePlan'),
            onPressed: _saving || _requiresRefresh ? null : _save,
            child: Text(_saving ? '저장 중...' : '저장'),
          ),
        ],
      );
}
