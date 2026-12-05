import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/repositories/enatsafe_repository.dart';

class DispatchScreen extends ConsumerStatefulWidget {
  const DispatchScreen({super.key});

  @override
  ConsumerState<DispatchScreen> createState() => _DispatchScreenState();
}

class _DispatchScreenState extends ConsumerState<DispatchScreen> {
  final _userController = TextEditingController(text: 'dispatcher_demo');
  final _passController = TextEditingController(text: 'demo-dispatch-123');
  String? _token;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _alerts = [];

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
    try {
      final token = await ref.read(enatRepositoryProvider).providerLogin(
            username: _userController.text.trim(),
            password: _passController.text.trim(),
          );
      if (!mounted) return;
      if (token == null || token.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'Login failed';
        });
        return;
      }
      _token = token;
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Login failed';
      });
    }
  }

  Future<void> _load() async {
    if (_token == null) return;
    setState(() => _loading = true);
    try {
      final items = await ref.read(apiClientProvider).getDispatchAlerts(_token!);
      if (!mounted) return;
      setState(() {
        _alerts = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load alerts (dispatcher role required).';
      });
    }
  }

  Future<void> _setStatus(int id, String status) async {
    if (_token == null) return;
    await ref.read(apiClientProvider).updateDispatchAlertStatus(token: _token!, id: id, status: status);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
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
                      Expanded(child: Text('Dispatcher Demo', style: EnatTheme.headingStyle(size: 22, weight: FontWeight.w700))),
                      if (_token != null)
                        TextButton(onPressed: _load, child: const Text('Refresh')),
                    ],
                  ),
                ),
                Expanded(child: _token == null ? _buildLogin() : _buildList()),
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Dispatcher Sign-In', style: EnatTheme.headingStyle(size: 20, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Demo: dispatcher_demo / demo-dispatch-123', style: EnatTheme.bodyStyle(size: 13.5, color: EnatColors.mutedText)),
          const SizedBox(height: 16),
          TextField(controller: _userController, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
          if (_error != null) ...[const SizedBox(height: 10), Text(_error!, style: EnatTheme.bodyStyle(size: 13, color: EnatColors.dangerRed))],
          const SizedBox(height: 16),
          EnatPillButton(label: _loading ? 'Signing in...' : 'Sign In', onPressed: _loading ? null : _login),
        ]),
      ),
    );
  }

  Widget _buildList() {
    if (_loading && _alerts.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_alerts.isEmpty) {
      return Center(child: Text('No alerts yet.', style: EnatTheme.bodyStyle(color: EnatColors.mutedText)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _alerts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final a = _alerts[i];
        final id = (a['id'] as num).toInt();
        final status = (a['status'] ?? '').toString();
        final lat = a['lat'];
        final lng = a['lng'];
        return EnatCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Alert ${a['code'] ?? ''}', style: EnatTheme.headingStyle(size: 16, weight: FontWeight.w700))),
              Text(status, style: EnatTheme.bodyStyle(size: 12, weight: FontWeight.w700, color: EnatColors.primaryPurple)),
            ]),
            const SizedBox(height: 8),
            Text('Location: ${lat ?? '-'}, ${lng ?? '-'} (acc: ${a['accuracy_m'] ?? '-'})', style: EnatTheme.bodyStyle(size: 13)),
            Text('Updated: ${a['updated_at'] ?? ''}', style: EnatTheme.bodyStyle(size: 12, color: EnatColors.mutedText)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in const ['acknowledged', 'dispatched', 'closed'])
                OutlinedButton(onPressed: status == s ? null : () => _setStatus(id, s), child: Text(s)),
            ]),
          ]),
        );
      },
    );
  }
}
