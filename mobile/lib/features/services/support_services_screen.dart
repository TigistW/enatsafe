import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/shared_widgets.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/enatsafe_repository.dart';

/// Screen 5: Support Services directory with OpenStreetMap, offline grid fallback,
/// search, filter chips, and Fictional service card.
class SupportServicesScreen extends ConsumerStatefulWidget {
  final String? initialType;

  const SupportServicesScreen({super.key, this.initialType});

  @override
  ConsumerState<SupportServicesScreen> createState() =>
      _SupportServicesScreenState();
}

class _SupportServicesScreenState extends ConsumerState<SupportServicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  ServiceType? _selectedFilter;
  List<SupportServiceModel> _allServices = [];
  SupportServiceModel? _selectedService;
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null && widget.initialType!.isNotEmpty) {
      _selectedFilter = ServiceType.fromApi(widget.initialType!);
    }
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    setState(() => _loading = true);
    final list = await ref
        .read(enatRepositoryProvider)
        .fetchServices(type: _selectedFilter);
    if (!mounted) return;
    setState(() {
      _allServices = list;
      _selectedService = list.isNotEmpty ? list.first : null;
      _loading = false;
    });
  }

  List<SupportServiceModel> get _filteredServices {
    if (_query.trim().isEmpty) return _allServices;
    final q = _query.toLowerCase();
    return _allServices
        .where((s) =>
            s.nameEn.toLowerCase().contains(q) ||
            s.nameAm.toLowerCase().contains(q) ||
            s.type.displayLabel.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final langCode = ref.watch(concealmentProvider.select((s) => s.locale.languageCode));
    final visible = _filteredServices;
    final activeService =
        visible.contains(_selectedService)
            ? _selectedService
            : (visible.isNotEmpty ? visible.first : null);

    return Scaffold(
      backgroundColor: EnatColors.backgroundLavender,
      body: SafeArea(
        child: Column(
          children: [
            EnatPrivateHeader(
              title: l10n.supportServicesTitle,
              quickExitLabel: l10n.quickExit,
              onBack: () => context.pop(),
              onQuickExit: () =>
                  ref.read(concealmentProvider.notifier).triggerQuickExit(),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: EnatColors.deepPlum.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.searchServicesHint,
                    hintStyle: EnatTheme.bodyStyle(
                      size: 14.5,
                      color: EnatColors.mutedText,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter Chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  EnatChip(
                    label: l10n.filterAll,
                    selected: _selectedFilter == null,
                    onTap: () {
                      setState(() => _selectedFilter = null);
                      _loadServices();
                    },
                  ),
                  const SizedBox(width: 8),
                  EnatChip(
                    label: l10n.filterHealthcare,
                    selected: _selectedFilter == ServiceType.health,
                    onTap: () {
                      setState(() => _selectedFilter = ServiceType.health);
                      _loadServices();
                    },
                  ),
                  const SizedBox(width: 8),
                  EnatChip(
                    label: l10n.filterLegalAid,
                    selected: _selectedFilter == ServiceType.legal,
                    onTap: () {
                      setState(() => _selectedFilter = ServiceType.legal);
                      _loadServices();
                    },
                  ),
                  const SizedBox(width: 8),
                  EnatChip(
                    label: l10n.filterShelter,
                    selected: _selectedFilter == ServiceType.shelter,
                    onTap: () {
                      setState(() => _selectedFilter = ServiceType.shelter);
                      _loadServices();
                    },
                  ),
                  const SizedBox(width: 8),
                  EnatChip(
                    label: l10n.filterCounseling,
                    selected: _selectedFilter == ServiceType.counseling,
                    onTap: () {
                      setState(() => _selectedFilter = ServiceType.counseling);
                      _loadServices();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Map with offline grid fallback underneath
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // Offline lavender grid background matching mockup
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _OfflineMapGridPainter(),
                        ),
                      ),
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(
                            activeService?.lat ?? 9.0192,
                            activeService?.lng ?? 38.7525,
                          ),
                          initialZoom: 13.5,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'org.enatsafe.enatsafe',
                            tileBuilder: (context, widget, tile) {
                              return ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  EnatColors.backgroundLavender.withOpacity(0.25),
                                  BlendMode.srcATop,
                                ),
                                child: widget,
                              );
                            },
                          ),
                          MarkerLayer(
                            markers: [
                              // User approximate center dot
                              Marker(
                                point: const LatLng(9.0192, 38.7525),
                                width: 32,
                                height: 32,
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: EnatColors.primaryPurple.withOpacity(0.24),
                                  ),
                                  padding: const EdgeInsets.all(7),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: EnatColors.primaryPurple,
                                    ),
                                  ),
                                ),
                              ),
                              ...visible.map((s) {
                                final isSelected = activeService?.id == s.id;
                                return Marker(
                                  point: LatLng(s.lat, s.lng),
                                  width: 36,
                                  height: 36,
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedService = s),
                                    child: Icon(
                                      Icons.circle,
                                      size: isSelected ? 22 : 16,
                                      color: isSelected
                                          ? EnatColors.deepPlum
                                          : EnatColors.primaryPurple,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                      if (_loading)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Selected Service Card
            if (activeService != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: EnatCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              activeService.localizedName(langCode),
                              style: EnatTheme.headingStyle(
                                size: 17.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: EnatColors.primaryPurple,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              l10n.fictionalBadge,
                              style: EnatTheme.bodyStyle(
                                size: 11.5,
                                weight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${activeService.type.localizedLabel(langCode)} · ${activeService.distanceKm} km · ${activeService.hours}',
                        style: EnatTheme.bodyStyle(
                          size: 13.5,
                          color: EnatColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: EnatPillButton(
                              label: l10n.callButton,
                              outlined: true,
                              height: 48,
                              onPressed: () => launchUrl(
                                Uri.parse('tel:${activeService.phone}'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: EnatPillButton(
                              label: l10n.getReferralButton,
                              height: 48,
                              onPressed: () => context.push(
                                '/report?serviceId=${activeService.id}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OfflineMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE7E0F3),
    );
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;

    canvas.drawLine(
      Offset(size.width * 0.18, 0),
      Offset(size.width * 0.18, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.36, 0),
      Offset(size.width * 0.36, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.67, 0),
      Offset(size.width * 0.67, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.25),
      Offset(size.width, size.height * 0.38),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.64),
      Offset(size.width, size.height * 0.64),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

