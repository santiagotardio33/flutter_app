import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/speaker_provider.dart';
import '../../providers/participant_provider.dart';
import '../../providers/registration_provider.dart';
import '../../providers/attendance_provider.dart';
import '../events/events_screen.dart';
import '../sessions/sessions_screen.dart';
import '../speakers/speakers_screen.dart';
import '../participants/participants_screen.dart';
import '../registrations/registrations_screen.dart';
import '../attendances/attendances_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardHome(),
    const EventsScreen(),
    const SessionsScreen(),
    const SpeakersScreen(),
    const ParticipantsScreen(),
    const RegistrationsScreen(),
    const AttendancesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).loadEvents();
      Provider.of<SessionProvider>(context, listen: false).loadSessions();
      Provider.of<SpeakerProvider>(context, listen: false).loadSpeakers();
      Provider.of<ParticipantProvider>(context, listen: false).loadParticipants();
      Provider.of<RegistrationProvider>(context, listen: false).loadRegistrations();
      Provider.of<AttendanceProvider>(context, listen: false).loadAttendances();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMSX - Event Management'),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return PopupMenuButton(
                icon: CircleAvatar(
                  child: Text(
                    authProvider.currentUser?.firstname.substring(0, 1).toUpperCase() ?? 'U',
                  ),
                ),
                itemBuilder: (context) => <PopupMenuEntry>[
                  PopupMenuItem(
                    child: Text('Usuario: ${authProvider.currentUser?.fullName ?? "N/A"}'),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    child: const Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Cerrar Sesión'),
                      ],
                    ),
                    onTap: () async {
                      await authProvider.logout();
                      if (context.mounted) {
                        Navigator.of(context).pushReplacementNamed('/login');
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.app_registration_outlined),
            selectedIcon: Icon(Icons.app_registration),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: '',
          ),
        ],
      ),
    );
  }
}

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          Consumer<EventProvider>(
            builder: (context, eventProvider, _) {
              return _StatCard(
                title: 'Eventos',
                count: eventProvider.events.length,
                icon: Icons.event,
                color: Colors.blue,
                onTap: () {
                  // Navegar a eventos
                },
              );
            },
          ),
          const SizedBox(height: 16),
          Consumer<SessionProvider>(
            builder: (context, sessionProvider, _) {
              return _StatCard(
                title: 'Sesiones',
                count: sessionProvider.sessions.length,
                icon: Icons.schedule,
                color: Colors.purple,
                onTap: () {
                  // Navegar a sesiones
                },
              );
            },
          ),
          const SizedBox(height: 16),
          Consumer<SpeakerProvider>(
            builder: (context, speakerProvider, _) {
              return _StatCard(
                title: 'Speakers',
                count: speakerProvider.speakers.length,
                icon: Icons.person,
                color: Colors.green,
                onTap: () {
                  // Navegar a speakers
                },
              );
            },
          ),
          const SizedBox(height: 16),
          Consumer<ParticipantProvider>(
            builder: (context, participantProvider, _) {
              return _StatCard(
                title: 'Participantes',
                count: participantProvider.participants.length,
                icon: Icons.people,
                color: Colors.orange,
                onTap: () {
                  // Navegar a participantes
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

