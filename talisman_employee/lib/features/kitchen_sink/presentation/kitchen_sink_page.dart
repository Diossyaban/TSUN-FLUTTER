import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/input_glass.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_heading.dart';

/// Phase 1 deliverable: one page that renders every atom of the design
/// system. Reachable at `/dev/kitchen-sink`.
class KitchenSinkPage extends StatefulWidget {
  const KitchenSinkPage({super.key});

  @override
  State<KitchenSinkPage> createState() => _KitchenSinkPageState();
}

class _KitchenSinkPageState extends State<KitchenSinkPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassPageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(
              title: 'Design Kit',
              subtitle: 'Component reference',
              icon: FontAwesomeIcons.swatchbook,
            ),
            const SectionHeading('Buttons'),
            GlassCard(
              child: Column(
                children: [
                  PrimaryButton(label: 'Primary', onPressed: () {}),
                  const SizedBox(height: 12),
                  SecondaryButton(label: 'Secondary', onPressed: () {}),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Disabled',
                    enabled: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x5l),
            const SectionHeading('Badges'),
            GlassCard(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: const [
                  PillBadge('Open'),
                  PillBadge('Level 1'),
                  PillBadge('12.5%'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x5l),
            const SectionHeading('Inputs'),
            GlassCard(
              child: Column(
                children: [
                  InputGlass(
                    controller: _text,
                    hint: 'Email',
                    icon: FontAwesomeIcons.envelope,
                  ),
                  const SizedBox(height: 14),
                  TextAreaGlass(
                    controller: _text,
                    hint: 'Keterangan',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x5l),
            const SectionHeading('Feedback'),
            GlassCard(
              child: Column(
                children: [
                  const AppSpinner(),
                  const SizedBox(height: 16),
                  Text(
                    'Spinner 46 × 46, 0.9s linear',
                    style: AppText.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x5l),
            const EmptyState(
              title: 'Empty State',
              message: 'Glass card with centred copy.',
              icon: Icons.inbox_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
