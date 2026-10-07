import 'package:flutter/material.dart';

void main() {
  runApp(const CanossaFacultySyncApp());
}

class CanossaFacultySyncApp extends StatelessWidget {
  const CanossaFacultySyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Canossa Faculty Sync Calendar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004488), // Canossian Blue
          secondary: const Color(0xFFFFCC00), // Canossian Gold
        ),
      ),
      home: const FacultySyncDashboard(),
    );
  }
}

// Data Model built out of the Proposal Requirements (Classes, Meetings, Leaves, Seminars)
class FacultySchedule {
  final String title;
  final String type;
  final String facultyName;
  final String time;
  final bool hasConflict;
  final String status;

  FacultySchedule({
    required this.title,
    required this.type,
    required this.facultyName,
    required this.time,
    this.hasConflict = false,
    this.status = "Active",
  });
}

class FacultySyncDashboard extends StatefulWidget {
  const FacultySyncDashboard({super.key});

  @override
  State<FacultySyncDashboard> createState() => _FacultySyncDashboardState();
}

class _FacultySyncDashboardState extends State<FacultySyncDashboard> {
bool _isLoggedIn = false; // Controls whether to show the Login Screen or Dashboard
int _currentNavIndex = 0;
String _searchQuery = "";

// Controllers for User Login Authentication
final TextEditingController _usernameController = TextEditingController();
final TextEditingController _passwordController = TextEditingController();
final TextEditingController _chatController = TextEditingController();

final List<String> _chatMessages = [
"Hello! I am your Canossa Assistant. Ask me about class conflicts, leaves, or substitute assignments."
];

// Mock database tracking real-time status indices
final List<FacultySchedule> _schedules = [
FacultySchedule(title: "Grade 12 Math Class", type: "Class", facultyName: "Mrs. M. Santos", time: "07:30 AM - 08:30 AM"),
FacultySchedule(title: "Institutional Academic Council Meeting", type: "Meeting", facultyName: "Sr. Lina L. Amante, FdCC", time: "09:00 AM - 10:30 AM", hasConflict: true),
FacultySchedule(title: "Emergency Medical Leave Request", type: "Leave", facultyName: "Mr. J. Dela Cruz", time: "Full Day", status: "Pending Substitute"),
FacultySchedule(title: "PEAC Regional Seminar Workshop", type: "Seminar", facultyName: "Miss A. Dimaculangan", time: "01:00 PM - 04:00 PM"),
FacultySchedule(title: "Living-giving Education Assembly", type: "Activity", facultyName: "All Faculty", time: "04:15 PM - 05:15 PM"),
];

@override
Widget build(BuildContext context) {
const colorCanossaBlue = Color(0xFF004488);
const colorCanossaGold = Color(0xFFFFCC00);

// Dynamic Filter Processing (Search and Filter Feature)
final filteredSchedules = _schedules.where((item) {
return item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
item.facultyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
item.type.toLowerCase().contains(_searchQuery.toLowerCase());
}).toList();

return Scaffold(
body: Stack(
children: [
// 1. Wallpaper Background Layer
Container(
decoration: const BoxDecoration(
image: DecorationImage(
image: AssetImage('assets/canossa_wallpaper.jpg'),
fit: BoxFit.cover,
),
),
),

// Tinted layout layer overlay for visual structure depth & contrast
Container(color: colorCanossaBlue.withValues(alpha: 0.55)),

// 2. Conditional Interface Switcher (Login View vs Dashboard Workspace)
AnimatedSwitcher(
duration: const Duration(milliseconds: 500),
child: !_isLoggedIn
? _buildLoginView(colorCanossaBlue, colorCanossaGold)
: _buildDashboardWorkspace(filteredSchedules, colorCanossaBlue, colorCanossaGold),
),
],
),
);
}

// Feature Interface #1 — Translucent Portal Login Overlay Panel
Widget _buildLoginView(Color blueAccent, Color goldAccent) {
return Center(
child: SingleChildScrollView(
child: Container(
width: MediaQuery.of(context).size.width * 0.9,
constraints: const BoxConstraints(maxWidth: 400),
margin: const EdgeInsets.all(24),
padding: const EdgeInsets.all(28.0),
decoration: BoxDecoration(
color: Colors.white.withValues(alpha: 0.12),
borderRadius: BorderRadius.circular(24),
border: Border.all(color: Colors.white24, width: 1.5),
boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 8))],
),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
// Custom Lock Shield Log-in Identity Icon
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: goldAccent,
shape: BoxShape.circle,
boxShadow: [BoxShadow(color: goldAccent.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 2)],
),
child: Icon(Icons.lock_person_rounded, size: 42, color: blueAccent),
),
const SizedBox(height: 20),
const Text(
"CANOSSA COLLEGE",
style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5),
),
const Text(
"Faculty Sync Portal",
style: TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
),
const SizedBox(height: 25),

// Username input block
TextField(
controller: _usernameController,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
prefixIcon: const Icon(Icons.badge_rounded, color: Colors.white70),
hintText: "Faculty ID / Username",
hintStyle: const TextStyle(color: Colors.white38),
filled: true,
fillColor: Colors.white.withValues(alpha: 0.08),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
),
),
const SizedBox(height: 14),

// Password input block
TextField(
controller: _passwordController,
obscureText: true,
style: const TextStyle(color: Colors.white),
decoration: InputDecoration(
prefixIcon: const Icon(Icons.password_rounded, color: Colors.white70),
hintText: "Account Password",
hintStyle: const TextStyle(color: Colors.white38),
filled: true,
fillColor: Colors.white.withValues(alpha: 0.08),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
),
),
const SizedBox(height: 24),

// Authentication Action Runner
SizedBox(
width: double.infinity,
height: 48,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: goldAccent,
foregroundColor: blueAccent,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
elevation: 3,
),
onPressed: () {
if (_usernameController.text.isNotEmpty || _passwordController.text.isNotEmpty) {
setState(() => _isLoggedIn = true);
} else {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Please enter valid security access credentials.'))
);
}
},
child: const Text("AUTHENTICATE PORTAL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.8)),
),
),
],
),
),
),
);
}

// Core System Workspace Interface Wrapper
Widget _buildDashboardWorkspace(List<FacultySchedule> filteredSchedules, Color colorCanossaBlue, Color colorCanossaGold) {
return SafeArea(
child: Row(
children: [
NavigationRail(
backgroundColor: Colors.transparent,
selectedIndex: _currentNavIndex,
onDestinationSelected: (int index) => setState(() => _currentNavIndex = index),
labelType: NavigationRailLabelType.all,
unselectedLabelTextStyle: const TextStyle(color: Colors.white70, fontSize: 11),
selectedLabelTextStyle: TextStyle(color: colorCanossaGold, fontWeight: FontWeight.bold, fontSize: 12),
unselectedIconTheme: const IconThemeData(color: Colors.white70),
selectedIconTheme: IconThemeData(color: colorCanossaGold),
destinations: const [
NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Admin Box')),
NavigationRailDestination(icon: Icon(Icons.calendar_month_rounded), label: Text('Schedules')),
  NavigationRailDestination(icon: Icon(Icons.person_off_rounded), label: Text('Leaves')),
  NavigationRailDestination(icon: Icon(Icons.smart_toy_rounded), label: Text('Assistant')),
],
),
  const VerticalDivider(thickness: 1, width: 1, color: Colors.white24),
  Expanded(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CANOSSA COLLEGE",
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                  Text(
                    "Faculty Sync Calendar • San Pablo City",
                    style: TextStyle(color: colorCanossaGold, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                tooltip: 'Disconnect Profile Session',
                onPressed: () => setState(() {
                  _isLoggedIn = false;
                  _usernameController.clear();
                  _passwordController.clear();
                }),
              )
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.9),
              hintText: "Search fields, instructors, or events...",
              prefixIcon: Icon(Icons.search_rounded, color: colorCanossaBlue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: IndexedStack(
              index: _currentNavIndex,
              children: [
                _buildAdminDashboardView(filteredSchedules),
                _buildScheduleManagementView(filteredSchedules),
                _buildLeaveManagementView(filteredSchedules.where((e) => e.type == "Leave").toList()),
                _buildChatbotView(),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
],
),
);
}
// View 1: Admin Summary Panel with Metric Aggregators
  Widget _buildAdminDashboardView(List list) {
    int conflicts = list.where((e) => e.hasConflict).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildMetricTile("Synced Trackers", "${list.length}", Icons.sync_rounded, Colors.white),
            const SizedBox(width: 12),
            _buildMetricTile("Conflicts Found", "$conflicts", Icons.report_problem_rounded, Colors.orangeAccent),
            const SizedBox(width: 12),
            _buildMetricTile("Substitutes Set", "1 Active", Icons.people_alt_rounded, const Color(0xFFFFCC00)),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          "Real-Time Tracking Operational Monitor",
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Expanded(child: _buildScheduleList(list)),
      ],
    );
  }
// View 2: Detailed Schedule Management View
  Widget _buildScheduleManagementView(List list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Faculty Schedule Matrix", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(child: _buildScheduleList(list)),
      ],
    );
  }
// View 3: Leave Management & Substitute Teacher Assignment System
  Widget _buildLeaveManagementView(List leaves) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Leave Management Tracker", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(
          child: leaves.isEmpty
              ? const Center(child: Text("No ongoing leave files detected.", style: TextStyle(color: Colors.white70)))
              : ListView.builder(
            itemCount: leaves.length,
            itemBuilder: (context, index) {
              final item = leaves[index];
              return Card(
                color: Colors.white.withValues(alpha: 0.92),
                child: ListTile(
                  leading: const Icon(Icons.emergency_rounded, color: Colors.redAccent),
                  title: Text("${item.facultyName} — ${item.title}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF004488))),
                  subtitle: Text("Time: ${item.time}\nStatus: ${item.status}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004488)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Finding matching substitute for ${item.facultyName}...'))
                      );
                    },
                    child: const Text("Assign Sub", style: TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
// View 4: Chatbot Assistant Feature
  Widget _buildChatbotView() {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
            child: ListView.builder(
              itemCount: _chatMessages.length,
              itemBuilder: (context, idx) {
                bool isUser = idx % 2 != 0;
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFFFFCC00) : const Color(0xFF004488),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _chatMessages[idx],
                      style: TextStyle(color: isUser ? Colors.black87 : Colors.white, fontSize: 13),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Ask something...",
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send_rounded, color: Color(0xFFFFCC00)),
              onPressed: () {
                if (_chatController.text.trim().isEmpty) return;
                setState(() {
                  _chatMessages.add(_chatController.text);
                  _chatMessages.add("Checking institutional timeline data... No scheduling conflicts identified for that timeframe block.");
                  _chatController.clear();
                });
              },
            )
          ],
        )
      ],
    );
  }
// Custom Metric Item Tile Builder
  Widget _buildMetricTile(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
          ],
        ),
      ),
    );
  }
// FIXED: Converted Grid item tiles to premium clean Containers to guarantee error-free rendering on Chrome
  Widget _buildScheduleList(List list) {
    if (list.isEmpty) {
      return const Center(
        child: Text("No records match your request criteria.", style: TextStyle(color: Colors.white70)),
      );
    }
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth > 900 ? 3 : (screenWidth > 600 ? 2 : 1);
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 140,
      ),
      itemCount: list.length,
      itemBuilder: (context, idx) {
        final item = list[idx];
// Clean high-contrast accent color pairing to replace risky network images
        const Color(0xFFFFFFFF).withValues(alpha: 0.1);
        IconData categoryIcon = Icons.school_rounded;
        if (item.type == "Meeting") {
          categoryIcon = Icons.groups_rounded;
          const Color(0xFF00E5FF).withValues(alpha: 0.1);
        } else if (item.type == "Leave") {
          categoryIcon = Icons.door_front_door_rounded;
          const Color(0xFFFF5252).withValues(alpha: 0.1);
        } else if (item.type == "Seminar") {
          categoryIcon = Icons.co_present_rounded;
          const Color(0xFF69F0AE).withValues(alpha: 0.1);
        }
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF004488),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(categoryIcon, size: 10, color: const Color(0xFFFFCC00)),
                          const SizedBox(width: 4),
                          Text(
                            item.type.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    item.hasConflict
                        ? const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22)
                        : const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 18),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF004488), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      "Faculty: ${item.facultyName}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black87, fontSize: 11),
                    ),
                    const Divider(color: Colors.black12, height: 10, thickness: 0.5),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, color: Colors.black45, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.time,
                            style: const TextStyle(color: Colors.black54, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

