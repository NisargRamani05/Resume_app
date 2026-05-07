import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/application.dart';
import 'application_provider.dart';

class FilterState {
  final String query;
  final ApplicationStatus? statusFilter;
  final String? resumeFilter;
  final String sortOption;

  FilterState({
    this.query = '',
    this.statusFilter,
    this.resumeFilter,
    this.sortOption = 'Latest Applied',
  });

  FilterState copyWith({
    String? query,
    ApplicationStatus? statusFilter,
    bool clearStatus = false,
    String? resumeFilter,
    bool clearResume = false,
    String? sortOption,
  }) {
    return FilterState(
      query: query ?? this.query,
      statusFilter: clearStatus ? null : (statusFilter ?? this.statusFilter),
      resumeFilter: clearResume ? null : (resumeFilter ?? this.resumeFilter),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

class SearchFilterNotifier extends Notifier<FilterState> {
  @override
  FilterState build() => FilterState();

  void updateQuery(String query) => state = state.copyWith(query: query);
  
  void updateStatusFilter(ApplicationStatus? status) {
    if (status == null) {
      state = state.copyWith(clearStatus: true);
    } else {
      state = state.copyWith(statusFilter: status);
    }
  }

  void updateResumeFilter(String? resumeId) {
    if (resumeId == null) {
      state = state.copyWith(clearResume: true);
    } else {
      state = state.copyWith(resumeFilter: resumeId);
    }
  }

  void updateSortOption(String sortOption) => state = state.copyWith(sortOption: sortOption);

  void resetFilters() => state = FilterState(query: state.query);
}

final searchFilterNotifierProvider = NotifierProvider<SearchFilterNotifier, FilterState>(() {
  return SearchFilterNotifier();
});

final filteredApplicationsProvider = Provider<List<Application>>((ref) {
  final applications = ref.watch(applicationNotifierProvider);
  final filterState = ref.watch(searchFilterNotifierProvider);

  var result = applications;

  // Search filter
  if (filterState.query.isNotEmpty) {
    final queryLower = filterState.query.toLowerCase();
    result = result.where((app) {
      return app.companyName.toLowerCase().contains(queryLower) ||
             app.jobRole.toLowerCase().contains(queryLower);
    }).toList();
  }

  // Status filter
  if (filterState.statusFilter != null) {
    result = result.where((app) => app.status == filterState.statusFilter).toList();
  }

  // Resume filter
  if (filterState.resumeFilter != null) {
    result = result.where((app) => app.resumeId == filterState.resumeFilter).toList();
  }

  // Sorting
  switch (filterState.sortOption) {
    case 'Latest Applied':
      result = result.toList()..sort((a, b) => b.dateApplied.compareTo(a.dateApplied));
      break;
    case 'Oldest Applied':
      result = result.toList()..sort((a, b) => a.dateApplied.compareTo(b.dateApplied));
      break;
    case 'Company A-Z':
      result = result.toList()..sort((a, b) => a.companyName.compareTo(b.companyName));
      break;
    case 'Status':
      result = result.toList()..sort((a, b) => a.status.index.compareTo(b.status.index));
      break;
  }

  return result;
});
