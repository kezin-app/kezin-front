import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/data_display/data_display_knobs.dart';
import 'package:kezin_widgetbook/src/components/product/product_events_places.dart';
import 'package:kezin_widgetbook/src/components/product/product_filters_pickers.dart';
import 'package:kezin_widgetbook/src/components/product/product_messaging_account.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Components → Product`: the people and profile components of page
/// `04 — Product · Shared` (package `shared`) and, from
/// [ProductEventsPlaces], its events and places components and, from
/// [ProductMessagingAccount], its notifications, messaging, account, auth
/// and report / block components and, from [ProductFiltersPickers], the
/// filters, location pickers and QR scanner of pages `04`–`06`; one use case
/// per Figma variant, each in a stage with a container-width knob. Sample
/// texts are catalogue content in the Figma copy, not app text; captions
/// are gender-neutral and carry no city or join time (BRQ-05 R11).
abstract final class ProductFolder {
  static const String name = 'Product';

  static const List<String> families = [
    'ParticipantRow',
    'RequestRow',
    'ReliabilityCard',
    'ProfileStats',
    'ProfileHeader',
    'AttendanceSummary',
    ...ProductEventsPlaces.families,
    ...ProductMessagingAccount.families,
    ...ProductFiltersPickers.families,
  ];

  /// Stage widths: Figma 408 / 440, a common 360 and the narrowest 320.
  static const List<double> widths = [408, 360, 320];
  static const List<double> headerWidths = [440, 360, 320];

  /// ReliabilityCard: Figma 358 and the narrowest 320.
  static const List<double> cardWidths = [358, 320];

  static const String personName = 'Айдана К.';
  static const String decline = 'Отклонить';
  static const String approve = 'Одобрить';

  /// Figma `Role` → a gender-neutral caption.
  static const Map<KezinParticipantRole, String> participantCaptions = {
    KezinParticipantRole.organizer: 'Организатор встречи',
    KezinParticipantRole.joined: 'В списке участников',
    KezinParticipantRole.confirmed: 'Участие подтверждено',
    KezinParticipantRole.waitlisted: 'Лист ожидания',
    KezinParticipantRole.cancelled: 'Участие отменено',
    KezinParticipantRole.request: 'Заявка на участие',
    KezinParticipantRole.attendance: 'Отмечено по QR-коду',
  };

  static const String requestType = 'Апелляция · KZ-2026-000123';
  static const String requestSubject = 'Ограничение «только с одобрением»';
  static const String requestMeta = 'Подана 9 нояб. · ответ до 12 нояб.';

  /// Figma `Status` → status label text.
  static String requestLabel(KezinRequestStatus status) => switch (status) {
    KezinRequestStatus.underReview => 'На рассмотрении',
    KezinRequestStatus.approved => 'Одобрена',
    KezinRequestStatus.rejected => 'Отклонена',
    KezinRequestStatus.cancelled => 'Отозвана',
    KezinRequestStatus.done => 'Завершена',
  };

  static const String reliabilityTitle = 'Ваша надёжность';
  static const String reliabilityDescription =
      'Видна только вам. Вы пришли на 9 из 10 подтверждённых встреч.';

  /// Figma `State` → the action label.
  static const Map<KezinReliabilityState, String> reliabilityActions = {
    KezinReliabilityState.normal: 'Как считается',
    KezinReliabilityState.restricted: 'Подробнее и обжаловать',
  };

  static const String statsCreated = '24';
  static const String statsCreatedLabel = 'встреч создано';
  static const String statsAttended = '31';
  static const String statsAttendedLabel = 'встреч посещено';
  static const String statsRate = '80 %';
  static const int statsRateMeter = 8;
  static const String statsRateLabel = 'явка на встречах человека';
  static const String statsCancellations = '1';
  static const String statsCancellationsLabel = 'отмена за 90 дней';
  static const String statsCancellationsNote = '+1 форс-мажор';
  static const String statsHow = 'Как считаем — только встречи с отметкой явки';
  static const String statsPendingNote =
      'покажем после 3 встреч с отметкой явки';

  static const String headerMeta =
      'Алматы · в Kezin 1 год 2 месяца · Русский, Қазақша';
  static const String commercial = 'Коммерческий';
  static const String addCover = 'Добавить обложку';
  static const String changeCover = 'Изменить обложку';
  static const String edit = 'Редактировать';
  static const String coverAlt = 'Горы над Алматы';

  static const String summaryTitle = 'Отмечено 4 из 10';
  static const String summaryHint =
      'Покажите QR-код участникам или отметьте их вручную до пн, 16 ноября, '
      '00:00';

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _participantRow(),
      _requestRow(),
      _reliabilityCard(),
      _profileStats(),
      _profileHeader(),
      _attendanceSummary(),
      ...ProductEventsPlaces.components(),
      ...ProductMessagingAccount.components(),
      ...ProductFiltersPickers.components(),
    ],
  );

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static String _variant(Enum value) =>
      value.name[0].toUpperCase() + value.name.substring(1);

  static WidgetbookComponent _participantRow() => WidgetbookComponent(
    name: 'ParticipantRow',
    useCases: [
      for (final role in KezinParticipantRole.values)
        WidgetbookUseCase(
          name: _variant(role),
          builder: (context) {
            final person = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Name',
              initialValue: personName,
            );
            final caption = context.knobs.string(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Caption',
              initialValue: participantCaptions[role] ?? '',
            );
            final photo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Photo',
            );
            final locked = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Locked (organizer)',
            );
            return ActionStage(
              width: _width(context, widths),
              child: SelectionValueHost<bool>(
                key: ValueKey(role),
                initialValue: false,
                builder: (context, attended, onAttended) => KezinParticipantRow(
                  role: role,
                  name: person,
                  caption: caption.isEmpty ? null : caption,
                  avatar: photo ? DataDisplayKnobs.photo : null,
                  position: 2,
                  onTap: () {},
                  onMore: () {},
                  declineLabel: decline,
                  onDecline: () {},
                  approveLabel: approve,
                  onApprove: () {},
                  attended: attended,
                  attendanceLocked: locked,
                  onAttendedChanged: onAttended,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _requestRow() => WidgetbookComponent(
    name: 'RequestRow',
    useCases: [
      for (final status in KezinRequestStatus.values)
        WidgetbookUseCase(
          name: _variant(status),
          builder: (context) => ActionStage(
            width: _width(context, widths),
            child: KezinRequestRow(
              type: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Type',
                initialValue: requestType,
              ),
              subject: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Subject',
                initialValue: requestSubject,
              ),
              meta: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Meta',
                initialValue: requestMeta,
              ),
              status: status,
              statusLabel: requestLabel(status),
              showDivider: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show Divider',
                initialValue: true,
              ),
              onTap: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _reliabilityCard() => WidgetbookComponent(
    name: 'ReliabilityCard',
    useCases: [
      for (final state in KezinReliabilityState.values)
        WidgetbookUseCase(
          name: _variant(state),
          builder: (context) {
            final restricted = state == KezinReliabilityState.restricted;
            return ActionStage(
              width: _width(context, cardWidths),
              child: KezinReliabilityCard(
                state: state,
                title: reliabilityTitle,
                value: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Value',
                  initialValue: restricted ? '40 %' : '90 %',
                ),
                meterValue: context.knobs.int.slider(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Meter',
                  initialValue: restricted ? 4 : 9,
                  max: 10,
                ),
                description: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Description',
                  initialValue: reliabilityDescription,
                ),
                actionLabel: reliabilityActions[state],
                onAction: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _profileStats() => WidgetbookComponent(
    name: 'ProfileStats',
    useCases: [
      for (final rate in KezinRateState.values)
        WidgetbookUseCase(
          name: _variant(rate),
          builder: (context) {
            final reputation = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Reputation',
              initialValue: true,
            );
            final note = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Cancellations Note',
              initialValue: true,
            );
            return ActionStage(
              width: _width(context, widths),
              child: KezinProfileStats(
                created: statsCreated,
                createdLabel: statsCreatedLabel,
                attended: statsAttended,
                attendedLabel: statsAttendedLabel,
                reputation: reputation
                    ? KezinProfileReputation(
                        rate: rate,
                        rateValue: statsRate,
                        rateMeterValue: statsRateMeter,
                        rateLabel: statsRateLabel,
                        rateNote: rate == KezinRateState.pending
                            ? statsPendingNote
                            : null,
                        cancellations: statsCancellations,
                        cancellationsLabel: statsCancellationsLabel,
                        cancellationsNote: note ? statsCancellationsNote : null,
                      )
                    : null,
                howLabel: statsHow,
                onHow: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _profileHeader() => WidgetbookComponent(
    name: 'ProfileHeader',
    useCases: [
      for (final view in KezinProfileView.values)
        WidgetbookUseCase(
          name: _variant(view),
          builder: (context) {
            final own = view == KezinProfileView.own;
            final photo = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Cover Photo',
            );
            final upload = own
                ? context.knobs.object.segmented(
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    label: 'Upload',
                    options: KezinProfileUpload.values,
                    initialOption: KezinProfileUpload.none,
                    labelBuilder: _variant,
                  )
                : KezinProfileUpload.none;
            final showCommercial = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Commercial',
              initialValue: !own,
            );
            return ActionStage(
              width: _width(context, headerWidths),
              child: KezinProfileHeader(
                view: view,
                name: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Name',
                  initialValue: personName,
                ),
                meta: context.knobs.string(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Meta',
                  initialValue: headerMeta,
                ),
                commercialLabel: showCommercial ? commercial : null,
                cover: photo ? DataDisplayKnobs.photo : null,
                coverAlt: coverAlt,
                upload: upload,
                coverActionLabel: photo ? changeCover : addCover,
                onCoverTap: () {},
                onAvatarTap: () {},
                editLabel: edit,
                onEdit: () {},
                onSettings: () {},
                onBack: () {},
                onMore: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _attendanceSummary() => WidgetbookComponent(
    name: 'AttendanceSummary',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final hint = context.knobs.boolean(
            // Widgetbook knob name. hardcoded-ui-text: allow
            label: 'Show Hint',
            initialValue: true,
          );
          return ActionStage(
            width: _width(context, widths),
            child: KezinAttendanceSummary(
              title: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Title',
                initialValue: summaryTitle,
              ),
              hint: hint ? summaryHint : null,
            ),
          );
        },
      ),
    ],
  );
}
