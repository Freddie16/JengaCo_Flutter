import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../widgets/app_widgets.dart';

class FundisScreen extends StatefulWidget {
  const FundisScreen({super.key});

  @override
  State<FundisScreen> createState() => _FundisScreenState();
}

class _FundisScreenState extends State<FundisScreen> {
  List<Fundi> _fundis = [];
  bool _loading = true;
  String? _error;
  String _search = '';
  String _category = '';

  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getFundis(
        search: _search.isEmpty ? null : _search,
        category: _category.isEmpty ? null : _category,
      );
      setState(() {
        _fundis = (data['fundis'] as List).map((f) => Fundi.fromJson(f)).toList();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showRegisterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppConstants.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RegisterFundiSheet(onSaved: _load),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['', 'Plumber', 'Electrician', 'Mason', 'Foreman'];

    return Scaffold(
      backgroundColor: AppConstants.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRegisterSheet,
        backgroundColor: AppConstants.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Register Fundi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppConstants.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search by name, category, location...',
                hintStyle: TextStyle(color: AppConstants.textSecondary.withOpacity(0.5)),
                prefixIcon: const Icon(Icons.search, color: AppConstants.textSecondary),
                filled: true,
                fillColor: AppConstants.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onChanged: (v) {
                _search = v;
                Future.delayed(const Duration(milliseconds: 400), () {
                  if (_search == v) _load();
                });
              },
            ),
          ),

          // Category filter
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final label = cat.isEmpty ? 'All' : cat;
                final selected = _category == cat;
                return GestureDetector(
                  onTap: () {
                    setState(() => _category = cat);
                    _load();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppConstants.primary : AppConstants.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppConstants.primary : AppConstants.border,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: selected ? Colors.white : AppConstants.textSecondary,
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ErrorBanner(message: _error!, onDismiss: () => setState(() => _error = null)),
            ),

          // List
          Expanded(
            child: _loading
                ? const LoadingOverlay()
                : _fundis.isEmpty
                    ? const EmptyState(message: 'No fundis found', icon: Icons.people_outline)
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppConstants.primary,
                        backgroundColor: AppConstants.surface,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: _fundis.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _FundiCard(fundi: _fundis[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FundiCard extends StatelessWidget {
  final Fundi fundi;
  const _FundiCard({required this.fundi});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppConstants.primary.withOpacity(0.2),
            backgroundImage: fundi.avatar.isNotEmpty ? NetworkImage(fundi.avatar) : null,
            child: fundi.avatar.isEmpty
                ? Text(fundi.name[0].toUpperCase(),
                    style: const TextStyle(color: AppConstants.primary, fontWeight: FontWeight.w700))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(fundi.name,
                        style: const TextStyle(
                          color: AppConstants.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        )),
                    const SizedBox(width: 6),
                    if (fundi.verified)
                      const Icon(Icons.verified_rounded, color: AppConstants.primary, size: 14),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StatusBadge(status: fundi.category),
                    const SizedBox(width: 8),
                    const Icon(Icons.star_rounded, color: AppConstants.warning, size: 14),
                    const SizedBox(width: 2),
                    Text('${fundi.rating.toStringAsFixed(1)} (${fundi.reviews})',
                        style: const TextStyle(color: AppConstants.textSecondary, fontSize: 12)),
                  ],
                ),
                if (fundi.location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppConstants.textSecondary, size: 12),
                      const SizedBox(width: 2),
                      Text(fundi.location,
                          style: const TextStyle(color: AppConstants.textSecondary, fontSize: 12)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (fundi.phone.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.phone_rounded, color: AppConstants.success, size: 20),
              onPressed: () {},
            ),
        ],
      ),
    );
  }
}

class _RegisterFundiSheet extends StatefulWidget {
  final VoidCallback onSaved;
  const _RegisterFundiSheet({required this.onSaved});

  @override
  State<_RegisterFundiSheet> createState() => _RegisterFundiSheetState();
}

class _RegisterFundiSheetState extends State<_RegisterFundiSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _category = 'Plumber';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try {
      await ApiService.createFundi({
        'name': _nameCtrl.text.trim(),
        'category': _category,
        'phone': _phoneCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
        'bio': _bioCtrl.text.trim(),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Register Fundi',
                  style: TextStyle(color: AppConstants.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              if (_error != null) ...[
                ErrorBanner(message: _error!, onDismiss: () => setState(() => _error = null)),
                const SizedBox(height: 12),
              ],
              AppTextField(
                label: 'Full Name',
                hint: 'John Kamau',
                controller: _nameCtrl,
                validator: (v) => (v == null || v.length < 2) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppDropdown(
                label: 'Category',
                value: _category,
                items: const ['Plumber', 'Electrician', 'Mason', 'Foreman'],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 12),
              AppTextField(label: 'Phone', hint: '+254 712 345 678', controller: _phoneCtrl,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              AppTextField(label: 'Location', hint: 'Nairobi, Kenya', controller: _locationCtrl),
              const SizedBox(height: 12),
              AppTextField(label: 'Bio (optional)', hint: '5 years experience...', controller: _bioCtrl, maxLines: 2),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Register', onPressed: _save, loading: _saving),
            ],
          ),
        ),
      ),
    );
  }
}
