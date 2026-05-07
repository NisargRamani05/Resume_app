import 'package:hive_flutter/hive_flutter.dart';
import '../models/resume.dart';
import '../models/application.dart';

class LocalStorageService {
  static const String resumeBoxName = 'resumes';
  static const String applicationBoxName = 'applications';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(ResumeAdapter());
    Hive.registerAdapter(EducationAdapter());
    Hive.registerAdapter(ExperienceAdapter());
    Hive.registerAdapter(ApplicationStatusAdapter());
    Hive.registerAdapter(SyncStatusAdapter());
    Hive.registerAdapter(ApplicationAdapter());
    Hive.registerAdapter(StatusHistoryAdapter());

    // Safely Open Boxes (Clear if schema changed)
    try {
      await Hive.openBox<Resume>(resumeBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(resumeBoxName);
      await Hive.openBox<Resume>(resumeBoxName);
    }

    try {
      await Hive.openBox<Application>(applicationBoxName);
    } catch (e) {
      await Hive.deleteBoxFromDisk(applicationBoxName);
      await Hive.openBox<Application>(applicationBoxName);
    }
  }

  static Box<Resume> get resumeBox => Hive.box<Resume>(resumeBoxName);
  static Box<Application> get applicationBox => Hive.box<Application>(applicationBoxName);
}
