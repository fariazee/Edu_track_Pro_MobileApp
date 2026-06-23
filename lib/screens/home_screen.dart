import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/common_widgets.dart';
import 'analyst/attendance_analyst_screen.dart';
import 'analyst/demographics_screen.dart';
import 'analyst/dropout_screen.dart';
import 'feedback_screen.dart';
import 'login_screen.dart';
import 'student/exam_score_screen.dart';
import 'student/predict_short_screen.dart';
import 'student/student_attendance_screen.dart';
import 'student/student_charts_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final isAnalyst = user.isAnalyst;

    return Scaffold(
      body: Column(
        children: [
          PremiumHeader(
            title: 'Hello, ${user.username}!',
            subtitle: isAnalyst ? 'Analyst Dashboard' : 'Student Portal',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (isAnalyst) ...[
                  FeatureCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Dropout Prediction',
                    subtitle: 'Predict graduate vs dropout risk',
                    color: Colors.orange,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DropoutScreen())),
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.people,
                    title: 'Demographics',
                    subtitle: 'Student population analytics',
                    color: Colors.purple,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DemographicsScreen())),
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.bar_chart,
                    title: 'Attendance Analytics',
                    subtitle: 'Course-level attendance charts',
                    color: AppTheme.primary,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceAnalystScreen())),
                  ),
                ] else ...[
                  FeatureCard(
                    icon: Icons.auto_graph,
                    title: 'Quick Score Predict',
                    subtitle: 'Predict exam score from study hours',
                    color: AppTheme.primary,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PredictShortScreen())),
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.assignment,
                    title: 'Full Exam Prediction',
                    subtitle: 'Study, sleep, attendance & more',
                    color: Colors.indigo,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamScoreScreen())),
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.calendar_today,
                    title: 'Attendance Lookup',
                    subtitle: 'Student attendance predictions',
                    color: Colors.teal,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentAttendanceScreen())),
                  ),
                  const SizedBox(height: 12),
                  FeatureCard(
                    icon: Icons.pie_chart,
                    title: 'My Charts',
                    subtitle: 'Attendance breakdown & courses',
                    color: Colors.deepOrange,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentChartsScreen())),
                  ),
                ],
                const SizedBox(height: 12),
                FeatureCard(
                  icon: Icons.feedback,
                  title: 'Feedback',
                  subtitle: 'Share your experience',
                  color: Colors.green,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.read<AuthProvider>().logout();
          if (!context.mounted) return;
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
        },
        backgroundColor: Colors.red.shade400,
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
      ),
    );
  }
}
