import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_widgets.dart';

class MilestonesScreen extends StatefulWidget {
  final Project project;
  const MilestonesScreen({super.key, required this.project});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  List<Milestone> _milestones = [];
  double _totalEscrow = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(MilestonesScreen old) {
    super.didUpdateWidget(old);
    if (old.project.id != widget.project.id) _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getMilestones(widget.project.id);
      setState(() {
        _milestones = (data['milestones'] as List).map((m) => Milestone.fromJson(m)).toList();
        _totalEscrow = (data['totalEscrow'] ?? 0).toDouble();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(Milestone m, String status) async {
    try {
      await ApiService.updateMilestone(widget.project.id, m.id, {'status': status});
      await _load();
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppConstants.surface,
        title: const Text('Delete Milestone', style: TextStyle(color: AppConstants.textPrimary)),
        content: const Text('This cannot be undone.', style: TextStyle(color: AppConstants.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: AppConstants.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: AppConstants.error))),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await ApiService.deleteMilestone(widget.project.id, id);
        await _load();
      } catch (e) {
        setState(() => _error = e.toString());
      }
    }
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConstants.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddMilestoneSheet(projectId: widget.project.id, onSaved: _load),
    );
  }

  String _nextStatus(String current) {
    switch (current) {
      case 'Pending': return 'Approved';
      case 'Approved': return 'Paid';
      default: return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: AppConstants.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Milestone', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppConstants.primary,
        backgroundColor: AppConstants.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                ErrorBanner(message: _error!, onDismiss: () => setState(() => _error = null)),
                const SizedBox(height: 12),
              ],

              // Escrow banner
              GlassCard(
                borderColor: AppConstants.warning.withOpacity(0.4),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppConstants.warning.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.shield_rounded, color: AppConstants.warning),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total in Escrow',
                            style: TextStyle(color: AppConstants.textSecondary, fontSize: 12)),
                        Text(
                          Formatters.currency(_totalEscrow),
                          style: const TextStyle(
                            color: AppConstants.warning,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              const SectionHeader(title: 'Milestones'),
              const SizedBox(height: 12),

              if (_loading)
                const LoadingOverlay()
              else if (_milestones.isEmpty)
                const EmptyState(
                  message: 'No milestones yet.\nTap + to add the first one.',
                  icon: Icons.flag_outlined,
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _milestones.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final m = _milestones[i];
                    return GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(m.title,
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    )),
                              ),
                              StatusBadge(status: m.status),
                              PopupMenuButton<String>(
                                color: AppConstants.surfaceLight,
                                icon: const Icon(Icons.more_vert, color: AppConstants.textSecondary, size: 18),
                                onSelected: (v) {
                                  if (v == 'delete') _delete(m.id);
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete', style: TextStyle(color: AppConstants.error)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(m.description,
                              style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13)),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                Formatters.currency(m.cost),
                                style: const TextStyle(
                                  color: AppConstants.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (m.status != 'Paid')
                                ElevatedButton(
                                  onPressed: () => _updateStatus(m, _nextStatus(m.status)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppConstants.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(
                                    'Mark ${_nextStatus(m.status)}',
                                    style: const TextStyle(fontSize: 12, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddMilestoneSheet extends StatefulWidget {
  final String projectId;
  final VoidCallback onSaved;
  const _AddMilestoneSheet({required this.projectId, required this.onSaved});

  @override
  State<_AddMilestoneSheet> createState() => _AddMilestoneSheetState();
}

class _AddMilestoneSheetState extends State<_AddMilestoneSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try {
      await ApiService.createMilestone(widget.projectId, {
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'cost': double.parse(_costCtrl.text),
      });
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
            const Text('New Milestone',
                style: TextStyle(color: AppConstants.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            if (_error != null) ...[
              ErrorBanner(message: _error!, onDismiss: () => setState(() => _error = null)),
              const SizedBox(height: 12),
            ],
            AppTextField(
              label: 'Title',
              hint: 'Foundation Complete',
              controller: _titleCtrl,
              validator: (v) => (v == null || v.length < 2) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Description',
              hint: 'Describe this milestone...',
              controller: _descCtrl,
              maxLines: 3,
              validator: (v) => (v == null || v.length < 5) ? 'Min 5 characters' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Cost (KES)',
              hint: '150000',
              controller: _costCtrl,
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'Number required' : null,
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Save Milestone', onPressed: _save, loading: _saving),
          ],
        ),
      ),
    );
  }
}
