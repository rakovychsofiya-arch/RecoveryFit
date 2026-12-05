import 'package:flutter/material.dart';
import '../analytics/presentation/pages/analytics_page.dart';
import '../analytics/presentation/pages/sleep_analytics_page.dart';
import '../health/presentation/pages/health_page.dart';
import '../workouts/domain/usecases/get_exercises_usecase.dart';
import '../workouts/presentation/pages/workout_history_page.dart';
import '../workouts/presentation/pages/workouts_dashboard_page.dart';

class MainNavigationScreen extends StatefulWidget {
  final GetExercisesUseCase getExercisesUseCase;

  const MainNavigationScreen({
    super.key,
    required this.getExercisesUseCase,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      WorkoutsDashboardPage(getExercisesUseCase: widget.getExercisesUseCase),
      HealthPage(
        onOpenAnalytics: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SleepAnalyticsPage()),
          );
        },
      ),
      const AnalyticsPage(),
      const WorkoutHistoryPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Тренування',
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety),
            label: 'Здоров\'я',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Аналітика',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Історія',
          ),
        ],
      ),
    );
  }
}
