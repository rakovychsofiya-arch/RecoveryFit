import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/database/database_helper.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/analytics/domain/usecases/get_exercise_progress_usecase.dart';
import 'features/analytics/domain/usecases/get_readiness_acwr_usecase.dart';
import 'features/analytics/domain/usecases/get_recovery_calendar_usecase.dart';
import 'features/analytics/domain/usecases/get_sleep_analytics_usecase.dart';
import 'features/analytics/domain/usecases/get_workout_analytics_usecase.dart';
import 'features/analytics/presentation/cubit/analytics_cubit.dart';
import 'features/analytics/presentation/cubit/exercise_progress_cubit.dart';
import 'features/analytics/presentation/cubit/muscle_balance_cubit.dart';
import 'features/analytics/presentation/cubit/readiness_acwr_cubit.dart';
import 'features/analytics/presentation/cubit/recovery_calendar_cubit.dart';
import 'features/health/data/datasources/health_remote_data_source.dart';
import 'features/health/data/repositories/health_repository_impl.dart';
import 'features/health/domain/repositories/health_repository.dart';
import 'features/health/domain/usecases/get_daily_health_usecase.dart';
import 'features/health/domain/usecases/get_sleep_sessions_usecase.dart';
import 'features/health/presentation/cubit/health_cubit.dart';
import 'features/navigation/main_navigation_screen.dart';
import 'features/workouts/data/datasource/workout_local_data_source.dart';
import 'features/workouts/data/repositories/workout_repository_impl.dart';
import 'features/workouts/domain/usecases/delete_workout_usecase.dart';
import 'features/workouts/domain/usecases/get_exercises_usecase.dart';
import 'features/workouts/domain/usecases/get_templates_usecase.dart';
import 'features/workouts/domain/usecases/get_workout_usecase.dart';
import 'features/workouts/domain/usecases/manage_demo_workouts_usecase.dart';
import 'features/workouts/domain/usecases/save_template_usecase.dart';
import 'features/workouts/domain/usecases/save_workout_usecase.dart';
import 'features/workouts/domain/usecases/sync_workouts_with_health_usecase.dart';
import 'features/workouts/presentation/cubit/active_workout_cubit.dart';
import 'features/workouts/presentation/cubit/workout_history_cubit.dart';
import 'features/workouts/presentation/cubit/workout_templates_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Ініціалізація бази даних SQLite
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database; // Тригерить створення таблиць та початковий seed вправ
  final initialThemeMode = await ThemeCubit.loadSavedThemeMode(dbHelper);

  // 2. Ініціалізація локальних сповіщень (для таймера та годинника)
  await NotificationService.instance.init();

  // 3. Data Sources
  final workoutLocalDataSource = WorkoutLocalDataSourceImpl(dbHelper: dbHelper);
  final healthRemoteDataSource = HealthRemoteDataSourceImpl();

  // 3. Repositories
  final workoutRepository = WorkoutRepositoryImpl(localDataSource: workoutLocalDataSource);
  final healthRepository = HealthRepositoryImpl(
    remoteDataSource: healthRemoteDataSource,
    dbHelper: dbHelper,
  );

  // 4. Use Cases
  final getExercisesUseCase = GetExercisesUseCase(workoutRepository);
  final getTemplatesUseCase = GetTemplatesUseCase(workoutRepository);
  final saveTemplateUseCase = SaveTemplateUseCase(workoutRepository);
  final getWorkoutsUseCase = GetWorkoutsUseCase(workoutRepository);
  final saveWorkoutUseCase = SaveWorkoutUseCase(workoutRepository);
  final deleteWorkoutUseCase = DeleteWorkoutUseCase(workoutRepository);
  final manageDemoWorkoutsUseCase = ManageDemoWorkoutsUseCase(
    workoutRepository: workoutRepository,
  );

  // Автоматичне демо-наповнення при першому відкритті на iOS (симулятор / перегляд без Apple Watch)
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    final iosInitialized = await dbHelper.getSetting('ios_demo_initialized');
    if (iosInitialized == null) {
      final existingWorkouts = await workoutRepository.getWorkouts();
      if (existingWorkouts.isEmpty) {
        await manageDemoWorkoutsUseCase.seedDemoWorkouts();
      }
      await dbHelper.setSetting('demo_health_enabled', 'true');
      await dbHelper.setSetting('ios_demo_initialized', 'true');
    }
  }

  final getDailyHealthUseCase = GetDailyHealthUseCase(healthRepository);
  final getSleepSessionsUseCase = GetSleepSessionsUseCase(healthRepository);
  final getSleepAnalyticsSessionsUseCase = GetSleepAnalyticsSessionsUseCase(healthRepository);
  final getRecoveryCalendarUseCase = GetRecoveryCalendarUseCase(
    healthRepository: healthRepository,
    workoutRepository: workoutRepository,
  );
  final getExerciseProgressUseCase = GetExerciseProgressUseCase(
    workoutRepository: workoutRepository,
    healthRepository: healthRepository,
  );
  final getWorkoutAnalyticsUseCase = GetWorkoutAnalyticsUseCase(
    workoutRepository: workoutRepository,
  );
  final getReadinessAcwrUseCase = GetReadinessAcwrUseCase(
    workoutRepository: workoutRepository,
    healthRepository: healthRepository,
  );
  final syncWorkoutsWithHealthUseCase = SyncWorkoutsWithHealthUseCase(
    healthRepository: healthRepository,
    workoutRepository: workoutRepository,
  );

  runApp(FitnessApp(
    getExercisesUseCase: getExercisesUseCase,
    getTemplatesUseCase: getTemplatesUseCase,
    saveTemplateUseCase: saveTemplateUseCase,
    getWorkoutsUseCase: getWorkoutsUseCase,
    saveWorkoutUseCase: saveWorkoutUseCase,
    deleteWorkoutUseCase: deleteWorkoutUseCase,
    manageDemoWorkoutsUseCase: manageDemoWorkoutsUseCase,
    getDailyHealthUseCase: getDailyHealthUseCase,
    getSleepSessionsUseCase: getSleepSessionsUseCase,
    getSleepAnalyticsSessionsUseCase: getSleepAnalyticsSessionsUseCase,
    getRecoveryCalendarUseCase: getRecoveryCalendarUseCase,
    getExerciseProgressUseCase: getExerciseProgressUseCase,
    getWorkoutAnalyticsUseCase: getWorkoutAnalyticsUseCase,
    getReadinessAcwrUseCase: getReadinessAcwrUseCase,
    syncWorkoutsWithHealthUseCase: syncWorkoutsWithHealthUseCase,
    workoutRepository: workoutRepository,
    healthRepository: healthRepository,
    dbHelper: dbHelper,
    initialThemeMode: initialThemeMode,
  ));
}

class FitnessApp extends StatelessWidget {
  final GetExercisesUseCase getExercisesUseCase;
  final GetTemplatesUseCase getTemplatesUseCase;
  final SaveTemplateUseCase saveTemplateUseCase;
  final GetWorkoutsUseCase getWorkoutsUseCase;
  final SaveWorkoutUseCase saveWorkoutUseCase;
  final DeleteWorkoutUseCase deleteWorkoutUseCase;
  final ManageDemoWorkoutsUseCase manageDemoWorkoutsUseCase;
  final GetDailyHealthUseCase getDailyHealthUseCase;
  final GetSleepSessionsUseCase getSleepSessionsUseCase;
  final GetSleepAnalyticsSessionsUseCase getSleepAnalyticsSessionsUseCase;
  final GetRecoveryCalendarUseCase getRecoveryCalendarUseCase;
  final GetExerciseProgressUseCase getExerciseProgressUseCase;
  final GetWorkoutAnalyticsUseCase getWorkoutAnalyticsUseCase;
  final GetReadinessAcwrUseCase getReadinessAcwrUseCase;
  final SyncWorkoutsWithHealthUseCase syncWorkoutsWithHealthUseCase;
  final WorkoutRepositoryImpl workoutRepository;
  final HealthRepository healthRepository;
  final DatabaseHelper dbHelper;
  final ThemeMode initialThemeMode;

  const FitnessApp({
    super.key,
    required this.getExercisesUseCase,
    required this.getTemplatesUseCase,
    required this.saveTemplateUseCase,
    required this.getWorkoutsUseCase,
    required this.saveWorkoutUseCase,
    required this.deleteWorkoutUseCase,
    required this.manageDemoWorkoutsUseCase,
    required this.getDailyHealthUseCase,
    required this.getSleepSessionsUseCase,
    required this.getSleepAnalyticsSessionsUseCase,
    required this.getRecoveryCalendarUseCase,
    required this.getExerciseProgressUseCase,
    required this.getWorkoutAnalyticsUseCase,
    required this.getReadinessAcwrUseCase,
    required this.syncWorkoutsWithHealthUseCase,
    required this.workoutRepository,
    required this.healthRepository,
    required this.dbHelper,
    required this.initialThemeMode,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeCubit(
            dbHelper: dbHelper,
            initialMode: initialThemeMode,
          ),
        ),
        BlocProvider(
          create: (_) => HealthCubit(
            getDailyHealthUseCase: getDailyHealthUseCase,
            getSleepSessionsUseCase: getSleepSessionsUseCase,
            healthRepository: healthRepository,
          )..fetchTodayHealth(),
        ),
        BlocProvider(
          create: (_) => AnalyticsCubit(
            getSleepAnalyticsSessionsUseCase: getSleepAnalyticsSessionsUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => RecoveryCalendarCubit(
            getRecoveryCalendarUseCase: getRecoveryCalendarUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => ExerciseProgressCubit(
            getExerciseProgressUseCase: getExerciseProgressUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => ReadinessAcwrCubit(
            getReadinessAcwrUseCase: getReadinessAcwrUseCase,
          )..load(),
        ),
        BlocProvider(
          create: (_) => MuscleBalanceCubit(
            getWorkoutAnalyticsUseCase: getWorkoutAnalyticsUseCase,
          ),
        ),
        BlocProvider(
          create: (_) => WorkoutTemplatesCubit(
            getTemplatesUseCase: getTemplatesUseCase,
            saveTemplateUseCase: saveTemplateUseCase,
            repository: workoutRepository,
          )..loadTemplates(),
        ),
        BlocProvider(
          create: (_) => WorkoutHistoryCubit(
            getWorkoutsUseCase: getWorkoutsUseCase,
            deleteWorkoutUseCase: deleteWorkoutUseCase,
            saveWorkoutUseCase: saveWorkoutUseCase,
            syncWorkoutsWithHealthUseCase: syncWorkoutsWithHealthUseCase,
            manageDemoWorkoutsUseCase: manageDemoWorkoutsUseCase,
          )..loadHistory(),
        ),
        BlocProvider(
          create: (_) => ActiveWorkoutCubit(
            saveWorkoutUseCase: saveWorkoutUseCase,
            healthRepository: healthRepository,
          ),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'RecoveryFit',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: MainNavigationScreen(getExercisesUseCase: getExercisesUseCase),
          );
        },
      ),
    );
  }
}
