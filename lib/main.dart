import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/subject_viewmodel.dart';
import 'viewmodels/gamification_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'viewmodels/exam_viewmodel.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/recommendation_viewmodel.dart';
import 'viewmodels/feedback_viewmodel.dart';
import 'views/auth/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => SubjectViewModel()),
        ChangeNotifierProvider(create: (_) => GamificationViewModel()),
        ChangeNotifierProvider(create: (_) => TaskViewModel()),
        ChangeNotifierProvider(create: (_) => ExamViewModel()),
        ChangeNotifierProvider(create: (_) => AdminViewModel()),
        ChangeNotifierProvider(create: (_) => FeedbackViewModel()),
        ChangeNotifierProxyProvider<GamificationViewModel, RecommendationViewModel>(
          create: (_) => RecommendationViewModel(),
          update: (_, gamVm, recVm) {
            if (recVm != null) {
              if (!recVm.isInitialized) {
                recVm.init(
                  streak: gamVm.currentStreak,
                  xp: gamVm.xpPoints,
                  goalPct: gamVm.goalPercentage,
                );
              } else {
                recVm.updateStats(
                  streak: gamVm.currentStreak,
                  xp: gamVm.xpPoints,
                  goalPct: gamVm.goalPercentage,
                );
              }
            }
            return recVm!;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Smart Study Companion',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
