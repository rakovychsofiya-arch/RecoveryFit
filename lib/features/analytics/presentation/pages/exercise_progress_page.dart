import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../workouts/presentation/widgets/equipment_label.dart';
import '../../domain/entities/exercise_progress.dart';
import '../cubit/exercise_progress_cubit.dart';
import '../cubit/exercise_progress_state.dart';
import '../widgets/exercise_insights_card.dart';
import '../widgets/exercise_progress_chart_card.dart';

class ExerciseProgressPage extends StatefulWidget {
  const ExerciseProgressPage({super.key});

  @override
  State<ExerciseProgressPage> createState() => _ExerciseProgressPageState();
}

class _ExerciseProgressPageState extends State<ExerciseProgressPage> {
  @override
  void initState() {
    super.initState();
    context.read<ExerciseProgressCubit>().load(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Прогрес у вправах'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити дані',
            onPressed: () => context.read<ExerciseProgressCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<ExerciseProgressCubit, ExerciseProgressState>(
        builder: (context, state) {
          if (state is ExerciseProgressInitial || state is ExerciseProgressLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Аналізуємо силовий прогрес...'),
                ],
              ),
            );
          }

          if (state is ExerciseProgressError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 56, color: c.coralAlert),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.coralAlert),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.read<ExerciseProgressCubit>().refresh(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ExerciseProgressEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fitness_center_outlined, size: 64, color: c.textMuted),
                    const SizedBox(height: 16),
                    Text(
                      'Ще немає силових записів',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Завершіть хоча б одне силове тренування з робочими підходами, щоб відстежувати динаміку 1ПМ, ваги та тоннажу.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ExerciseProgressLoaded) {
            final cubit = context.read<ExerciseProgressCubit>();

            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ExerciseSelectorBanner(
                    selectedExercise: state.selectedExercise,
                    exercises: state.availableExercises,
                    colors: c,
                    onSelected: cubit.selectExercise,
                  ),
                  const SizedBox(height: 16),
                  ExerciseProgressChartCard(
                    analytics: state.analytics,
                    selectedMetric: state.selectedMetric,
                    selectedPointIndex: state.selectedPointIndex,
                    onPeriodChanged: cubit.changePeriod,
                    onMetricChanged: cubit.changeMetric,
                    onPointSelected: cubit.selectPointIndex,
                  ),
                  const SizedBox(height: 16),
                  ExerciseInsightsCard(analytics: state.analytics),
                  const SizedBox(height: 16),
                  _EpleyFormulaNote(
                    isBodyweightMode: state.analytics.isBodyweightMode,
                    colors: c,
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ExerciseSelectorBanner extends StatelessWidget {
  final ExerciseKey selectedExercise;
  final List<ExerciseKey> exercises;
  final AppColors colors;
  final ValueChanged<ExerciseKey> onSelected;

  const _ExerciseSelectorBanner({
    required this.selectedExercise,
    required this.exercises,
    required this.colors,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.primaryAccent.withAlpha(110)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ExerciseKey>(
          value: selectedExercise,
          isExpanded: true,
          dropdownColor: c.cardBg,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.primaryAccent),
          items: exercises.map((ex) {
            return DropdownMenuItem<ExerciseKey>(
              value: ex,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      ex.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.elevatedBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${equipmentLabel(ex.equipment)} · ${ex.sessionsCount}',
                      style: TextStyle(fontSize: 11, color: c.primarySoft),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onSelected(val);
          },
        ),
      ),
    );
  }
}

class _EpleyFormulaNote extends StatelessWidget {
  final bool isBodyweightMode;
  final AppColors colors;

  const _EpleyFormulaNote({
    required this.isBodyweightMode,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.functions_rounded, size: 18, color: c.primarySoft),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isBodyweightMode
                  ? 'Для вправ із власною вагою враховуються лише робочі підходи (розминка відсіюється), а прогрес відстежується за максимумом і сумою повторень.'
                  : 'На графіку враховуються лише робочі підходи (розминка відсіюється). Можливий максимум ваги на 1 раз (1ПМ) — це орієнтир, скільки кг ви могли б підняти одноразово, виходячи з ваших робочих підходів. Коли ви впевнено робите 8–12 повторень, час збільшувати робочу вагу.',
              style: TextStyle(fontSize: 12, height: 1.4, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
