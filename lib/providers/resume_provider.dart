import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/resume.dart';
import '../services/local_storage_service.dart';

part 'resume_provider.g.dart';

@riverpod
class ResumeNotifier extends _$ResumeNotifier {
  @override
  List<Resume> build() {
    return LocalStorageService.resumeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> addResume(Resume resume) async {
    await LocalStorageService.resumeBox.put(resume.id, resume);
    state = LocalStorageService.resumeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> updateResume(Resume resume) async {
    final updatedResume = resume.copyWith();
    await LocalStorageService.resumeBox.put(updatedResume.id, updatedResume);
    state = LocalStorageService.resumeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> deleteResume(String id) async {
    // Check if any application is using this resume
    final applications = LocalStorageService.applicationBox.values.toList();
    final isLinked = applications.any((app) => app.resumeId == id);
    if (isLinked) {
      throw Exception('Cannot delete resume as it is linked to one or more job applications.');
    }

    await LocalStorageService.resumeBox.delete(id);
    state = LocalStorageService.resumeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
}
