import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/application.dart';
import '../services/local_storage_service.dart';

part 'application_provider.g.dart';

@riverpod
class ApplicationNotifier extends _$ApplicationNotifier {
  @override
  List<Application> build() {
    return LocalStorageService.applicationBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  Future<void> addApplication(Application app) async {
    // Validate resume exists
    if (!LocalStorageService.resumeBox.containsKey(app.resumeId)) {
      throw Exception('Selected resume does not exist.');
    }

    await LocalStorageService.applicationBox.put(app.id, app);
    state = LocalStorageService.applicationBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  Future<void> updateApplication(Application app) async {
    if (!LocalStorageService.resumeBox.containsKey(app.resumeId)) {
      throw Exception('Selected resume does not exist.');
    }

    await LocalStorageService.applicationBox.put(app.id, app);
    state = LocalStorageService.applicationBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  Future<void> updateApplicationStatus(String appId, ApplicationStatus newStatus, {String? note}) async {
    final app = LocalStorageService.applicationBox.get(appId);
    if (app == null) throw Exception('Application not found.');
    
    if (app.status == newStatus) return;

    final newHistory = List<StatusHistory>.from(app.statusHistory)
      ..add(StatusHistory(status: newStatus, date: DateTime.now(), note: note));

    final updatedApp = app.copyWith(status: newStatus);
    updatedApp.statusHistory = newHistory;
    
    await LocalStorageService.applicationBox.put(updatedApp.id, updatedApp);
    state = LocalStorageService.applicationBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  Future<void> deleteApplication(String id) async {
    await LocalStorageService.applicationBox.delete(id);
    state = LocalStorageService.applicationBox.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }
}
