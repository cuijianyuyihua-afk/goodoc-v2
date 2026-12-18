int asInt(Object? value) => value is num ? value.toInt() : 0;
String asText(Object? value) => value?.toString() ?? '';

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.date,
    required this.hospital,
    required this.department,
    required this.status,
    required this.diagnosis,
    required this.diagnosisSimple,
    required this.diagnosisEn,
    required this.doctorNote,
    required this.prescription,
    required this.consultationCost,
    required this.pharmacyCost,
  });

  final String id;
  final String date;
  final String hospital;
  final String department;
  final String status;
  final String diagnosis;
  final String diagnosisSimple;
  final String diagnosisEn;
  final String doctorNote;
  final String prescription;
  final int consultationCost;
  final int pharmacyCost;

  int get totalCost => consultationCost + pharmacyCost;

  factory MedicalRecord.fromJson(Map<String, dynamic> json) => MedicalRecord(
        id: asText(json['id']),
        date: asText(json['date']),
        hospital: asText(json['hospital']),
        department: asText(json['department']),
        status: asText(json['status']),
        diagnosis: asText(json['diagnosis']),
        diagnosisSimple: asText(json['diagnosisSimple']),
        diagnosisEn: asText(json['diagnosisEn']),
        doctorNote: asText(json['doctorNote']),
        prescription: asText(json['prescription']),
        consultationCost: asInt(json['consultationCost']),
        pharmacyCost: asInt(json['pharmacyCost']),
      );
}

class MedicalTerm {
  const MedicalTerm({
    required this.id,
    required this.term,
    required this.simple,
    required this.english,
  });
  final String id;
  final String term;
  final String simple;
  final String english;
  factory MedicalTerm.fromJson(Map<String, dynamic> json) => MedicalTerm(
        id: asText(json['id']),
        term: asText(json['term']),
        simple: asText(json['simple']),
        english: asText(json['english']),
      );
}

class MedicineInfo {
  const MedicineInfo({
    required this.id,
    required this.name,
    required this.date,
    required this.schedule,
    required this.description,
    required this.linkedRecordId,
  });
  final String id;
  final String name;
  final String date;
  final String schedule;
  final String description;
  final String linkedRecordId;
  factory MedicineInfo.fromJson(Map<String, dynamic> json) => MedicineInfo(
        id: asText(json['id']),
        name: asText(json['name']),
        date: asText(json['date']),
        schedule: asText(json['schedule']),
        description: asText(json['description']),
        linkedRecordId: asText(json['linkedRecordId']),
      );
}

// A user-entered fictional schedule, not a prescription or medical instruction.
class MedicationPlan {
  const MedicationPlan({
    required this.id,
    required this.name,
    required this.time,
    this.note = '',
    this.completedOn = '',
  });
  final String id;
  final String name;
  final String time; // HH:mm (24-hour)
  final String note;
  final String completedOn; // YYYY-MM-DD; a separate check for each day

  factory MedicationPlan.fromJson(Map<String, dynamic> json) => MedicationPlan(
        id: asText(json['id']),
        name: asText(json['name']),
        time: asText(json['time']),
        note: asText(json['note']),
        completedOn: asText(json['completedOn']),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'time': time,
        'note': note,
        'completedOn': completedOn,
      };

  MedicationPlan copyWith({
    String? name,
    String? time,
    String? note,
    String? completedOn,
  }) =>
      MedicationPlan(
        id: id,
        name: name ?? this.name,
        time: time ?? this.time,
        note: note ?? this.note,
        completedOn: completedOn ?? this.completedOn,
      );

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  bool isCompleted(DateTime now) => completedOn == dateKey(now);

  bool isDue(DateTime now) {
    if (isCompleted(now) ||
        !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
      return false;
    }
    final parts = time.split(':');
    return now.hour * 60 + now.minute >=
        int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String? validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return '일정 이름을 입력하세요.';
    if (name.length > 30) return '30자 이내로 입력하세요.';
    return null;
  }

  static String? validateTime(String? value) {
    if (!RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(value?.trim() ?? '')) {
      return '24시간제 HH:mm 형식으로 입력하세요. (예: 09:00)';
    }
    return null;
  }

  static String? validateNote(String? value) =>
      (value?.trim().length ?? 0) > 100 ? '100자 이내로 입력하세요.' : null;
}
