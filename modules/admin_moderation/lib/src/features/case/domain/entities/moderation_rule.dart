import 'package:equatable/equatable.dart';

/// Where a rule reference comes from.
enum ModerationRuleKind {
  /// A community rule P1 to P19 (Community and Event Safety Rules, 6.2).
  community,

  /// A report category R1 to R17 (BRQ-11 R1).
  category,
}

/// A rule an action cites (BRQ-13 S2 step 2): P1 to P19 or R1 to R17. The
/// titles come from the module's ARB; there is no server list (user
/// decision 2026-11-27, Q5).
final class ModerationRule extends Equatable {
  const ModerationRule._(this.code, this.kind);

  /// "P1" to "P19", "R1" to "R17".
  final String code;
  final ModerationRuleKind kind;

  /// Every rule in picker order: P1 to P19, then R1 to R17.
  static final List<ModerationRule> all = List.unmodifiable([
    for (var i = 1; i <= 19; i++)
      ModerationRule._('P$i', ModerationRuleKind.community),
    for (var i = 1; i <= 17; i++)
      ModerationRule._('R$i', ModerationRuleKind.category),
  ]);

  /// The rule with [code], or null for an unknown code.
  static ModerationRule? byCode(String? code) {
    for (final rule in all) {
      if (rule.code == code) return rule;
    }
    return null;
  }

  @override
  List<Object?> get props => [code, kind];
}
