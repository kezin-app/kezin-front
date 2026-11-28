import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';
import 'package:shared/shared.dart';

/// The attendance meter has 10 segments (`KezinAttendanceMeter`). A segment
/// fills only when its whole tenth is reached (floor), so 95 % never reads
/// as full.
int _meterSegments(int percent) => percent.clamp(0, 100) ~/ 10;

/// A percent from the server, kept in 0..100 for display.
int displayPercent(int percent) => percent.clamp(0, 100);

extension OwnReputationPresentationX on OwnReputation {
  /// The reputation row of `KezinProfileStats` (BRQ-02 S2, R3, AC3): a
  /// dash and the note below 3 recorded events, otherwise a whole percent;
  /// the cancellations and the force majeure ones are told apart.
  KezinProfileReputation toPresentation(ClientProfileLocalizations l10n) {
    final rate = attendanceRatePercent;
    return KezinProfileReputation(
      rate: rate == null ? KezinRateState.pending : KezinRateState.shown,
      rateValue: rate == null
          ? null
          : l10n.ownProfilePercent(displayPercent(rate)),
      rateMeterValue: rate == null ? null : _meterSegments(rate),
      rateLabel: l10n.ownProfileRateLabel,
      rateNote: rate == null ? l10n.ownProfileRateNote : null,
      cancellations: '$cancellations90d',
      cancellationsLabel: l10n.ownProfileCancellationsLabel,
      cancellationsNote: l10n.ownProfileForceMajeureNote(
        forceMajeureCancellations90d,
      ),
    );
  }
}

extension OwnProfilePresentationX on OwnProfile {
  /// City and time on the platform, under the name.
  String metaText(ClientProfileLocalizations l10n) => l10n.ownProfileMeta(
    city,
    l10n.ownProfileMonthsOnPlatform(
      monthsOnPlatform < 0 ? 0 : monthsOnPlatform,
    ),
  );
}

extension OwnLanguagePresentationX on String {
  /// The name of a spoken-language code.
  String languageName(ClientProfileLocalizations l10n) => switch (this) {
    'ru' => l10n.ownProfileLanguageRu,
    'kk' => l10n.ownProfileLanguageKk,
    'en' => l10n.ownProfileLanguageEn,
    _ => l10n.ownProfileLanguageOther,
  };
}

/// Segments of the reliability meter for a whole percent.
int ownReliabilityMeterValue(int percent) => _meterSegments(percent);
