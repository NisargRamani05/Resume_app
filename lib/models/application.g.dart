// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ApplicationAdapter extends TypeAdapter<Application> {
  @override
  final int typeId = 4;

  @override
  Application read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Application(
      id: fields[0] as String?,
      companyName: fields[1] as String,
      jobRole: fields[2] as String,
      dateApplied: fields[3] as DateTime,
      resumeId: fields[4] as String,
      status: fields[5] as ApplicationStatus,
      notes: fields[6] as String,
      statusHistory: (fields[7] as List?)?.cast<StatusHistory>(),
      lastUpdated: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Application obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.companyName)
      ..writeByte(2)
      ..write(obj.jobRole)
      ..writeByte(3)
      ..write(obj.dateApplied)
      ..writeByte(4)
      ..write(obj.resumeId)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.statusHistory)
      ..writeByte(8)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StatusHistoryAdapter extends TypeAdapter<StatusHistory> {
  @override
  final int typeId = 5;

  @override
  StatusHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StatusHistory(
      status: fields[0] as ApplicationStatus,
      date: fields[1] as DateTime,
      note: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, StatusHistory obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.status)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ApplicationStatusAdapter extends TypeAdapter<ApplicationStatus> {
  @override
  final int typeId = 3;

  @override
  ApplicationStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ApplicationStatus.applied;
      case 1:
        return ApplicationStatus.shortlisted;
      case 2:
        return ApplicationStatus.interviewScheduled;
      case 3:
        return ApplicationStatus.rejected;
      case 4:
        return ApplicationStatus.selected;
      default:
        return ApplicationStatus.applied;
    }
  }

  @override
  void write(BinaryWriter writer, ApplicationStatus obj) {
    switch (obj) {
      case ApplicationStatus.applied:
        writer.writeByte(0);
        break;
      case ApplicationStatus.shortlisted:
        writer.writeByte(1);
        break;
      case ApplicationStatus.interviewScheduled:
        writer.writeByte(2);
        break;
      case ApplicationStatus.rejected:
        writer.writeByte(3);
        break;
      case ApplicationStatus.selected:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
