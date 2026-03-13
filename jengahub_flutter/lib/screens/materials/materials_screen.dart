import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_widgets.dart';

class MaterialsScreen extends StatefulWidget {
  final Project project;
  const MaterialsScreen({super.key, required this.project});

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  List<MaterialLog> _logs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(MaterialsScreen old) {
    super.didUpdateWidget(old);
    if (old.project.id != widget.project.id) _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getMaterials(widget.project.id);
      setState(() {
        _logs = (data['materials'] as List).map((m) => MaterialLog.fromJson(m)).toList();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify(MaterialLog log) async {
    try {
      await ApiService.updateMaterial(widget.project.id, log.id, {'verified': !log.verified});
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
        title: const Text('Delete Material', style: TextStyle(color: AppConstants.textPrimary)),
        content: const Text('Are you sure?', style: TextStyle(color: AppConstants.textSecondary)),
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
        await ApiService.deleteMaterial(widget.project.id, id);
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
      builder: (_) => _AddMaterialSheet(
        projectId: widget.project.id,
        onSaved: _load,
      ),
    );
  }

  double get _totalCost => _logs.fold(0, (sum, l) => sum + l.cost);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: AppConstants.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Material', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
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

              // Summary row
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Verified',
                      value: '${_logs.where((l) => l.verified).length}',
                      color: AppConstants.success,
                      icon: Icons.verified_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Pending',
                      value: '${_logs.where((l) => !l.verified).length}',
                      color: AppConstants.warning,
                      icon: Icons.hourglass_empty_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Total Entries',
                      value: '${_logs.length}',
                      color: AppConstants.primary,
                      icon: Icons.inventory_2_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Total cost banner
              if (_logs.isNotEmpty)
                GlassCard(
                  borderColor: AppConstants.success.withOpacity(0.3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Material Spend',
                          style: TextStyle(color: AppConstants.textSecondary, fontSize: 13)),
                      Text(
                        Formatters.currency(_totalCost),
                        style: const TextStyle(
                          color: AppConstants.success,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),
              const SectionHeader(title: 'Material Logs'),
              const SizedBox(height: 12),

              if (_loading)
                const LoadingOverlay()
              else if (_logs.isEmpty)
                const EmptyState(
                  message: 'No materials logged yet.\nTap + to add your first entry.',
                  icon: Icons.inventory_2_outlined,
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _logs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final log = _logs[i];
                    return GlassCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(log.item,
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    )),
                                const SizedBox(height: 4),
                                Text(
                                  '${log.quantity} ${log.unit}  •  ${Formatters.currency(log.cost)}  •  ${log.date}',
                                  style: const TextStyle(
                                    color: AppConstants.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(status: log.verified ? 'Verified' : 'Pending'),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            color: AppConstants.surfaceLight,
                            icon: const Icon(Icons.more_vert, color: AppConstants.textSecondary, size: 18),
                            onSelected: (v) {
                              if (v == 'verify') _verify(log);
                              if (v == 'delete') _delete(log.id);
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'verify',
                                child: Text(
                                  log.verified ? 'Unverify' : 'Verify',
                                  style: const TextStyle(color: AppConstants.textPrimary),
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete', style: TextStyle(color: AppConstants.error)),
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

class _AddMaterialSheet extends StatefulWidget {
  final String projectId;
  final VoidCallback onSaved;

  const _AddMaterialSheet({required this.projectId, required this.onSaved});

  @override
  State<_AddMaterialSheet> createState() => _AddMaterialSheetState();
}

class _AddMaterialSheetState extends State<_AddMaterialSheet> {
  final _formKey = GlobalKey<FormState>();
  final _itemCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  String _unit = 'Bags';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _itemCtrl.dispose();
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try {
      await ApiService.createMaterial(widget.projectId, {
        'item': _itemCtrl.text.trim(),
        'quantity': double.parse(_qtyCtrl.text),
        'unit': _unit,
        'cost': double.parse(_costCtrl.text),
        'date': DateTime.now().toIso8601String().split('T')[0],
        'verified': false,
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
            const Text('Log Material',
                style: TextStyle(color: AppConstants.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            if (_error != null) ...[
              ErrorBanner(message: _error!, onDismiss: () => setState(() => _error = null)),
              const SizedBox(height: 12),
            ],
            AppTextField(
              label: 'Item',
              hint: 'Bamburi Cement',
              controller: _itemCtrl,
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Quantity',
                    hint: '50',
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || double.tryParse(v) == null) ? 'Number required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppDropdown(
                    label: 'Unit',
                    value: _unit,
                    items: const ['Bags', 'Lorry', 'Pieces', 'Tonnes', 'Litres', 'Units'],
                    onChanged: (v) => setState(() => _unit = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Total Cost (KES)',
              hint: '12500',
              controller: _costCtrl,
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || double.tryParse(v) == null) ? 'Number required' : null,
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Save Entry', onPressed: _save, loading: _saving),
          ],
        ),
      ),
    );
  }
}
