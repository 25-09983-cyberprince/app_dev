import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../activities/controllers/activity_controller.dart';
import '../../activities/screens/activity_screen.dart';
import '../../assistant/screens/assistant_screen.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../../faculty/screens/faculty_screen.dart';
import '../../leaves/controllers/leave_controller.dart';
import '../../leaves/screens/leave_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../../schedules/screens/schedule_screen.dart';
import '../widgets/app_header.dart';
import 'admin_overview_screen.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.screen,
      {this.showSearch = false, this.needsData = true});

  final String label;
  final IconData icon;
  final Widget screen;
  final bool showSearch;

  /// Whether this tab depends on the server data (the Assistant doesn't).
  final bool needsData;
}

/// Header + search + navigation (side rail on wide screens, bottom bar on phones).
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _index = 0;
  final _search = TextEditingController();
  final _searchFocusNode = FocusNode();
  Timer? _realtimeSyncTimer;
  StreamSubscription? _sseSubscription;

  @override
  void dispose() {
    _realtimeSyncTimer?.cancel();
    _sseSubscription?.cancel();
    _search.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Load after the first frame so providers aren't notified during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _reload(silent: false);
        _connectSse();
        // Silent background sync: auto-sync every 8s, pause while typing
        _realtimeSyncTimer = Timer.periodic(const Duration(seconds: 8), (_) {
          if (mounted && !_searchFocusNode.hasFocus) {
            _reload(silent: true);
          }
        });
      }
    });
  }

  void _connectSse() {
    _sseSubscription?.cancel();
    final api = context.read<ApiClient>();
    if (api.token == null) return;
    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse('${api.baseUrl}/events'));
      request.headers['Authorization'] = 'Bearer ${api.token}';

      client.send(request).then((response) {
        if (response.statusCode == 200) {
          _sseSubscription = response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .listen(
            (line) {
              if (line.startsWith('data:')) {
                if (mounted && !_searchFocusNode.hasFocus) {
                  _reload(silent: true);
                }
              }
            },
            onError: (_) {
              Future.delayed(const Duration(seconds: 5), () {
                if (mounted) _connectSse();
              });
            },
            onDone: () {
              Future.delayed(const Duration(seconds: 5), () {
                if (mounted) _connectSse();
              });
            },
          );
        }
      }).catchError((_) {});
    } catch (_) {}
  }

  void _reload({bool silent = true}) {
    context.read<ScheduleController>().load(silent: silent);
    context.read<LeaveController>().load(silent: silent);
    context.read<ActivityController>().load(silent: silent);
  }

  void _logout() {
    _sseSubscription?.cancel();
    _realtimeSyncTimer?.cancel();
    context.read<ScheduleController>().clear();
    context.read<LeaveController>().clear();
    context.read<ActivityController>().clear();
    context.read<AuthController>().signOut();
  }

  List<_NavItem> _items(bool isAdmin) => [
        if (isAdmin)
          const _NavItem('Admin Box', Icons.dashboard_rounded, AdminOverviewScreen(),
              showSearch: true),
        if (isAdmin)
          const _NavItem('Faculty', Icons.people_rounded, FacultyScreen()),
        const _NavItem('Schedules', Icons.calendar_month_rounded, ScheduleScreen(),
            showSearch: true),
        const _NavItem('Leaves', Icons.person_off_rounded, LeaveScreen()),
        const _NavItem('Activities', Icons.event_rounded, ActivityScreen()),
        const _NavItem('Reports', Icons.assessment_rounded, ReportsScreen()),
        const _NavItem('Assistant', Icons.smart_toy_rounded, AssistantScreen(),
            needsData: false),
      ];

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        context.select<AuthController, bool>((a) => a.user?.role == UserRole.admin);
    final schedules = context.watch<ScheduleController>();
    final leaves = context.watch<LeaveController>();
    final activities = context.watch<ActivityController>();

    final isInitialLoading = !schedules.hasInitialLoaded ||
        !leaves.hasInitialLoaded ||
        !activities.hasInitialLoaded;
    final hasError = (!schedules.hasInitialLoaded ? schedules.error : null) ??
        (!leaves.hasInitialLoaded ? leaves.error : null) ??
        (!activities.hasInitialLoaded ? activities.error : null);

    final items = _items(isAdmin);
    final index = _index.clamp(0, items.length - 1);
    final blocked = items[index].needsData && (isInitialLoading || hasError != null);

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(onLogout: _logout),
          const SizedBox(height: 20),
          if (items[index].showSearch) ...[
            TextField(
              controller: _search,
              focusNode: _searchFocusNode,
              onChanged: (v) => context.read<ScheduleController>().setQuery(v),
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.9),
                hintText: 'Search fields, instructors, or events...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.blue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 20),
          ],
          Expanded(
            child: blocked
                ? (isInitialLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                    : ErrorView(message: hasError!, onRetry: () => _reload(silent: false)))
                : IndexedStack(
                    index: index,
                    children: [for (final item in items) item.screen],
                  ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return Row(
              children: [
                NavigationRail(
                  backgroundColor: Colors.transparent,
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  unselectedLabelTextStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                  selectedLabelTextStyle: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12),
                  unselectedIconTheme: const IconThemeData(color: Colors.white70),
                  selectedIconTheme: const IconThemeData(color: AppColors.gold),
                  destinations: [
                    for (final item in items)
                      NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label)),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1, color: Colors.white24),
                Expanded(child: content),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: content),
              NavigationBarTheme(
                data: NavigationBarThemeData(
                  backgroundColor: AppColors.blue.withValues(alpha: 0.9),
                  indicatorColor: AppColors.gold,
                  iconTheme: WidgetStateProperty.resolveWith(
                    (states) => IconThemeData(
                      color: states.contains(WidgetState.selected)
                          ? AppColors.blue
                          : Colors.white70,
                    ),
                  ),
                  labelTextStyle: WidgetStateProperty.all(
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: [
                    for (final item in items)
                      NavigationDestination(icon: Icon(item.icon), label: item.label),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
