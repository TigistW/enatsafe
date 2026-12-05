import 'dart:async';
import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/enatsafe_repository.dart';

class StaffPortalScreen extends ConsumerStatefulWidget {
  final String? initialTab; // 'provider' or 'dispatch'

  const StaffPortalScreen({super.key, this.initialTab});

  @override
  ConsumerState<StaffPortalScreen> createState() => _StaffPortalScreenState();
}

class _StaffPortalScreenState extends ConsumerState<StaffPortalScreen> with SingleTickerProviderStateMixin {
  final _userController = TextEditingController(text: 'provider_health');
  final _passController = TextEditingController(text: 'demo-health-123');
  bool _obscurePassword = true;

  StaffAuthSession? _session;
  bool _loading = false;
  String? _error;

  // Provider Data
  List<ProviderReferralItem> _referrals = [];
  String _referralFilter = 'all'; // all, sent, seen, appointment_offered, closed

  // Dispatch Data
  List<DispatchAlertItem> _alerts = [];
  Timer? _autoRefreshTimer;
  bool _autoRefreshEnabled = true;

  // Active Admin / Switcher Tab
  int _activeTabIndex = 0; // 0: Referrals, 1: Dispatch
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _activeTabIndex = (widget.initialTab == 'dispatch') ? 1 : 0;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _activeTabIndex,
    );
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _activeTabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _tabController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _selectPreset(String username, String password) {
    setState(() {
      _userController.text = username;
      _passController.text = password;
      _error = null;
    });
  }

  Future<void> _login() async {
    final user = _userController.text.trim();
    final pass = _passController.text.trim();
    if (user.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Please enter both username and password');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final session = await ref.read(enatRepositoryProvider).loginStaff(
            username: user,
            password: pass,
          );

      if (!mounted) return;

      if (session == null) {
        setState(() {
          _loading = false;
          _error = 'Invalid credentials. Check username or try demo accounts below.';
        });
        return;
      }

      setState(() {
        _session = session;
        _loading = false;
        if (session.role == 'dispatcher') {
          _activeTabIndex = 1;
          _tabController.animateTo(1);
        } else {
          _activeTabIndex = 0;
          _tabController.animateTo(0);
        }
      });

      await _refreshCurrentData();
      _startAutoRefreshIfDispatch();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Login error ($e). Offline demo mode available.';
      });
    }
  }

  void _logout() {
    _autoRefreshTimer?.cancel();
    setState(() {
      _session = null;
      _referrals = [];
      _alerts = [];
      _error = null;
    });
  }

  void _startAutoRefreshIfDispatch() {
    _autoRefreshTimer?.cancel();
    if (_autoRefreshEnabled && (_session?.isDispatcher ?? false)) {
      _autoRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        if (mounted && _session != null) {
          _loadDispatchAlerts(silent: true);
        }
      });
    }
  }

  Future<void> _refreshCurrentData() async {
    if (_session == null) return;
    if (_session!.isProvider && _activeTabIndex == 0) {
      await _loadReferrals();
    } else if (_session!.isDispatcher) {
      await _loadDispatchAlerts();
    }
  }

  Future<void> _loadReferrals() async {
    if (_session == null) return;
    setState(() => _loading = true);
    final items = await ref
        .read(enatRepositoryProvider)
        .fetchProviderReferrals(_session!.token);
    if (!mounted) return;
    setState(() {
      _referrals = items;
      _loading = false;
    });
  }

  Future<void> _updateReferralStatus(String id, String status) async {
    if (_session == null) return;
    await ref.read(enatRepositoryProvider).updateProviderReferralStatus(
          token: _session!.token,
          id: id,
          status: status,
        );
    await _loadReferrals();
  }

  Future<void> _loadDispatchAlerts({bool silent = false}) async {
    if (_session == null) return;
    if (!silent) setState(() => _loading = true);
    final items = await ref
        .read(enatRepositoryProvider)
        .fetchDispatchAlerts(_session!.token);
    if (!mounted) return;
    setState(() {
      _alerts = items;
      if (!silent) _loading = false;
    });
  }

  Future<void> _updateAlertStatus(int id, String status) async {
    if (_session == null) return;
    await ref.read(enatRepositoryProvider).updateDispatchAlertStatus(
          token: _session!.token,
          id: id,
          status: status,
        );
    await _loadDispatchAlerts(silent: true);
  }

  Future<void> _launchNavigation(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              children: [
                _buildTopAppBar(l10n),
                Expanded(
                  child: _session == null ? _buildLoginView(l10n) : _buildStaffDashboard(l10n),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopAppBar(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          if (context.canPop()) ...[
            EnatBackButton(onPressed: () => context.pop()),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.staffPortalTitle,
                  style: EnatTheme.headingStyle(size: 20, weight: FontWeight.w700),
                ),
                Text(
                  _session == null
                      ? l10n.staffPortalSubtitle
                      : 'Logged in as ${_session!.username} (${_session!.role.toUpperCase()})',
                  style: EnatTheme.bodyStyle(
                    size: 12,
                    color: _session == null ? EnatColors.mutedText : EnatColors.primaryPurple,
                    weight: _session == null ? FontWeight.normal : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (_session != null) ...[
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: EnatColors.primaryPurple),
              tooltip: 'Refresh',
              onPressed: _refreshCurrentData,
            ),
            TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(l10n.signOutButton),
              style: TextButton.styleFrom(foregroundColor: EnatColors.dangerRed),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoginView(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          EnatCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: EnatColors.softLavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: EnatColors.primaryPurple,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.staffSignIn,
                            style: EnatTheme.headingStyle(size: 18, weight: FontWeight.w700),
                          ),
                          Text(
                            'Live API: https://enatsafe.onrender.com',
                            style: EnatTheme.bodyStyle(size: 12, color: EnatColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _userController,
                  decoration: InputDecoration(
                    labelText: l10n.usernameLabel,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    filled: true,
                    fillColor: EnatColors.backgroundLavender,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: l10n.passwordLabel,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: EnatColors.mutedText,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    filled: true,
                    fillColor: EnatColors.backgroundLavender,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: EnatColors.dangerRed.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: EnatColors.dangerRed, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: EnatTheme.bodyStyle(size: 13, color: EnatColors.dangerRed),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                EnatPillButton(
                  label: _loading ? '...' : l10n.signInButton,
                  onPressed: _loading ? null : _login,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Demo Account Selector
          EnatCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.quickreply_outlined, size: 18, color: EnatColors.primaryPurple),
                    const SizedBox(width: 8),
                    Text(
                      l10n.quickPresets,
                      style: EnatTheme.headingStyle(size: 15, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.tapPresetHint,
                  style: EnatTheme.bodyStyle(size: 12.5, color: EnatColors.mutedText),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _presetChip('🩺 Health Clinic', 'provider_health', 'demo-health-123'),
                    _presetChip('⚖️ Legal Aid', 'provider_legal', 'demo-legal-123'),
                    _presetChip('💬 Counselling', 'provider_counselling', 'demo-counselling-123'),
                    _presetChip('🏠 Safe Shelter', 'provider_shelter', 'demo-shelter-123'),
                    _presetChip('🚓 SOS Dispatcher', 'dispatcher_demo', 'demo-dispatch-123'),
                    _presetChip('👑 System Admin', 'admin_enatsafe', 'demo-admin-123'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _presetChip(String label, String username, String password) {
    final isSelected = _userController.text == username;
    return InkWell(
      onTap: () => _selectPreset(username, password),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? EnatColors.primaryPurple : EnatColors.softLavender,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? EnatColors.primaryPurple : EnatColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: EnatTheme.bodyStyle(
            size: 12.5,
            weight: FontWeight.w600,
            color: isSelected ? Colors.white : EnatColors.deepPlum,
          ),
        ),
      ),
    );
  }

  Widget _buildStaffDashboard(AppLocalizations l10n) {
    final session = _session!;

    if (session.isAdmin) {
      return Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: EnatColors.primaryPurple,
              unselectedLabelColor: EnatColors.mutedText,
              indicatorColor: EnatColors.primaryPurple,
              tabs: [
                Tab(icon: const Icon(Icons.medical_services_outlined), text: l10n.referralsTab),
                Tab(icon: const Icon(Icons.emergency_outlined), text: l10n.dispatchTab),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReferralsTab(l10n),
                _buildDispatchTab(l10n),
              ],
            ),
          ),
        ],
      );
    } else if (session.isDispatcher) {
      return _buildDispatchTab(l10n);
    } else {
      return _buildReferralsTab(l10n);
    }
  }

  // -------------------------------------------------------------
  // PROVIDER / REFERRALS TAB
  // -------------------------------------------------------------
  Widget _buildReferralsTab(AppLocalizations l10n) {
    if (_loading && _referrals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _referrals.where((r) {
      if (_referralFilter == 'all') return true;
      return r.status.toLowerCase() == _referralFilter.toLowerCase();
    }).toList();

    return Column(
      children: [
        // Filter bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              _filterChip('All (${_referrals.length})', 'all'),
              const SizedBox(width: 8),
              _filterChip('Sent (New)', 'sent'),
              const SizedBox(width: 8),
              _filterChip('Seen', 'seen'),
              const SizedBox(width: 8),
              _filterChip('Appt Offered', 'appointment_offered'),
              const SizedBox(width: 8),
              _filterChip('Closed', 'closed'),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inbox_outlined, size: 48, color: EnatColors.mutedText),
                      const SizedBox(height: 12),
                      Text(
                        l10n.noReferralsMessage,
                        style: EnatTheme.bodyStyle(size: 15, color: EnatColors.mutedText),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadReferrals,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) => _buildReferralCard(filtered[idx], l10n),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _referralFilter == value;
    return EnatChip(
      label: label,
      selected: selected,
      onTap: () => setState(() => _referralFilter = value),
    );
  }

  Widget _buildReferralCard(ProviderReferralItem item, AppLocalizations l10n) {
    final hasPhone = item.consentedFields['phone'] != null &&
        item.consentedFields['phone'].toString().trim().isNotEmpty;
    final phone = item.consentedFields['phone']?.toString().trim() ?? '';

    return EnatCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: EnatColors.softLavender,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'CODE: ${item.codeHashPreview}',
                  style: EnatTheme.headingStyle(
                    size: 14,
                    weight: FontWeight.w700,
                    color: EnatColors.primaryPurple,
                  ),
                ),
              ),
              const Spacer(),
              _statusBadge(item.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Received: ${_formatTime(item.createdAt)}',
            style: EnatTheme.bodyStyle(size: 12, color: EnatColors.mutedText),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: EnatColors.borderLight),
          const SizedBox(height: 10),

          // Consented Fields
          if (item.consentedFields.isEmpty)
            Text(
              '🔒 Anonymous Referral (no personal fields shared)',
              style: EnatTheme.bodyStyle(size: 13.5, color: EnatColors.mutedText),
            )
          else ...[
            Text(
              'Consented Survivor Details:',
              style: EnatTheme.bodyStyle(
                size: 13,
                weight: FontWeight.w600,
                color: EnatColors.deepPlum,
              ),
            ),
            const SizedBox(height: 6),
            ...item.consentedFields.entries.map((e) {
              final val = e.value is List ? (e.value as List).join(', ') : e.value.toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ${e.key}: ',
                      style: EnatTheme.bodyStyle(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: EnatColors.primaryPurple,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        val,
                        style: EnatTheme.bodyStyle(size: 13.5),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          if (hasPhone) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _launchCall(phone),
              icon: const Icon(Icons.call_outlined, size: 16),
              label: Text('${l10n.callSurvivor} ($phone)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: EnatColors.successGreen,
                side: const BorderSide(color: EnatColors.successGreen),
              ),
            ),
          ],

          const SizedBox(height: 14),
          const Text(
            'Update Status:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: EnatColors.mutedText),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionStatusChip(item.id, 'sent', 'Sent', item.status == 'sent'),
              _actionStatusChip(item.id, 'seen', 'Mark Seen', item.status == 'seen'),
              _actionStatusChip(
                item.id,
                'appointment_offered',
                'Offer Appointment',
                item.status == 'appointment_offered',
              ),
              _actionStatusChip(item.id, 'closed', 'Close Case', item.status == 'closed'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionStatusChip(String id, String targetStatus, String label, bool isCurrent) {
    return InkWell(
      onTap: isCurrent ? null : () => _updateReferralStatus(id, targetStatus),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isCurrent ? EnatColors.primaryPurple : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? EnatColors.primaryPurple : EnatColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isCurrent ? Colors.white : EnatColors.deepPlum,
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg = EnatColors.softLavender;
    Color fg = EnatColors.primaryPurple;

    switch (status.toLowerCase()) {
      case 'received':
      case 'sent':
        bg = EnatColors.primaryPurple.withOpacity(0.12);
        fg = EnatColors.primaryPurple;
        break;
      case 'seen':
      case 'acknowledged':
        bg = Colors.amber.withOpacity(0.18);
        fg = Colors.orange.shade800;
        break;
      case 'dispatched':
      case 'appointment_offered':
        bg = Colors.green.withOpacity(0.15);
        fg = Colors.green.shade800;
        break;
      case 'closed':
      case 'resolved':
        bg = Colors.grey.withOpacity(0.2);
        fg = Colors.grey.shade700;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  // -------------------------------------------------------------
  // DISPATCHER TAB
  // -------------------------------------------------------------
  Widget _buildDispatchTab(AppLocalizations l10n) {
    if (_loading && _alerts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Live indicator banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: EnatColors.dangerRed,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${l10n.liveSosFeed} (${_alerts.length})',
                style: EnatTheme.headingStyle(size: 14, weight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                _autoRefreshEnabled ? 'Auto (15s)' : 'Manual',
                style: EnatTheme.bodyStyle(size: 11.5, color: EnatColors.mutedText),
              ),
              Switch(
                value: _autoRefreshEnabled,
                activeColor: EnatColors.primaryPurple,
                onChanged: (val) {
                  setState(() => _autoRefreshEnabled = val);
                  _startAutoRefreshIfDispatch();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _alerts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shield_outlined, size: 48, color: EnatColors.successGreen),
                      const SizedBox(height: 12),
                      Text(
                        l10n.noAlertsMessage,
                        style: EnatTheme.bodyStyle(size: 15, color: EnatColors.mutedText),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => _loadDispatchAlerts(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _alerts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, idx) => _buildAlertCard(_alerts[idx], l10n),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildAlertCard(DispatchAlertItem alert, AppLocalizations l10n) {
    final hasCoords = alert.lat != null && alert.lng != null;
    final contactPhone = alert.contact?['phone']?.toString().trim();
    final contactNick = alert.contact?['nickname']?.toString().trim();

    return EnatCard(
      border: Border.all(
        color: alert.status == 'received' ? EnatColors.dangerRed.withOpacity(0.4) : EnatColors.borderLight,
        width: alert.status == 'received' ? 1.5 : 1.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: EnatColors.dangerRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 16, color: EnatColors.dangerRed),
                    const SizedBox(width: 4),
                    Text(
                      'SOS: ${alert.code}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: EnatColors.dangerRed,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _statusBadge(alert.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Reported: ${_formatTime(alert.createdAt)}',
            style: EnatTheme.bodyStyle(size: 12, color: EnatColors.mutedText),
          ),
          const SizedBox(height: 10),

          // Location details
          if (hasCoords) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EnatColors.backgroundLavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: EnatColors.primaryPurple, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Coordinates: ${alert.lat!.toStringAsFixed(4)}, ${alert.lng!.toStringAsFixed(4)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      if (alert.accuracyM != null) ...[
                        const Spacer(),
                        Text(
                          '±${alert.accuracyM!.toStringAsFixed(0)}m accuracy',
                          style: const TextStyle(fontSize: 11.5, color: EnatColors.mutedText),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Mini Map
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(alert.lat!, alert.lng!),
                          initialZoom: 14.5,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'org.enatsafe.enatsafe',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(alert.lat!, alert.lng!),
                                width: 40,
                                height: 40,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: EnatColors.dangerRed,
                                  size: 38,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  EnatPillButton(
                    label: 'Open Navigation (Google / Apple Maps)',
                    leadingIcon: Icons.directions_outlined,
                    height: 42,
                    onPressed: () => _launchNavigation(alert.lat!, alert.lng!),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              'No GPS coordinates available',
              style: EnatTheme.bodyStyle(size: 13, color: EnatColors.mutedText),
            ),
          ],

          // Contact Info
          if (contactNick != null || contactPhone != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (contactNick != null)
                  Text(
                    'Contact: $contactNick',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                if (contactPhone != null) ...[
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _launchCall(contactPhone),
                    icon: const Icon(Icons.call, size: 14),
                    label: Text('${l10n.callContact} $contactPhone'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EnatColors.successGreen,
                      side: const BorderSide(color: EnatColors.successGreen),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
                  ),
                ],
              ],
            ),
          ],

          const SizedBox(height: 14),
          const Text(
            'Dispatcher Actions:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: EnatColors.mutedText),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _alertActionChip(alert.id, 'acknowledged', 'Acknowledge', alert.status == 'acknowledged'),
              _alertActionChip(alert.id, 'dispatched', 'Dispatch Units', alert.status == 'dispatched'),
              _alertActionChip(alert.id, 'closed', 'Mark Resolved', alert.status == 'closed'),
              _alertActionChip(alert.id, 'cancelled', 'Cancel Alert', alert.status == 'cancelled'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _alertActionChip(int id, String targetStatus, String label, bool isCurrent) {
    return InkWell(
      onTap: isCurrent ? null : () => _updateAlertStatus(id, targetStatus),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isCurrent ? EnatColors.primaryPurple : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? EnatColors.primaryPurple : EnatColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isCurrent ? Colors.white : EnatColors.deepPlum,
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
