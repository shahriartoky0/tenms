import 'package:flutter/material.dart';

import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/post.dart';

/// Stateless detail screen — gets the post from the route, so it needs no
/// controller.
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Post #${post.id}')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(post.title, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(post.body, style: text.bodyLarge),
          const SizedBox(height: AppSpacing.xxl),
          AppButton(
            label: 'Primary action',
            icon: Icons.check_rounded,
            onPressed: () =>
                AppSnackbar.success('AppButton works', context: context),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Secondary',
            variant: const SecondaryButtonVariant(),
            onPressed: () =>
                AppSnackbar.info('Secondary tapped', context: context),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Outlined',
            variant: const OutlinedButtonVariant(),
            onPressed: () =>
                AppSnackbar.error('Example error snackbar', context: context),
          ),
          const SizedBox(height: AppSpacing.md),
          const AppButton(label: 'Loading', isLoading: true, onPressed: null),
        ],
      ),
    );
  }
}
