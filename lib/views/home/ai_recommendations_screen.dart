import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/recommendation_model.dart';
import 'package:smart_study_companion/viewmodels/recommendation_viewmodel.dart';
import 'recommendation_detail_screen.dart';

class AiRecommendationsScreen extends StatelessWidget {
  const AiRecommendationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Recommendations'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Consumer<RecommendationViewModel>(
        builder: (context, recVm, child) {
          if (recVm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final recommendations = recVm.recommendations;

          if (recommendations.isEmpty) {
            return const Center(
              child: Text(
                'No recommendations at the moment.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              return _buildRecommendationCard(context, recommendations[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildRecommendationCard(
      BuildContext context, RecommendationModel recommendation) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                RecommendationDetailScreen(recommendation: recommendation),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(recommendation.icon,
                          color: recommendation.priorityColor, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          recommendation.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: recommendation.priorityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          recommendation.priorityLabel.toUpperCase(),
                          style: TextStyle(
                            color: recommendation.priorityColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.schedule,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        recommendation.duration,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
