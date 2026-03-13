import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/project_provider.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_widgets.dart';
import '../dashboard/dashboard_screen.dart';
import '../materials/materials_screen.dart';
import '../milestones/milestones_screen.dart';
import '../fundis/fundis_screen.dart';
import '../permits/permits_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  final _tabs = const [
    _NavTab(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    _NavTab(icon: Icons.inventory_2_rounded, label: 'Materials'),
    _NavTab(icon: Icons.flag_rounded, label: 'Milestones'),
    _NavTab(icon: Icons.people_rounded, label: 'Fundis'),
    _NavTab(icon: Icons.file_copy_rounded, label: 'Permits'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().loadProjects();
    });
  }

  void _showProjectSwitcher(BuildContext context) {
    final pp = context.read<ProjectProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppConstants.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProjectSwitcher(
        projects: pp.projects,
        selected: pp.selected,
        onSelect: (p) {
          pp.selectProject(p);
          Navigator.pop(context);
        },
        onAdd: () {
          Navigator.pop(context);
          _showAddProject(context);
        },
      ),
    );
  }

  void _showAddProject(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConstants.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddProjectSheet(
        onSaved: () => context.read<ProjectProvider>().loadProjects(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, pp, _) {
        final project = pp.selected;

        return Scaffold(
          backgroundColor: AppConstants.background,
          appBar: AppBar(
            backgroundColor: AppConstants.surface,
            elevation: 0,
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppConstants.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.account_balance, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    children: [
                      TextSpan(text: 'Jenga', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'Hub', style: TextStyle(color: AppConstants.primary)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // Project switcher
              if (project != null)
                GestureDetector(
                  onTap: () => _showProjectSwitcher(context),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppConstants.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppConstants.border),
                    ),
                    child: Row(
                      children: [
                        Text(
                          project.name.length > 14
                              ? '${project.name.substring(0, 14)}...'
                              : project.name,
                          style: const TextStyle(
                            color: AppConstants.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.expand_more, color: AppConstants.textSecondary, size: 16),
                      ],
                    ),
                  ),
                ),
              // Profile menu
              PopupMenuButton<String>(
                color: AppConstants.surfaceLight,
                icon: const Icon(Icons.account_circle_rounded, color: AppConstants.textSecondary),
                onSelected: (v) {
                  if (v == 'logout') {
                    context.read<AuthProvider>().logout();
                    context.read<ProjectProvider>().clear();
                  }
                },
                itemBuilder: (_) {
                  final user = context.read<AuthProvider>().user;
                  return [
                    PopupMenuItem(
                      enabled: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.name ?? '',
                              style: const TextStyle(
                                  color: AppConstants.textPrimary, fontWeight: FontWeight.w700)),
                          Text(user?.email ?? '',
                              style: const TextStyle(
                                  color: AppConstants.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: AppConstants.error, size: 16),
                          SizedBox(width: 8),
                          Text('Sign Out', style: TextStyle(color: AppConstants.error)),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
          body: pp.loading
              ? const LoadingOverlay()
              : pp.projects.isEmpty
                  ? _NoProjects(onAdd: () => _showAddProject(context))
                  : project == null
                      ? const LoadingOverlay()
                      : _buildBody(project),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppConstants.surface,
              border: Border(top: BorderSide(color: AppConstants.border.withOpacity(0.5))),
            ),
            child: SafeArea(
              child: SizedBox(
                height: 64,
                child: Row(
                  children: List.generate(_tabs.length, (i) {
                    final tab = _tabs[i];
                    final active = _tab == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tab.icon,
                              color: active ? AppConstants.primary : AppConstants.textSecondary,
                              size: 22,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tab.label,
                              style: TextStyle(
                                color: active ? AppConstants.primary : AppConstants.textSecondary,
                                fontSize: 10,
                                fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(Project project) {
    switch (_tab) {
      case 0:
        return DashboardScreen(project: project);
      case 1:
        return MaterialsScreen(project: project);
      case 2:
        return MilestonesScreen(project: project);
      case 3:
        return const FundisScreen();
      case 4:
        return PermitsScreen(project: project);
      default:
        return DashboardScreen(project: project);
    }
  }
}

class _NavTab {
  final IconData icon;
  final String label;
  const _NavTab({required this.icon, required this.label});
}

// ── No Projects State ─────────────────────────────────────────────────────────
class _NoProjects extends StatelessWidget {
  final VoidCallback onAdd;
  const _NoProjects({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppConstants.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.add_home_work_rounded,
                  color: AppConstants.primary, size: 40),
            ),
            const SizedBox(height: 20),
            const Text('No projects yet',
                style: TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Create your first construction project to start tracking budget, materials, and milestones.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppConstants.textSecondary, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 200,
              child: PrimaryButton(
                label: 'Create Project',
                onPressed: onAdd,
                icon: Icons.add_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Project Switcher Sheet ────────────────────────────────────────────────────
class _ProjectSwitcher extends StatelessWidget {
  final List<Project> projects;
  final Project? selected;
  final void Function(Project) onSelect;
  final VoidCallback onAdd;

  const _ProjectSwitcher({
    required this.projects,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Your Projects',
                  style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, color: AppConstants.primary, size: 16),
                label: const Text('New', style: TextStyle(color: AppConstants.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...projects.map((p) {
            final isSelected = p.id == selected?.id;
            return GestureDetector(
              onTap: () => onSelect(p),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppConstants.primary.withOpacity(0.1)
                      : AppConstants.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppConstants.primary : AppConstants.border,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name,
                              style: TextStyle(
                                color: isSelected
                                    ? AppConstants.primary
                                    : AppConstants.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              )),
                          Text(
                            '${p.location}  •  ${Formatters.currency(p.budget)}',
                            style: const TextStyle(
                                color: AppConstants.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: p.status),
                    if (isSelected) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle_rounded,
                          color: AppConstants.primary, size: 18),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ── Add Project Sheet ─────────────────────────────────────────────────────────
class _AddProjectSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddProjectSheet({required this.onSaved});

  @override
  State<_AddProjectSheet> createState() => _AddProjectSheetState();
}

class _AddProjectSheetState extends State<_AddProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try {
      await context.read<ProjectProvider>().createProject(
        name: _nameCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        budget: double.parse(_budgetCtrl.text),
      );
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('New Project',
                style: TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            if (_error != null) ...[
              ErrorBanner(
                  message: _error!,
                  onDismiss: () => setState(() => _error = null)),
              const SizedBox(height: 12),
            ],
            AppTextField(
              label: 'Project Name',
              hint: 'My Family House',
              controller: _nameCtrl,
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Location',
              hint: 'Thika, Kiambu County',
              controller: _locationCtrl,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Total Budget (KES)',
              hint: '3500000',
              controller: _budgetCtrl,
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
                      ? 'Valid amount required'
                      : null,
            ),
            const SizedBox(height: 20),
            PrimaryButton(
                label: 'Create Project', onPressed: _save, loading: _saving),
          ],
        ),
      ),
    );
  }
}
