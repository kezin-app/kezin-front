import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_review_decision/age_review_decision_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/extensions/age_review_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator decides an age review (BRQ-01 A14, AC10;
/// Q-USERS-1): "Keep refusal" or "Allow registration", each with a required
/// note. It stays open on a failure and writes the server's error in it; it
/// closes when the decision is saved (completes with true) or when the
/// review was decided meanwhile (completes with false, so the list reloads).
/// Needs the [AgeReviewDecisionBloc] of the screen.
abstract final class AgeReviewDecisionDialog {
  static Future<bool> show(
    BuildContext context, {
    required String reviewId,
    required AgeReviewDecision decision,
  }) async {
    final bloc = context.read<AgeReviewDecisionBloc>()
      ..add(const AgeReviewDecisionResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: AgeReviewDecisionDialogContent(
          reviewId: reviewId,
          decision: decision,
        ),
      ),
    );
    return done ?? false;
  }
}

class AgeReviewDecisionDialogContent extends StatefulWidget {
  const AgeReviewDecisionDialogContent({
    required this.reviewId,
    required this.decision,
    super.key,
  });

  final String reviewId;
  final AgeReviewDecision decision;

  @override
  State<AgeReviewDecisionDialogContent> createState() =>
      _AgeReviewDecisionDialogContentState();
}

class _AgeReviewDecisionDialogContentState
    extends State<AgeReviewDecisionDialogContent> {
  final _note = TextEditingController();
  bool _noteInvalid = false;
  String? _failureMessage;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final length = _note.text.trim().length;
    final invalid =
        length < AgeReviewRules.noteMinLength ||
        length > AgeReviewRules.noteMaxLength;
    setState(() {
      _noteInvalid = invalid;
      _failureMessage = null;
    });
    if (invalid) return;
    context.read<AgeReviewDecisionBloc>().add(
      AgeReviewDecisionSubmittedEvent(
        AgeReviewDecisionRequest(
          reviewId: widget.reviewId,
          decision: widget.decision,
          note: _note.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, AgeReviewDecisionState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isAgeReviewStale) {
      // The list reloads behind the dialog and shows the review as decided.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    setState(
      () => _failureMessage = failure.ageReviewMessage(context.l10n),
    );
  }

  bool get _isDirty => _note.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final decision = widget.decision;
    return BlocConsumer<AgeReviewDecisionBloc, AgeReviewDecisionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: decision.title(l10n),
            description: decision.description(l10n),
            primaryAction: KezinOverlayAction<bool>(
              label: decision.label(l10n),
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinTextArea(
                  label: l10n.ageReviewNoteLabel,
                  controller: _note,
                  required: true,
                  helperText: l10n.ageReviewNoteHelper,
                  errorText: _noteInvalid ? l10n.ageReviewNoteError : null,
                  maxLength: AgeReviewRules.noteMaxLength,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.ageReviewErrorTitle,
                    message: _failureMessage,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
