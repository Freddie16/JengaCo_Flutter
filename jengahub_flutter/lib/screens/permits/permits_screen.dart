import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/app_widgets.dart';

class PermitsScreen extends StatefulWidget {
  final Project project;
  const PermitsScreen({super.key, required this.project});

  @override
  State<PermitsScreen> createState() => _PermitsScreenState();
}

class _PermitsScreenState extends State<PermitsScreen> {
  List<Permit> _permits = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PermitsScreen old) {
    super.didUpdateWidget(old);
    if (old.project.id != widget.project.id) _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getPermits(widget.project.id);
      setState(() {
        _permits = (data['permits'] as List).map((p) => Permit.fromJson(p)).toList();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _nextStatus(String current) {
    switch (current) {
      case 'Pending': return 'Applied';
      case 'Applied': return 'Approved';
      default: return 'Pending';
    }
  }

  Future<void> _advance(Permit p) async {
    try {
      await ApiService.updatePermit(widget.project.id, p.id, {'status': _nextStatus(p.status)});
      await _load();
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  IconData _agencyIcon(String agency) {
    switch (agency) {
      case 'NEMA': return Icons.eco_rounded;
      case 'NCA': return Icons.construction_rounded;
      default: return Icons.account_balance_rounded;
    }
  }

  Color _agencyColor(String agency) {
    switch (agency) {
      case 'NEMA': return AppConstants.success;
      case 'NCA': return AppConstants.primary;
      default: return AppConstants.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final approved = _permits.where((p) => p.status == 'Approved').length;
    final applied = _permits.where((p) => p.status == 'Applied').length;
    final pending = _permits.where((p) => p.status == 'Pending').length;

    return Scaffold(
      backgroundColor: AppConstants.background,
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

              // Summary
              Row(
                children: [
                  Expanded(child: StatCard(label: 'Approved', value: '$approved',
                      color: AppConstants.success, icon: Icons.verified_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: StatCard(label: 'Applied', value: '$applied',
                      color: AppConstants.primary, icon: Icons.send_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: StatCard(label: 'Pending', value: '$pending',
                      color: AppConstants.warning, icon: Icons.hourglass_empty_rounded)),
                ],
              ),

              const SizedBox(height: 20),
              const SectionHeader(title: 'Permit Tracker'),
              const SizedBox(height: 12),

              if (_loading)
                const LoadingOverlay()
              else if (_permits.isEmpty)
                const EmptyState(
                  message: 'No permits for this project',
                  icon: Icons.file_copy_outlined,
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _permits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final permit = _permits[i];
                    final agencyColor = _agencyColor(permit.agency);
                    return GlassCard(
                      borderColor: agencyColor.withOpacity(0.2),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: agencyColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_agencyIcon(permit.agency), color: agencyColor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(permit.name,
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    )),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: agencyColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(permit.agency,
                                          style: TextStyle(color: agencyColor, fontSize: 11, fontWeight: FontWeight.w700)),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusBadge(status: permit.status),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (permit.status != 'Approved')
                            TextButton(
                              onPressed: () => _advance(permit),
                              style: TextButton.styleFrom(
                                backgroundColor: AppConstants.primary.withOpacity(0.1),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              child: Text(
                                'Mark ${_nextStatus(permit.status)}',
                                style: const TextStyle(color: AppConstants.primary, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
