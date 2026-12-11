import 'dart:async';

import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_route_links.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_facts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_hero.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_top_bar.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The page of a catalog place (BRQ-04 S7.3; Figma «Страница места»): the
/// photos edge to edge, a rounded sheet over them with the name, the
/// address, the upcoming meetups, the description, the access rules or the
/// weekly hours, the directions with the route button and the tips, and the one
/// action pinned at the bottom: «Выбрать это место» in the event form (S7.4)
/// or «Создать встречу здесь» from the feed (BRQ-03 A12).
///
/// [footer] follows the tips at the end of the sheet; it brings its own top
/// gap (the upcoming events of the place page, BRQ-04 R24).
///
/// It draws its own top bar ([PlaceTopBar]), so the screen has no app bar.
class PlaceDetailView extends StatefulWidget {
  const PlaceDetailView({
    required this.place,
    required this.actionLabel,
    required this.onAction,
    required this.onBack,
    this.footer,
    super.key,
  });

  final PlaceDetails place;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback onBack;
  final Widget? footer;

  @override
  State<PlaceDetailView> createState() => _PlaceDetailViewState();
}

class _PlaceDetailViewState extends State<PlaceDetailView> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final summary = place.summary;
    final coverUrl = summary.coverUrl;
    final photos = place.photos.isEmpty && coverUrl != null
        ? [PlacePhoto(url: coverUrl, altText: summary.coverAlt)]
        : place.photos;
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = PlaceHero.heightFor(
      topInset: topInset,
      hasPhotos: photos.isNotEmpty,
    );
    final sheetTop = heroHeight - KezinShape.extraLarge;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.kezinColors.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  controller: _scroll,
                  // No bounce: it would open a gap above the photo.
                  physics: const ClampingScrollPhysics(),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: heroHeight,
                        child: PlaceHero(
                          photos: photos,
                          title: summary.name,
                          kindLabel: summary.kindLabel,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: sheetTop),
                        child: _Sheet(place: place, footer: widget.footer),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: PlaceTopBar(
                    title: summary.name,
                    scroll: _scroll,
                    solidAt: sheetTop - topInset - KezinSize.appBarCompact,
                    onBack: widget.onBack,
                  ),
                ),
              ],
            ),
          ),
          KezinBottomActionBar(
            primary: KezinBottomAction(
              label: widget.actionLabel,
              onPressed: widget.onAction,
            ),
          ),
        ],
      ),
    );
  }
}

/// The content on `Surface` with the Corner/Extra-large top.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.place, required this.footer});

  final PlaceDetails place;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = place.summary;
    final description = place.description ?? summary.shortDescription;
    final howToGet = place.howToGet;
    final tips = place.tips;
    final footer = this.footer;
    final latitude = summary.latitude;
    final longitude = summary.longitude;
    final point = latitude == null || longitude == null
        ? null
        : EventMapPoint(
            address: summary.addressText,
            latitude: latitude,
            longitude: longitude,
          );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.kezinColors.surface,
        shape: KezinShape.shapeExtraLargeTop,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KezinSpacing.spacing16,
          vertical: KezinSpacing.spacing24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                _Heading(summary: summary),
                if (summary.isClosedForEvent)
                  KezinBanner(
                    title: l10n.eventPlaceClosedAtTime,
                    message: placeHoursText(context, summary),
                    tone: KezinBannerTone.warning,
                  ),
                if (description != null && description.isNotEmpty)
                  _Body(description),
                PlaceFacts(place: place),
                if (point != null || howToGet != null)
                  KezinSectionHeader(title: l10n.eventPlaceHowToGet),
                if (point != null)
                  KezinPlaceRoute(
                    routeLabel: l10n.eventPageRoute,
                    onRoute: () => unawaited(openRoute(point)),
                  ),
                if (howToGet != null) _Body(howToGet),
                if (tips != null) ...[
                  KezinSectionHeader(title: l10n.eventPlaceTips),
                  _Body(tips),
                ],
              ],
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// The name, the address, the hours of the event date when the event has
/// one, and the number of upcoming meetups.
class _Heading extends StatelessWidget {
  const _Heading({required this.summary});

  final PlaceSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final brand = context.kezinBrand.brand;
    final district = summary.district;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        Semantics(
          header: true,
          child: Text(
            summary.name,
            style: text.headlineMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
        _IconLine(
          icon: KezinIcons.mapPin,
          text: [
            if (district != null && district.isNotEmpty) district,
            summary.addressText,
          ].join(' · '),
          style: text.bodyMedium,
          color: scheme.onSurfaceVariant,
        ),
        if (summary.hours != null && !summary.isClosedForEvent)
          _IconLine(
            icon: KezinIcons.clock,
            text: placeHoursText(context, summary),
            style: text.bodyMedium,
            color: scheme.onSurfaceVariant,
          ),
        _IconLine(
          icon: KezinIcons.plansOutline,
          text: context.l10n.eventPlaceUpcoming(summary.upcomingEvents),
          style: text.labelLarge,
          color: brand,
        ),
      ],
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.style,
    required this.color,
  });

  final KezinIcons icon;
  final String text;
  final TextStyle? style;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: KezinSpacing.spacing8,
    children: [
      KezinIcon(icon, size: KezinSize.settingsLeadingIcon, color: color),
      Expanded(
        child: Text(text, style: style?.copyWith(color: color)),
      ),
    ],
  );
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.kezinText.bodyMedium?.copyWith(
      color: context.kezinColors.onSurface,
    ),
  );
}
