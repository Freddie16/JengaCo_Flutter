import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ProjectProvider extends ChangeNotifier {
  List<Project> _projects = [];
  Project? _selected;
  bool _loading = false;
  String? _error;

  List<Project> get projects => _projects;
  Project? get selected => _selected;
  bool get loading => _loading;
  String? get error => _error;

  void selectProject(Project p) {
    _selected = p;
    notifyListeners();
  }

  Future<void> loadProjects() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiService.getProjects();
      _projects = (data['projects'] as List)
          .map((p) => Project.fromJson(p))
          .toList();
      if (_projects.isNotEmpty && _selected == null) {
        _selected = _projects.first;
      } else if (_selected != null) {
        // Refresh selected project data
        final updated = _projects.where((p) => p.id == _selected!.id);
        if (updated.isNotEmpty) _selected = updated.first;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Project> createProject({
    required String name,
    required String location,
    required double budget,
  }) async {
    final data = await ApiService.createProject(
        name: name, location: location, budget: budget);
    final project = Project.fromJson(data['project']);
    _projects.insert(0, project);
    _selected = project;
    notifyListeners();
    return project;
  }

  Future<void> deleteProject(String id) async {
    await ApiService.deleteProject(id);
    _projects.removeWhere((p) => p.id == id);
    if (_selected?.id == id) {
      _selected = _projects.isNotEmpty ? _projects.first : null;
    }
    notifyListeners();
  }

  void clear() {
    _projects = [];
    _selected = null;
    notifyListeners();
  }
}
