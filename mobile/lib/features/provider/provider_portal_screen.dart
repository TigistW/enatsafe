import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/enatsafe_repository.dart';

/// Minimal Flutter web-responsive Provider Portal:
/// Login, referral list showing ONLY consented fields, and status update.
class ProviderPortalScreen extends ConsumerStatefulWidget {
  const ProviderPortalScreen({super.key});

  @override
  ConsumerState<ProviderPortalScreen> createState() =>
      _ProviderPortalScreenState();
}

class _ProviderPortalScreenState extends ConsumerState<ProviderPortalScreen> {
  final _userController = TextEditingController(text: 'provider_health');
  final _passController = TextEditingController(text: 'demo-health-123');

  String? _token;
  List<ProviderReferralItem> _referrals = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final token = await ref.read(enatRepositoryProvider).providerLogin(
          username: _userController.text,
          password: _passController.text,
        );
    if (!mounted) return;
    if (token == null) {
      setState(() {
        _loading = false;
        _error = 'Invalid credentials';
      });
      return;
    }
    _token = token;
    await _loadReferrals();
  }

  Future<void> _loadReferrals() async {
    if (_token == null) return;
    setState(() => _loading = true);
    final list =
        await ref.read(enatRepositoryProvider).fetchProviderReferrals(_token!);
    if (!mounted) return;
    setState(() {
      _referrals = list;
      _loading = false;
    });
  }

  Future<void> _updateStatus(String id, String status) async {
    if (_token == null) return;
    await ref.read(enatRepositoryProvider).updateProviderReferralStatus(
          token: _token!,
          id: id,
          status: status,
        );
    await _loadReferrals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      if (context.canPop()) ...[
                        EnatBackButton(onPressed: () => context.pop()),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          'EnatSafe Provider Portal',
                          style: EnatTheme.headingStyle(
                            size: 22,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (_token != null)
                        TextButton(
                          onPressed: () => setState(() {
                            _token = null;
                            _referrals = [];
                          }),
                          child: const Text('Sign out'),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _token == null ? _buildLogin() : _buildReferralsList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogin() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: EnatCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Provider Sign-In',
              style: EnatTheme.headingStyle(size: 20, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Demo credentials are prefilled. Only consented referral fields are visible.',
              style: EnatTheme.bodyStyle(
                size: 13.5,
                color: EnatColors.mutedText,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _userController,
              decoration: InputDecoration(
                labelText: 'Provider Username',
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
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                filled: true,
                fillColor: EnatColors.backgroundLavender,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: EnatTheme.bodyStyle(
                  size: 13,
                  color: EnatColors.dangerRed,
                ),
              ),
            ],
            const SizedBox(height: 18),
            EnatPillButton(
              label: _loading ? 'Signing in...' : 'Sign In',
              onPressed: _loading ? null : _login,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferralsList() {
    if (_loading && _referrals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadReferrals,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _referrals.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _referrals[index];
          return EnatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Code: ${item.codeHashPreview}',
                      style: EnatTheme.headingStyle(
                        size: 16,
                        weight: FontWeight.w700,
                        color: EnatColors.primaryPurple,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: EnatColors.softLavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.status.replaceAll('_', ' ').toUpperCase(),
                        style: EnatTheme.bodyStyle(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: EnatColors.primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (item.consentedFields.isEmpty)
                  Text(
                    'Anonymous referral (no personal fields shared)',
                    style: EnatTheme.bodyStyle(
                      size: 13.5,
                      color: EnatColors.mutedText,
                    ),
                  )
                else
                  ...item.consentedFields.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${e.key}: ${e.value is List ? (e.value as List).join(", ") : e.value}',
                        style: EnatTheme.bodyStyle(size: 14),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    EnatChip(
                      label: 'Sent',
                      selected: item.status == 'sent',
                      onTap: () => _updateStatus(item.id, 'sent'),
                    ),
                    EnatChip(
                      label: 'Seen',
                      selected: item.status == 'seen',
                      onTap: () => _updateStatus(item.id, 'seen'),
                    ),
                    EnatChip(
                      label: 'Appointment Offered',
                      selected: item.status == 'appointment_offered',
                      onTap: () =>
                          _updateStatus(item.id, 'appointment_offered'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

