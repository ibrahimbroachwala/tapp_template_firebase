import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/services/analytics/analytics_service.dart';
import '../../../../core/services/feedback/feedback_service.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';

/// What the feedback is about. [label] must match the choices of question 1
/// in the PostHog survey exactly (it is sent as-is, whatever the app's language).
enum FeedbackType {
  bug('Bug', Icons.bug_report_outlined),
  idea('Idea', Icons.lightbulb_outline_rounded),
  other('Other', Icons.chat_bubble_outline_rounded);

  const FeedbackType(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// In-app feedback (bugs, ideas and feature requests), stored as responses to a
/// PostHog "API" survey ([AppConfig.feedbackSurveyId]). The survey's questions,
/// in this order:
///   1. Single choice: Bug / Idea / Other
///   2. Open text: the message
/// PostHog adds the user, app version, device and session replay to each response.
///
/// There's deliberately no star rating: it looks like a store rating, and people
/// who "already rated" here are less likely to rate the app in the store.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  var _type = FeedbackType.idea;
  var _sent = false;
  String? _error;

  // Kept so dispose() can report a dismissal: ref can't be used there.
  late final AnalyticsService _analytics;

  @override
  void initState() {
    super.initState();
    _analytics = ref.analytics;
    unawaited(_analytics.surveyShown(AppConfig.feedbackSurveyId));
  }

  @override
  void dispose() {
    if (!_sent) unawaited(_analytics.surveyDismissed(AppConfig.feedbackSurveyId));
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    final message = _message.text.trim();
    if (message.isEmpty) {
      setState(() => _error = context.l10n.feedbackMessageRequired);
      return;
    }
    // PostHog queues the event (and retries when offline), so there's nothing to wait for.
    unawaited(_analytics.surveySent(AppConfig.feedbackSurveyId, [_type.label, message]));
    _sent = true;
    ref.haptics.success();
    AppToast.success(context.l10n.feedbackThanks);
    context.pop();
  }

  Future<void> _emailInstead() async {
    final l10n = context.l10n;
    final opened = await ref.read(feedbackServiceProvider).sendFeedback(l10n);
    if (!opened) AppToast.info(l10n.feedbackNoEmailApp(AppConfig.supportEmail));
  }

  String _typeName(AppLocalizations l10n, FeedbackType type) => switch (type) {
    FeedbackType.bug => l10n.feedbackTypeBug,
    FeedbackType.idea => l10n.feedbackTypeIdea,
    FeedbackType.other => l10n.feedbackTypeOther,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: GestureDetector(
        onTap: context.hideKeyboard,
        behavior: HitTestBehavior.opaque,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(l10n.feedbackIntro, style: context.textTheme.bodyLarge),
            verticalSpace(AppSpacing.xl),
            Text(l10n.feedbackTypeLabel, style: context.textTheme.titleSmall),
            verticalSpace(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final type in FeedbackType.values)
                  ChoiceChip(
                    avatar: Icon(type.icon),
                    label: Text(_typeName(l10n, type)),
                    selected: _type == type,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            verticalSpace(AppSpacing.xl),
            TextField(
              controller: _message,
              minLines: 5,
              maxLines: 10,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: l10n.feedbackMessageLabel,
                hintText: _type == FeedbackType.bug ? l10n.feedbackBugHint : l10n.feedbackMessageHint,
                alignLabelWithHint: true,
                errorText: _error,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
              ),
            ),
            verticalSpace(AppSpacing.lg),
            AppButton.primary(label: l10n.feedbackSubmit, icon: Icons.send_rounded, onPressed: _submit),
            verticalSpace(AppSpacing.sm),
            AppButton.text(label: l10n.feedbackEmailInstead, onPressed: _emailInstead),
          ],
        ),
      ),
    );
  }
}
