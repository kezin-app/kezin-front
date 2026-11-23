import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The status components of `Base / Common / Feedback`: `Shared/StateView`,
/// `Shared/AnswerPage` and `Shared/Illustration/Status` of page
/// `01 — Base · Shared`, one use case per Figma variant. Sample texts are
/// the Figma defaults, catalogue content, not app text.
abstract final class StatusUseCases {
  static const String stateViewTitle = 'Пока нет встреч';
  static const String stateViewDescription =
      'Попробуй изменить дату или выбрать другие категории.';
  static const String stateViewAction = 'Изменить фильтры';
  static const String answerTitle = 'Результат операции';
  static const String answerDescription =
      'Подробности результата и дальнейшие действия.';
  static const String answerDetails = 'Дополнительная информация';
  static const String answerPrimary = 'Продолжить';
  static const String answerSecondary = 'На главную';
  static const String longText =
      'Не удалось загрузить данные профиля, потому что соединение с '
      'сервером прервалось во время отправки запроса';

  /// Height of the AnswerPage stage: the Figma default frame (390 × 844).
  static const double answerPageStageHeight = 844;

  /// Figma `Type` of `Shared/StateView`.
  static const Map<String, KezinStateViewType> stateViewVariants = {
    'Empty': KezinStateViewType.empty,
    'Error': KezinStateViewType.error,
    'Offline': KezinStateViewType.offline,
    'No Permission': KezinStateViewType.noPermission,
  };

  /// Figma `Status` of `Shared/AnswerPage`.
  static const Map<String, KezinAnswerPageStatus> answerPageVariants = {
    'Success': KezinAnswerPageStatus.success,
    'Error': KezinAnswerPageStatus.error,
    'Empty': KezinAnswerPageStatus.empty,
    'Offline': KezinAnswerPageStatus.offline,
    'Loading': KezinAnswerPageStatus.loading,
  };

  /// Illustration widths: the Figma component and the StateView size.
  static const List<double> illustrationWidths = [
    KezinSize.illustrationWidth,
    KezinSize.stateViewIllustrationWidth,
  ];

  static WidgetbookComponent stateView() => WidgetbookComponent(
    name: 'StateView',
    useCases: [
      for (final MapEntry(key: variant, value: type)
          in stateViewVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final long = DataDisplayKnobs.text(context, 'Short', 'Long');
            return ActionStage(
              width: ActionKnobs.width(context),
              child: KezinStateView(
                type: type,
                title: long == 'Short' ? stateViewTitle : longText,
                description: long == 'Short' ? stateViewDescription : longText,
                actionLabel:
                    DataDisplayKnobs.flag(
                      context,
                      // Widgetbook knob name. hardcoded-ui-text: allow
                      'Show action',
                      initialValue: true,
                    )
                    ? stateViewAction
                    : null,
                onAction: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent answerPage() => WidgetbookComponent(
    name: 'AnswerPage',
    useCases: [
      for (final MapEntry(key: variant, value: status)
          in answerPageVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final loading = status == KezinAnswerPageStatus.loading;
            final long = DataDisplayKnobs.text(context, 'Short', 'Long');
            // Status=Loading has no actions: no action knobs.
            final showActions =
                !loading &&
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show actions',
                  initialValue: true,
                );
            final showSecondary =
                showActions &&
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show secondary action',
                  initialValue: true,
                );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SizedBox(
                height: answerPageStageHeight,
                child: KezinAnswerPage(
                  status: status,
                  title: long == 'Short' ? answerTitle : longText,
                  description: long == 'Short' ? answerDescription : longText,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  details: DataDisplayKnobs.flag(context, 'Show details')
                      ? answerDetails
                      : null,
                  primaryActionLabel: showActions ? answerPrimary : null,
                  onPrimaryAction: showActions ? () {} : null,
                  secondaryActionLabel: showSecondary ? answerSecondary : null,
                  onSecondaryAction: showSecondary ? () {} : null,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent illustration() => WidgetbookComponent(
    name: 'Illustration',
    useCases: [
      for (final scene in KezinIllustrations.values)
        WidgetbookUseCase(
          name: scene.figmaType,
          builder: (context) => ActionStage(
            width: KezinSize.referenceWidthMobile,
            child: KezinIllustration(
              scene,
              width: context.knobs.object.segmented(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Width',
                options: illustrationWidths,
                labelBuilder: (value) => value.toStringAsFixed(0),
              ),
            ),
          ),
        ),
    ],
  );
}
