import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/kiko_logo.dart';
import '../widgets/responsive.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final _searchController = TextEditingController();
  bool _loggingOut = false;

  static const _navItems = [
    _NavItem('Home', Icons.grid_view_rounded),
    _NavItem('Patients', Icons.people_alt_rounded),
    _NavItem('Appointments', Icons.calendar_month_rounded),
    _NavItem('Doctors', Icons.medical_information_rounded),
    _NavItem('Analytics', Icons.analytics_rounded),
    _NavItem('Messages', Icons.chat_bubble_rounded),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/welcome', (_) => false);
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _showMessage(error.message ?? 'Unable to log out. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final tablet = isTablet(context);
    final content = _pageForIndex();

    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              child: _Sidebar(
                selectedIndex: _selectedIndex,
                onSelect: _select,
                compact: false,
                closeDrawer: true,
              ),
            ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: wide ? 24 : 12,
        title: Row(
          children: [
            if (!wide)
              Builder(
                builder: (context) => IconButton(
                  tooltip: 'Open navigation',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(Icons.menu_rounded),
                ),
              ),
            KikoLogo(
              compact: !wide,
              onTap: () => setState(() => _selectedIndex = 0),
            ),
            if (wide) ...[
              const SizedBox(width: 30),
              const Text(
                'Hospital Management',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (tablet)
            SizedBox(
              width: wide ? 310 : 220,
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    _showMessage('Searching KIKO CARE for "$value"');
                  }
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search patients, doctors...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _showMessage('You have 3 new notifications'),
            icon: const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_none_rounded),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Profile menu',
            offset: const Offset(0, 52),
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              } else {
                _showMessage('$value selected');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'Profile',
                child: ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text('My profile'),
                ),
              ),
              PopupMenuItem(
                value: 'Settings',
                child: ListTile(
                  leading: Icon(Icons.settings_outlined),
                  title: Text('Settings'),
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout_rounded),
                  title: Text('Log out'),
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.only(right: 18, left: 8),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.mint,
                child: _loggingOut
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _profileInitials(),
                        style: const TextStyle(
                          color: AppColors.forest,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            _Sidebar(
              selectedIndex: _selectedIndex,
              onSelect: _select,
              compact: false,
              closeDrawer: false,
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              child: content,
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex > 4 ? 0 : _selectedIndex,
              onDestinationSelected: _select,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_alt_rounded),
                  label: 'Patients',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_rounded),
                  label: 'Schedule',
                ),
                NavigationDestination(
                  icon: Icon(Icons.medical_information_rounded),
                  label: 'Doctors',
                ),
              ],
            ),
    );
  }

  String _profileInitials() {
    final name = FirebaseAuth.instance.currentUser?.displayName?.trim();
    if (name == null || name.isEmpty) return 'KC';
    return name.split(' ').map((part) => part[0]).take(2).join().toUpperCase();
  }

  Widget _pageForIndex() {
    switch (_selectedIndex) {
      case 1:
        return _PatientsPage(onMessage: _showMessage);
      case 2:
        return _AppointmentsPage(onMessage: _showMessage);
      case 3:
        return _DoctorsPage(onMessage: _showMessage);
      case 4:
        return _AnalyticsPage(onMessage: _showMessage);
      case 5:
        return _MessagesPage(onMessage: _showMessage);
      default:
        return _HomePage(onNavigate: _select, onMessage: _showMessage);
    }
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.compact,
    required this.closeDrawer,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool compact;
  final bool closeDrawer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 82 : 245,
      padding: const EdgeInsets.fromLTRB(14, 22, 14, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 16),
              child: Text(
                'CARE WORKSPACE',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
          for (var i = 0; i < _DashboardPageState._navItems.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Material(
                color: selectedIndex == i ? AppColors.sky : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    onSelect(i);
                    if (closeDrawer) {
                      Navigator.pop(context);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 13,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _DashboardPageState._navItems[i].icon,
                          color: selectedIndex == i
                              ? AppColors.royal
                              : AppColors.muted,
                          size: 21,
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _DashboardPageState._navItems[i].label,
                              style: TextStyle(
                                color: selectedIndex == i
                                    ? AppColors.royal
                                    : AppColors.ink,
                                fontWeight: selectedIndex == i
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (i == 5)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.teal,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '4',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, Color(0xFF164C78)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.teal,
                  size: 25,
                ),
                SizedBox(height: 10),
                Text(
                  'Care support',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Need help? Your support team is online.',
                  style: TextStyle(
                    color: Color(0xFFC9D5E7),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.onNavigate, required this.onMessage});

  final ValueChanged<int> onNavigate;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return SingleChildScrollView(
      key: const ValueKey('home'),
      child: ResponsivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _WelcomeHeader(),
            const SizedBox(height: 26),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _MetricCard(
                  title: 'Total patients',
                  value: '1,284',
                  change: '+12%',
                  icon: Icons.people_alt_rounded,
                  color: AppColors.royal,
                  width: wide ? 230 : 170,
                ),
                _MetricCard(
                  title: 'Appointments',
                  value: '48',
                  change: 'Today',
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.teal,
                  width: wide ? 230 : 170,
                ),
                _MetricCard(
                  title: 'Available beds',
                  value: '126',
                  change: '71% free',
                  icon: Icons.bed_rounded,
                  color: AppColors.forest,
                  width: wide ? 230 : 170,
                ),
                _MetricCard(
                  title: 'Care quality',
                  value: '98%',
                  change: '+2.4%',
                  icon: Icons.favorite_rounded,
                  color: Color(0xFFEA6A52),
                  width: wide ? 230 : 170,
                ),
              ],
            ),
            const SizedBox(height: 26),
            LayoutBuilder(
              builder: (_, constraints) {
                final compact = constraints.maxWidth < 900;
                final appointmentCard = _AppointmentsCard(
                  onViewAll: () => onNavigate(2),
                  onMessage: onMessage,
                );
                final activityCard = _ActivityCard(onMessage: onMessage);
                return compact
                    ? Column(
                        children: [
                          appointmentCard,
                          const SizedBox(height: 16),
                          activityCard,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: appointmentCard),
                          const SizedBox(width: 16),
                          Expanded(flex: 2, child: activityCard),
                        ],
                      );
              },
            ),
            const SizedBox(height: 26),
            _CareTeamCard(onMessage: onMessage),
          ],
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning, Dr. Maya',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Here is what is happening at KIKO CARE today.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/register'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New patient'),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
    required this.width,
  });

  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Text(
                    change,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppointmentsCard extends StatelessWidget {
  const _AppointmentsCard({required this.onViewAll, required this.onMessage});

  final VoidCallback onViewAll;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Today’s appointments',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View all')),
              ],
            ),
            const SizedBox(height: 10),
            _AppointmentRow(
              time: '09:00',
              name: 'Olivia Martin',
              purpose: 'Cardiology consultation',
              color: AppColors.royal,
              onTap: () => onMessage('Olivia’s appointment selected'),
            ),
            _AppointmentRow(
              time: '10:30',
              name: 'James Wilson',
              purpose: 'Routine health check',
              color: AppColors.teal,
              onTap: () => onMessage('James’s appointment selected'),
            ),
            _AppointmentRow(
              time: '13:15',
              name: 'Sophia Davis',
              purpose: 'Post-treatment follow-up',
              color: AppColors.forest,
              onTap: () => onMessage('Sophia’s appointment selected'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({
    required this.time,
    required this.name,
    required this.purpose,
    required this.color,
    required this.onTap,
  });

  final String time;
  final String name;
  final String purpose;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              child: Text(
                time,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            Container(width: 3, height: 40, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    purpose,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Care activity',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 18),
            _ActivityItem(
              icon: Icons.check_circle_rounded,
              color: AppColors.forest,
              title: 'Lab report ready',
              subtitle: 'Olivia Martin · 12 min ago',
              onTap: () => onMessage('Lab report opened'),
            ),
            _ActivityItem(
              icon: Icons.person_add_alt_1_rounded,
              color: AppColors.royal,
              title: 'New patient admitted',
              subtitle: 'Room 214 · 28 min ago',
              onTap: () => onMessage('Patient admission opened'),
            ),
            _ActivityItem(
              icon: Icons.medication_rounded,
              color: AppColors.teal,
              title: 'Medication updated',
              subtitle: 'James Wilson · 45 min ago',
              onTap: () => onMessage('Medication record opened'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CareTeamCard extends StatelessWidget {
  const _CareTeamCard({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final doctors = [
      ('Dr. Maya Chen', 'Cardiology', 'MC'),
      ('Dr. Noah Bennett', 'Neurology', 'NB'),
      ('Dr. Sofia Patel', 'Pediatrics', 'SP'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your care team',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: doctors
                  .map(
                    (doctor) => SizedBox(
                      width: 210,
                      child: InkWell(
                        onTap: () => onMessage('${doctor.$1} profile opened'),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.sky,
                                child: Text(
                                  doctor.$3,
                                  style: const TextStyle(
                                    color: AppColors.royal,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.$1,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      doctor.$2,
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientsPage extends StatelessWidget {
  const _PatientsPage({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final patients = [
      ('Olivia Martin', 'Cardiology', 'Room 214', 'Stable'),
      ('James Wilson', 'General care', 'Room 109', 'Review'),
      ('Sophia Davis', 'Neurology', 'Room 302', 'Stable'),
      ('Ethan Taylor', 'Pediatrics', 'Room 118', 'Observation'),
    ];
    return _PageScaffold(
      title: 'Patients',
      subtitle: 'Manage patient records and current care journeys.',
      actionLabel: 'Add patient',
      onAction: () => onMessage('Add patient form opened'),
      child: Card(
        child: Column(
          children: [
            const _TableHeader(['Patient', 'Department', 'Location', 'Status']),
            for (final patient in patients)
              _PatientRow(
                patient: patient,
                onTap: () => onMessage('${patient.$1} record opened'),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentsPage extends StatelessWidget {
  const _AppointmentsPage({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      title: 'Appointments',
      subtitle: 'Plan and manage today’s care schedule.',
      actionLabel: 'New appointment',
      onAction: () => onMessage('New appointment form opened'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              for (final item in [
                ('09:00', 'Olivia Martin', 'Cardiology'),
                ('10:30', 'James Wilson', 'General care'),
                ('13:15', 'Sophia Davis', 'Neurology'),
                ('15:00', 'Ethan Taylor', 'Pediatrics'),
              ])
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 7),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.sky,
                    child: Text(
                      item.$1,
                      style: const TextStyle(
                        color: AppColors.royal,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  title: Text(
                    item.$2,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(item.$3),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onMessage('${item.$2} appointment opened'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoctorsPage extends StatelessWidget {
  const _DoctorsPage({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final doctors = [
      ('Dr. Maya Chen', 'Cardiology', 'Available', 'MC'),
      ('Dr. Noah Bennett', 'Neurology', 'In consultation', 'NB'),
      ('Dr. Sofia Patel', 'Pediatrics', 'Available', 'SP'),
      ('Dr. Elias Moore', 'Orthopedics', 'On call', 'EM'),
    ];
    return _PageScaffold(
      title: 'Doctors',
      subtitle: 'Connect with specialists across every department.',
      actionLabel: 'Find a doctor',
      onAction: () => onMessage('Doctor search opened'),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final width = constraints.maxWidth > 920 ? 250.0 : 210.0;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: doctors
                .map(
                  (doctor) => SizedBox(
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: AppColors.sky,
                              child: Text(
                                doctor.$4,
                                style: const TextStyle(
                                  color: AppColors.royal,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              doctor.$1,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              doctor.$2,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Chip(
                              label: Text(doctor.$3),
                              side: BorderSide.none,
                              backgroundColor: AppColors.mint,
                              labelStyle: const TextStyle(
                                color: AppColors.forest,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () =>
                                  onMessage('${doctor.$1} profile opened'),
                              child: const Text('View profile'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _AnalyticsPage extends StatelessWidget {
  const _AnalyticsPage({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      title: 'Analytics',
      subtitle: 'A clear view of hospital performance and care quality.',
      actionLabel: 'Download report',
      onAction: () => onMessage('Analytics report downloaded'),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final wide = constraints.maxWidth >= 850;
          final cards = [
            const _MetricCard(
              title: 'Patient satisfaction',
              value: '96%',
              change: '+4%',
              icon: Icons.sentiment_satisfied_alt_rounded,
              color: AppColors.royal,
              width: 230,
            ),
            const _MetricCard(
              title: 'Avg. wait time',
              value: '14 min',
              change: '-6 min',
              icon: Icons.timer_outlined,
              color: AppColors.teal,
              width: 230,
            ),
            const _MetricCard(
              title: 'Bed occupancy',
              value: '71%',
              change: 'Healthy',
              icon: Icons.bed_rounded,
              color: AppColors.forest,
              width: 230,
            ),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(spacing: 16, runSpacing: 16, children: cards),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Care performance',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Quality, access, and operational indicators are '
                              'trending positively this month.',
                              style: TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 22),
                            for (final item in [
                              ('Patient experience', .96, AppColors.royal),
                              ('Clinical outcomes', .91, AppColors.teal),
                              ('Resource efficiency', .84, AppColors.forest),
                            ])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$1,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    LinearProgressIndicator(
                                      value: item.$2,
                                      minHeight: 8,
                                      borderRadius: BorderRadius.circular(20),
                                      color: item.$3,
                                      backgroundColor: AppColors.line,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (wide) ...[
                        const SizedBox(width: 40),
                        const Icon(
                          Icons.insights_rounded,
                          color: AppColors.royal,
                          size: 110,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MessagesPage extends StatelessWidget {
  const _MessagesPage({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final messages = [
      ('Maya Chen', 'Lab results are ready for review.', '12 min'),
      ('Noah Bennett', 'Can we move the 3 PM consult?', '34 min'),
      ('Sofia Patel', 'Patient transfer is complete.', '1 hr'),
      ('Care Team', 'Morning briefing starts at 8:30.', '2 hr'),
    ];
    return _PageScaffold(
      title: 'Messages',
      subtitle: 'Keep care conversations clear and coordinated.',
      actionLabel: 'New message',
      onAction: () => onMessage('New message composer opened'),
      child: Card(
        child: Column(
          children: messages
              .map(
                (message) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.sky,
                    child: Text(
                      message.$1.split(' ').map((e) => e[0]).take(2).join(),
                      style: const TextStyle(
                        color: AppColors.royal,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    message.$1,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(message.$2),
                  trailing: Text(
                    message.$3,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                  onTap: () => onMessage('${message.$1} conversation opened'),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(actionLabel),
                ),
              ],
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.labels);

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFD),
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: labels
            .map(
              (label) => Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  const _PatientRow({required this.patient, required this.onTap});

  final (String, String, String, String) patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.sky,
                      child: Text(
                        patient.$1.split(' ').map((e) => e[0]).take(2).join(),
                        style: const TextStyle(
                          color: AppColors.royal,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    patient.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Expanded(child: Text(patient.$2)),
            Expanded(child: Text(patient.$3)),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(patient.$4),
                  backgroundColor: AppColors.mint,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(
                    color: AppColors.forest,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
