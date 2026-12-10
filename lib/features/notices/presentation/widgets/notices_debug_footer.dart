import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/network/mock/mock_failure_switch.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_button.dart';

/// Debug footer (Figma): arms the mock API to fail the next load or the next
/// save once, to show the error state and the rollback on demand. An armed
/// switch is filled; it clears itself when the failure has happened.
class NoticesDebugFooter extends StatelessWidget {
  const NoticesDebugFooter({required this.failures, super.key});

  final MockFailureSwitch failures;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: failures,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        // Wraps onto a second line on narrow phones / longer Bangla labels.
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: Text(
                'notices.debug.label'.tr(),
                style: AppTextStyles.debugLabel.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ),
            _Toggle(
              label: 'notices.debug.failNextLoad'.tr(),
              armed: failures.failNextLoad,
              onPressed: () => failures.failNextLoad = !failures.failNextLoad,
            ),
            _Toggle(
              label: 'notices.debug.failNextSave'.tr(),
              armed: failures.failNextSave,
              onPressed: () => failures.failNextSave = !failures.failNextSave,
            ),
          ],
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.armed,
    required this.onPressed,
  });

  final String label;
  final bool armed;
  final VoidCallback onPressed;

  // Armed changes colour only: same variant (size, padding, text) either way,
  // so arming never widens a toggle and wraps its neighbour onto a new line.
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = context.palette.primaryFill;
    return Semantics(
      toggled: armed,
      child: AppButton(
        label: label,
        variant: const MutedButtonVariant(),
        backgroundColor: armed ? fill : null,
        foregroundColor: armed ? colors.onPrimary : null,
        borderSide: armed ? BorderSide(color: fill) : null,
        onPressed: onPressed,
      ),
    );
  }
}
