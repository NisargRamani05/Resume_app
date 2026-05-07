import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'application.g.dart';

@HiveType(typeId: 3)
enum ApplicationStatus {
  @HiveField(0) applied,
  @HiveField(1) shortlisted,
  @HiveField(2) interviewScheduled,
  @HiveField(3) rejected,
  @HiveField(4) selected,
}

@HiveType(typeId: 6)
enum SyncStatus {
  @HiveField(0) synced,
  @HiveField(1) pendingSync,
  @HiveField(2) offlineCreated,
  @HiveField(3) offlineUpdated,
}

extension ApplicationStatusExtension on ApplicationStatus {
  String get displayName {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.interviewScheduled:
        return 'Interview Scheduled';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.selected:
        return 'Selected';
    }
  }
}

@HiveType(typeId: 4)
class Application extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String companyName;

  @HiveField(2)
  String jobRole;

  @HiveField(3)
  DateTime dateApplied;

  @HiveField(4)
  String resumeId; // Mapping to Resume

  @HiveField(5)
  ApplicationStatus status;

  @HiveField(6)
  String notes;

  @HiveField(7)
  List<StatusHistory> statusHistory;

  @HiveField(8)
  DateTime lastUpdated;

  @HiveField(9, defaultValue: SyncStatus.offlineCreated)
  SyncStatus syncStatus;

  Application({
    String? id,
    required this.companyName,
    required this.jobRole,
    required this.dateApplied,
    required this.resumeId,
    this.status = ApplicationStatus.applied,
    this.notes = '',
    List<StatusHistory>? statusHistory,
    DateTime? lastUpdated,
    this.syncStatus = SyncStatus.offlineCreated,
  })  : id = id ?? const Uuid().v4(),
        statusHistory = statusHistory ?? [StatusHistory(status: ApplicationStatus.applied, date: DateTime.now())],
        lastUpdated = lastUpdated ?? DateTime.now();

  Application copyWith({
    String? companyName,
    String? jobRole,
    DateTime? dateApplied,
    String? resumeId,
    ApplicationStatus? status,
    String? notes,
    SyncStatus? syncStatus,
  }) {
    List<StatusHistory> newHistory = List.from(statusHistory);
    if (status != null && status != this.status) {
      newHistory.add(StatusHistory(status: status, date: DateTime.now()));
    }

    return Application(
      id: id,
      companyName: companyName ?? this.companyName,
      jobRole: jobRole ?? this.jobRole,
      dateApplied: dateApplied ?? this.dateApplied,
      resumeId: resumeId ?? this.resumeId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      statusHistory: newHistory,
      lastUpdated: DateTime.now(),
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

@HiveType(typeId: 5)
class StatusHistory {
  @HiveField(0)
  ApplicationStatus status;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String? note;

  StatusHistory({
    required this.status,
    required this.date,
    this.note,
  });
}

class SyncStatusAdapter extends TypeAdapter<SyncStatus> {
  @override
  final int typeId = 6;

  @override
  SyncStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SyncStatus.synced;
      case 1:
        return SyncStatus.pendingSync;
      case 2:
        return SyncStatus.offlineCreated;
      case 3:
        return SyncStatus.offlineUpdated;
      default:
        return SyncStatus.offlineCreated;
    }
  }

  @override
  void write(BinaryWriter writer, SyncStatus obj) {
    switch (obj) {
      case SyncStatus.synced:
        writer.writeByte(0);
        break;
      case SyncStatus.pendingSync:
        writer.writeByte(1);
        break;
      case SyncStatus.offlineCreated:
        writer.writeByte(2);
        break;
      case SyncStatus.offlineUpdated:
        writer.writeByte(3);
        break;
    }
  }
}
