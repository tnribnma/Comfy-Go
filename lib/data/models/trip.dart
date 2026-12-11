import 'activity.dart';

class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.destinationId,
    required this.destinationName,
    required this.destinationCountry,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    this.notes = '',
    this.activities = const [],
    this.gradientIndex = 0,
    this.status = TripStatus.planned,
    this.checklist = const [],
    this.journal = const [],
  });

  final String id;
  final String title;
  final String destinationId;
  final String destinationName;
  final String destinationCountry;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final String notes;
  final List<Activity> activities;
  final int gradientIndex;

  /// One of [TripStatus.planned], [TripStatus.travelling],
  /// [TripStatus.completed].
  final String status;
  final List<ChecklistItem> checklist;

  /// Dated diary entries written during the trip.
  final List<JournalEntry> journal;

  List<JournalEntry> get sortedJournal {
    final list = [...journal];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  bool get isTravelling => status == TripStatus.travelling;
  bool get isCompleted => status == TripStatus.completed;

  String get destinationLabel => '$destinationName, $destinationCountry';

  int get durationDays => endDate.difference(startDate).inDays + 1;

  bool get isUpcoming => _startDay.isAfter(DateTime.now());
  bool get isOngoing =>
      !_startDay.isAfter(DateTime.now()) && !_endDay.isBefore(DateTime.now());
  bool get isPast => _endDay.isBefore(DateTime.now());

  DateTime get _startDay =>
      DateTime(startDate.year, startDate.month, startDate.day);
  DateTime get _endDay => DateTime(endDate.year, endDate.month, endDate.day);

  bool get hasItinerary => activities.isNotEmpty;

  List<Activity> get sortedActivities {
    final list = [...activities];
    list.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      final aMinutes = a.time == null ? -1 : a.time!.hour * 60 + a.time!.minute;
      final bMinutes = b.time == null ? -1 : b.time!.hour * 60 + b.time!.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return list;
  }

  Map<DateTime, List<Activity>> get activitiesByDay {
    final grouped = <DateTime, List<Activity>>{};
    for (final activity in sortedActivities) {
      final day = DateTime(
        activity.date.year,
        activity.date.month,
        activity.date.day,
      );
      grouped.putIfAbsent(day, () => []).add(activity);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  Trip copyWith({
    String? id,
    String? title,
    String? destinationId,
    String? destinationName,
    String? destinationCountry,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    String? notes,
    List<Activity>? activities,
    int? gradientIndex,
    String? status,
    List<ChecklistItem>? checklist,
    List<JournalEntry>? journal,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      destinationCountry: destinationCountry ?? this.destinationCountry,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      activities: activities ?? this.activities,
      gradientIndex: gradientIndex ?? this.gradientIndex,
      status: status ?? this.status,
      checklist: checklist ?? this.checklist,
      journal: journal ?? this.journal,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'destinationId': destinationId,
    'destinationName': destinationName,
    'destinationCountry': destinationCountry,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'notes': notes,
    'gradientIndex': gradientIndex,
    'status': status,
    'checklist': checklist.map((item) => item.toJson()).toList(),
    'journal': journal.map((entry) => entry.toJson()).toList(),
    'activities': activities.map((a) => a.toJson()).toList(),
  };

  factory Trip.fromJson(Map<String, dynamic> json) {
    final rawActivities = json['activities'];
    final rawChecklist = json['checklist'];
    final rawJournal = json['journal'];
    return Trip(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'My trip',
      destinationId: json['destinationId'] as String? ?? '',
      destinationName: json['destinationName'] as String? ?? '',
      destinationCountry: json['destinationCountry'] as String? ?? '',
      startDate:
          DateTime.tryParse(json['startDate'] as String? ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['endDate'] as String? ?? '') ?? DateTime.now(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String? ?? '',
      gradientIndex: (json['gradientIndex'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? TripStatus.planned,
      checklist: rawChecklist is List
          ? rawChecklist
                .whereType<Map<String, dynamic>>()
                .map(ChecklistItem.fromJson)
                .toList()
          : const [],
      journal: rawJournal is List
          ? rawJournal
                .whereType<Map<String, dynamic>>()
                .map(JournalEntry.fromJson)
                .toList()
          : const [],
      activities: rawActivities is List
          ? rawActivities
                .whereType<Map<String, dynamic>>()
                .map(Activity.fromJson)
                .toList()
          : const [],
    );
  }
}

class TripStatus {
  TripStatus._();

  static const String planned = 'planned';
  static const String travelling = 'travelling';
  static const String completed = 'completed';
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.date,
    required this.title,
    this.body = '',
  });

  final String id;
  final DateTime date;
  final String title;
  final String body;

  JournalEntry copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? body,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'title': title,
    'body': body,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.done = false,
  });

  final String id;
  final String title;
  final bool done;

  ChecklistItem copyWith({String? id, String? title, bool? done}) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      done: json['done'] as bool? ?? false,
    );
  }
}
