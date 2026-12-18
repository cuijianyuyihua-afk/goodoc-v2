import 'package:flutter/foundation.dart';

import '../models/demo_models.dart';
import '../services/demo_api.dart';

enum LoadStatus { idle, loading, ready, error }

// Holds independent query states; a generation counter ignores late requests.
class QueryState<T> {
  LoadStatus status = LoadStatus.idle;
  List<T> items = const [];
  String? error;
  int _generation = 0;
}

class AppStore extends ChangeNotifier {
  AppStore(this.api);
  final DemoApi api;
  final records = QueryState<MedicalRecord>();
  final terms = QueryState<MedicalTerm>();
  final medicines = QueryState<MedicineInfo>();
  final plans = QueryState<MedicationPlan>();
  bool _disposed = false;
  int page = 0;
  int recordFilter = 0; // S2
  String? selectedRecordId; // S1
  RecordsDemoMode recordMode = RecordsDemoMode.normal; // S4
  bool showEnglish = true;
  bool showMedicineSchedule = true;
  final Set<String> expandedTerms = {}; // S3
  final Set<String> expandedRecords = {};
  bool writing = false;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void selectPage(int value, {int? filter}) {
    page = value;
    if (filter != null) recordFilter = filter;
    _changed();
    if (value == 1) loadRecordsIfIdle();
    if (value == 2 && terms.status == LoadStatus.idle) loadTerms();
    if (value == 3) {
      if (medicines.status == LoadStatus.idle) loadMedicines();
      if (plans.status == LoadStatus.idle) loadPlans();
    }
    if (value == 0 && plans.status == LoadStatus.idle) loadPlans();
  }

  void selectRecord(String id) {
    selectedRecordId = id;
    _changed();
  }

  void selectFilter(int value) {
    recordFilter = value;
    _changed();
  }

  void setEnglish(bool value) {
    showEnglish = value;
    _changed();
  }

  void setMedicineSchedule(bool value) {
    showMedicineSchedule = value;
    _changed();
  }

  void toggleTerm(String id) {
    if (!expandedTerms.add(id)) expandedTerms.remove(id);
    _changed();
  }

  void toggleRecord(String id) {
    if (!expandedRecords.add(id)) expandedRecords.remove(id);
    _changed();
  }

  Future<void> _load<T>(
    QueryState<T> query,
    Future<List<T>> Function() request,
  ) async {
    final generation = ++query._generation;
    query.status = LoadStatus.loading;
    query.error = null;
    _changed();
    try {
      final items = await request();
      if (_disposed || generation != query._generation) return;
      query.items = List.unmodifiable(items);
      query.status = LoadStatus.ready;
    } catch (error) {
      if (_disposed || generation != query._generation) return;
      query.error = error.toString();
      query.status = LoadStatus.error;
    }
    _changed();
  }

  void loadRecordsIfIdle() {
    if (records.status == LoadStatus.idle) loadRecords();
  }

  Future<void> loadRecords([RecordsDemoMode? mode]) {
    if (mode != null) {
      recordMode = mode;
      selectedRecordId = null;
    }
    return _load(records, () => api.getRecords(recordMode));
  }

  Future<void> loadTerms() => _load(terms, api.getGlossary);
  Future<void> loadMedicines() => _load(medicines, api.getMedicines);
  Future<void> loadPlans() {
    if (writing) return Future.value();
    return _load(plans, api.getPlans);
  }

  Future<void> savePlan(MedicationPlan plan) async {
    final invalid = MedicationPlan.validateName(plan.name) ??
        MedicationPlan.validateTime(plan.time) ??
        MedicationPlan.validateNote(plan.note);
    if (invalid != null) throw ArgumentError(invalid);
    await _mutate(() async {
      final saved = await api.savePlan(plan);
      final next = plans.items.where((p) => p.id != saved.id).toList()
        ..add(saved);
      plans.items = List.unmodifiable(
        next..sort((a, b) => a.time.compareTo(b.time)),
      );
    });
  }

  Future<void> deletePlan(String id) => _mutate(() async {
        await api.deletePlan(id);
        plans.items = List.unmodifiable(plans.items.where((p) => p.id != id));
      });

  Future<void> _mutate(Future<void> Function() action) async {
    if (writing || plans.status != LoadStatus.ready) {
      throw StateError('목록을 먼저 불러오세요.');
    }
    writing = true;
    _changed();
    try {
      await action();
    } finally {
      writing = false;
      _changed();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    api.close();
    super.dispose();
  }
}
