// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_events/src/common/config/di/client_events_brand_module.dart'
    as _i533;
import 'package:client_events/src/common/invitation_reports/data/api/kezin_invitation_spam_report_api.dart'
    as _i139;
import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart'
    as _i769;
import 'package:client_events/src/common/invitations/data/datasources/invitation_remote_data_source.dart'
    as _i689;
import 'package:client_events/src/common/invitations/data/di/invitation_api_module.dart'
    as _i990;
import 'package:client_events/src/common/invitations/data/repositories/invitation_repository_impl.dart'
    as _i467;
import 'package:client_events/src/common/invitations/data/services/share_plus_system_share.dart'
    as _i307;
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart'
    as _i683;
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart'
    as _i221;
import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart'
    as _i540;
import 'package:client_events/src/features/event_editor/data/api/event_author/kezin_event_author_api.dart'
    as _i1046;
import 'package:client_events/src/features/event_editor/data/api/event_cancel/kezin_event_cancel_api.dart'
    as _i507;
import 'package:client_events/src/features/event_editor/data/api/event_edit/kezin_event_edit_api.dart'
    as _i159;
import 'package:client_events/src/features/event_editor/data/api/event_media/kezin_event_media_api.dart'
    as _i485;
import 'package:client_events/src/features/event_editor/data/api/event_places/kezin_event_places_api.dart'
    as _i535;
import 'package:client_events/src/features/event_editor/data/api/event_publish/kezin_event_publish_api.dart'
    as _i209;
import 'package:client_events/src/features/event_editor/data/datasources/event_author_remote_data_source.dart'
    as _i879;
import 'package:client_events/src/features/event_editor/data/datasources/event_cancel_remote_data_source.dart'
    as _i1073;
import 'package:client_events/src/features/event_editor/data/datasources/event_edit_remote_data_source.dart'
    as _i310;
import 'package:client_events/src/features/event_editor/data/datasources/event_photo_remote_data_source.dart'
    as _i932;
import 'package:client_events/src/features/event_editor/data/datasources/event_place_remote_data_source.dart'
    as _i740;
import 'package:client_events/src/features/event_editor/data/datasources/event_publish_remote_data_source.dart'
    as _i905;
import 'package:client_events/src/features/event_editor/data/di/event_author_api_module.dart'
    as _i122;
import 'package:client_events/src/features/event_editor/data/di/event_cancel_api_module.dart'
    as _i39;
import 'package:client_events/src/features/event_editor/data/di/event_edit_api_module.dart'
    as _i327;
import 'package:client_events/src/features/event_editor/data/di/event_media_api_module.dart'
    as _i581;
import 'package:client_events/src/features/event_editor/data/di/event_place_api_module.dart'
    as _i429;
import 'package:client_events/src/features/event_editor/data/di/event_publish_api_module.dart'
    as _i936;
import 'package:client_events/src/features/event_editor/data/repositories/event_author_repository_impl.dart'
    as _i521;
import 'package:client_events/src/features/event_editor/data/repositories/event_cancel_repository_impl.dart'
    as _i781;
import 'package:client_events/src/features/event_editor/data/repositories/event_edit_repository_impl.dart'
    as _i902;
import 'package:client_events/src/features/event_editor/data/repositories/event_photo_repository_impl.dart'
    as _i226;
import 'package:client_events/src/features/event_editor/data/repositories/event_place_repository_impl.dart'
    as _i17;
import 'package:client_events/src/features/event_editor/data/repositories/event_publish_repository_impl.dart'
    as _i518;
import 'package:client_events/src/features/event_editor/data/repositories/local_event_draft_repository.dart'
    as _i514;
import 'package:client_events/src/features/event_editor/data/repositories/local_photo_access_prompt_repository.dart'
    as _i60;
import 'package:client_events/src/features/event_editor/data/repositories/my_event_drafts_source_impl.dart'
    as _i536;
import 'package:client_events/src/features/event_editor/data/services/image_picker_event_photo_picker.dart'
    as _i733;
import 'package:client_events/src/features/event_editor/domain/repositories/event_author_repository.dart'
    as _i558;
import 'package:client_events/src/features/event_editor/domain/repositories/event_cancel_repository.dart'
    as _i96;
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart'
    as _i309;
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart'
    as _i120;
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart'
    as _i346;
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_repository.dart'
    as _i788;
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart'
    as _i789;
import 'package:client_events/src/features/event_editor/domain/repositories/event_publish_repository.dart'
    as _i404;
import 'package:client_events/src/features/event_editor/domain/repositories/photo_access_prompt_repository.dart'
    as _i198;
import 'package:client_events/src/features/event_editor/domain/usecases/apply_event_schedule_change_use_case.dart'
    as _i376;
import 'package:client_events/src/features/event_editor/domain/usecases/cancel_event_use_case.dart'
    as _i951;
import 'package:client_events/src/features/event_editor/domain/usecases/change_event_draft_use_case.dart'
    as _i608;
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_editor_connection_use_case.dart'
    as _i595;
import 'package:client_events/src/features/event_editor/domain/usecases/check_event_save_use_case.dart'
    as _i468;
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart'
    as _i1033;
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_categories_use_case.dart'
    as _i369;
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart'
    as _i176;
import 'package:client_events/src/features/event_editor/domain/usecases/list_place_events_use_case.dart'
    as _i995;
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart'
    as _i9;
import 'package:client_events/src/features/event_editor/domain/usecases/pick_event_photos_use_case.dart'
    as _i1008;
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart'
    as _i175;
import 'package:client_events/src/features/event_editor/domain/usecases/restart_event_draft_use_case.dart'
    as _i40;
import 'package:client_events/src/features/event_editor/domain/usecases/search_event_addresses_use_case.dart'
    as _i450;
import 'package:client_events/src/features/event_editor/domain/usecases/set_place_event_saved_use_case.dart'
    as _i792;
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_use_case.dart'
    as _i240;
import 'package:client_events/src/features/event_editor/domain/usecases/upload_event_photo_use_case.dart'
    as _i475;
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart'
    as _i1020;
import 'package:client_events/src/features/event_editor/presentation/blocs/event_cancel/event_cancel_bloc.dart'
    as _i584;
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart'
    as _i367;
import 'package:client_events/src/features/event_editor/presentation/blocs/event_schedule/event_schedule_bloc.dart'
    as _i370;
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart'
    as _i515;
import 'package:client_events/src/features/event_editor/presentation/blocs/place_events/place_events_bloc.dart'
    as _i386;
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart'
    as _i639;
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart'
    as _i752;
import 'package:client_events/src/features/event_organizer/data/api/event_requests/kezin_event_requests_api.dart'
    as _i427;
import 'package:client_events/src/features/event_organizer/data/datasources/event_roster_remote_data_source.dart'
    as _i863;
import 'package:client_events/src/features/event_organizer/data/datasources/join_request_remote_data_source.dart'
    as _i940;
import 'package:client_events/src/features/event_organizer/data/di/event_requests_api_module.dart'
    as _i279;
import 'package:client_events/src/features/event_organizer/data/repositories/event_roster_repository_impl.dart'
    as _i950;
import 'package:client_events/src/features/event_organizer/data/repositories/join_request_repository_impl.dart'
    as _i19;
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart'
    as _i117;
import 'package:client_events/src/features/event_organizer/domain/repositories/join_request_repository.dart'
    as _i380;
import 'package:client_events/src/features/event_organizer/domain/usecases/decide_join_request_use_case.dart'
    as _i674;
import 'package:client_events/src/features/event_organizer/domain/usecases/list_join_requests_use_case.dart'
    as _i517;
import 'package:client_events/src/features/event_organizer/domain/usecases/load_roster_use_case.dart'
    as _i988;
import 'package:client_events/src/features/event_organizer/domain/usecases/load_waitlist_use_case.dart'
    as _i736;
import 'package:client_events/src/features/event_organizer/domain/usecases/promote_waitlist_entry_use_case.dart'
    as _i1030;
import 'package:client_events/src/features/event_organizer/domain/usecases/release_unconfirmed_use_case.dart'
    as _i502;
import 'package:client_events/src/features/event_organizer/presentation/blocs/join_requests/join_requests_bloc.dart'
    as _i568;
import 'package:client_events/src/features/event_organizer/presentation/blocs/roster/roster_bloc.dart'
    as _i415;
import 'package:client_events/src/features/event_organizer/presentation/blocs/waitlist/waitlist_bloc.dart'
    as _i734;
import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart'
    as _i283;
import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart'
    as _i285;
import 'package:client_events/src/features/event_page/data/datasources/participation_remote_data_source.dart'
    as _i435;
import 'package:client_events/src/features/event_page/data/di/event_page_api_module.dart'
    as _i989;
import 'package:client_events/src/features/event_page/data/di/participation_api_module.dart'
    as _i991;
import 'package:client_events/src/features/event_page/data/repositories/event_members_repository_impl.dart'
    as _i31;
import 'package:client_events/src/features/event_page/data/repositories/event_page_repository_impl.dart'
    as _i925;
import 'package:client_events/src/features/event_page/data/repositories/event_save_repository_impl.dart'
    as _i833;
import 'package:client_events/src/features/event_page/data/repositories/participation_repository_impl.dart'
    as _i89;
import 'package:client_events/src/features/event_page/data/services/add_2_calendar_device_calendar.dart'
    as _i782;
import 'package:client_events/src/features/event_page/domain/repositories/device_calendar.dart'
    as _i529;
import 'package:client_events/src/features/event_page/domain/repositories/event_members_repository.dart'
    as _i71;
import 'package:client_events/src/features/event_page/domain/repositories/event_page_repository.dart'
    as _i446;
import 'package:client_events/src/features/event_page/domain/repositories/event_save_repository.dart'
    as _i954;
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart'
    as _i882;
import 'package:client_events/src/features/event_page/domain/services/use_case_attendance_confirmer.dart'
    as _i92;
import 'package:client_events/src/features/event_page/domain/services/use_case_event_saver.dart'
    as _i693;
import 'package:client_events/src/features/event_page/domain/services/use_case_join_request_canceller.dart'
    as _i985;
import 'package:client_events/src/features/event_page/domain/usecases/add_event_to_calendar_use_case.dart'
    as _i232;
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart'
    as _i653;
import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart'
    as _i326;
import 'package:client_events/src/features/event_page/domain/usecases/decline_invitation_use_case.dart'
    as _i434;
import 'package:client_events/src/features/event_page/domain/usecases/get_attendance_count_use_case.dart'
    as _i849;
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart'
    as _i748;
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart'
    as _i59;
import 'package:client_events/src/features/event_page/domain/usecases/get_received_invitation_use_case.dart'
    as _i347;
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart'
    as _i189;
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart'
    as _i168;
import 'package:client_events/src/features/event_page/domain/usecases/leave_event_use_case.dart'
    as _i997;
import 'package:client_events/src/features/event_page/domain/usecases/leave_waitlist_use_case.dart'
    as _i230;
import 'package:client_events/src/features/event_page/domain/usecases/list_event_members_use_case.dart'
    as _i11;
import 'package:client_events/src/features/event_page/domain/usecases/report_invitation_spam_use_case.dart'
    as _i813;
import 'package:client_events/src/features/event_page/domain/usecases/set_event_saved_use_case.dart'
    as _i1005;
import 'package:client_events/src/features/event_page/domain/usecases/share_event_use_case.dart'
    as _i591;
import 'package:client_events/src/features/event_page/presentation/blocs/attendance_count/attendance_count_bloc.dart'
    as _i935;
import 'package:client_events/src/features/event_page/presentation/blocs/event_calendar/event_calendar_bloc.dart'
    as _i254;
import 'package:client_events/src/features/event_page/presentation/blocs/event_members/event_members_bloc.dart'
    as _i644;
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart'
    as _i296;
import 'package:client_events/src/features/event_page/presentation/blocs/event_save/event_save_bloc.dart'
    as _i1019;
import 'package:client_events/src/features/event_page/presentation/blocs/event_share/event_share_bloc.dart'
    as _i692;
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart'
    as _i46;
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart'
    as _i264;
import 'package:client_events/src/features/sharing/domain/usecases/create_private_link_use_case.dart'
    as _i471;
import 'package:client_events/src/features/sharing/domain/usecases/get_invitation_quota_use_case.dart'
    as _i140;
import 'package:client_events/src/features/sharing/domain/usecases/get_private_link_use_case.dart'
    as _i688;
import 'package:client_events/src/features/sharing/domain/usecases/preview_private_link_use_case.dart'
    as _i1047;
import 'package:client_events/src/features/sharing/domain/usecases/redeem_private_link_use_case.dart'
    as _i579;
import 'package:client_events/src/features/sharing/domain/usecases/regenerate_private_link_use_case.dart'
    as _i638;
import 'package:client_events/src/features/sharing/domain/usecases/revoke_private_link_use_case.dart'
    as _i635;
import 'package:client_events/src/features/sharing/domain/usecases/search_invitation_candidates_use_case.dart'
    as _i1072;
import 'package:client_events/src/features/sharing/domain/usecases/send_invitations_use_case.dart'
    as _i374;
import 'package:client_events/src/features/sharing/domain/usecases/update_private_link_use_case.dart'
    as _i864;
import 'package:client_events/src/features/sharing/presentation/blocs/invite_users/invite_users_bloc.dart'
    as _i267;
import 'package:client_events/src/features/sharing/presentation/blocs/private_invite/private_invite_bloc.dart'
    as _i806;
import 'package:client_events/src/features/sharing/presentation/blocs/private_link/private_link_bloc.dart'
    as _i684;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientEventsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final clientEventsBrandModule = _$ClientEventsBrandModule();
    final invitationApiModule = _$InvitationApiModule();
    final eventAuthorApiModule = _$EventAuthorApiModule();
    final eventCancelApiModule = _$EventCancelApiModule();
    final eventEditApiModule = _$EventEditApiModule();
    final eventMediaApiModule = _$EventMediaApiModule();
    final eventPlaceApiModule = _$EventPlaceApiModule();
    final eventPublishApiModule = _$EventPublishApiModule();
    final eventRequestsApiModule = _$EventRequestsApiModule();
    final eventPageApiModule = _$EventPageApiModule();
    final participationApiModule = _$ParticipationApiModule();
    gh.lazySingleton<_i376.ApplyEventScheduleChangeUseCase>(
      () => _i376.ApplyEventScheduleChangeUseCase(),
    );
    gh.lazySingleton<_i468.CheckEventSaveUseCase>(
      () => _i468.CheckEventSaveUseCase(),
    );
    gh.factory<String>(
      () => clientEventsBrandModule.publicWebUrl,
      instanceName: 'publicWebUrl',
    );
    gh.lazySingleton<_i595.CheckEventEditorConnectionUseCase>(
      () => _i595.CheckEventEditorConnectionUseCase(
        gh<_i811.CatalogRepository>(),
      ),
    );
    gh.lazySingleton<_i369.ListEventCategoriesUseCase>(
      () => _i369.ListEventCategoriesUseCase(gh<_i811.CatalogRepository>()),
    );
    gh.singleton<_i221.SystemShare>(() => const _i307.SharePlusSystemShare());
    gh.singleton<_i198.PhotoAccessPromptRepository>(
      () => _i60.LocalPhotoAccessPromptRepository(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i346.EventPhotoPicker>(
      () => const _i733.ImagePickerEventPhotoPicker(),
    );
    gh.lazySingleton<_i769.KezinInvitationsApi>(
      () => invitationApiModule.invitationsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i139.KezinInvitationSpamReportApi>(
      () => invitationApiModule.invitationSpamReportApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i1046.KezinEventAuthorApi>(
      () => eventAuthorApiModule.eventAuthorApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i507.KezinEventCancelApi>(
      () => eventCancelApiModule.eventCancelApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i159.KezinEventEditApi>(
      () => eventEditApiModule.eventEditApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i485.KezinEventMediaApi>(
      () => eventMediaApiModule.eventMediaApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i535.KezinEventPlacesApi>(
      () => eventPlaceApiModule.eventPlacesApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i209.KezinEventPublishApi>(
      () => eventPublishApiModule.eventPublishApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i427.KezinEventRequestsApi>(
      () => eventRequestsApiModule.eventRequestsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i283.KezinEventPageApi>(
      () => eventPageApiModule.eventPageApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i540.KezinParticipationApi>(
      () => participationApiModule.participationApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i689.InvitationRemoteDataSource>(
      () => _i689.InvitationRemoteDataSourceImpl(
        gh<_i769.KezinInvitationsApi>(),
        gh<_i139.KezinInvitationSpamReportApi>(),
      ),
    );
    gh.lazySingleton<_i1008.PickEventPhotosUseCase>(
      () => _i1008.PickEventPhotosUseCase(
        gh<_i346.EventPhotoPicker>(),
        gh<_i198.PhotoAccessPromptRepository>(),
      ),
    );
    gh.singleton<_i309.EventDraftRepository>(
      () => _i514.LocalEventDraftRepository(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i435.ParticipationRemoteDataSource>(
      () => _i435.ParticipationRemoteDataSourceImpl(
        gh<_i540.KezinParticipationApi>(),
      ),
    );
    gh.singleton<_i529.DeviceCalendar>(
      () => const _i782.Add2CalendarDeviceCalendar(),
    );
    gh.lazySingleton<_i232.AddEventToCalendarUseCase>(
      () => _i232.AddEventToCalendarUseCase(
        gh<_i529.DeviceCalendar>(),
        gh<String>(instanceName: 'publicWebUrl'),
      ),
    );
    gh.singleton<_i863.EventRosterRemoteDataSource>(
      () => _i863.EventRosterRemoteDataSourceImpl(
        gh<_i427.KezinEventRequestsApi>(),
      ),
    );
    gh.singleton<_i954.EventSaveRepository>(
      () => _i833.EventSaveRepositoryImpl(gh<_i283.KezinEventPageApi>()),
    );
    gh.singleton<_i285.EventPageRemoteDataSource>(
      () => _i285.EventPageRemoteDataSourceImpl(gh<_i283.KezinEventPageApi>()),
    );
    gh.lazySingleton<_i849.GetAttendanceCountUseCase>(
      () => _i849.GetAttendanceCountUseCase(gh<_i811.AttendanceCountReader>()),
    );
    gh.singleton<_i117.EventRosterRepository>(
      () => _i950.EventRosterRepositoryImpl(
        gh<_i863.EventRosterRemoteDataSource>(),
      ),
    );
    gh.factoryParam<_i935.AttendanceCountBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i935.AttendanceCountBloc(
        eventId,
        gh<_i849.GetAttendanceCountUseCase>(),
      ),
    );
    gh.singleton<_i940.JoinRequestRemoteDataSource>(
      () => _i940.JoinRequestRemoteDataSourceImpl(
        gh<_i427.KezinEventRequestsApi>(),
      ),
    );
    gh.singleton<_i683.InvitationRepository>(
      () => _i467.InvitationRepositoryImpl(
        gh<_i689.InvitationRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i608.ChangeEventDraftUseCase>(
      () => _i608.ChangeEventDraftUseCase(gh<_i309.EventDraftRepository>()),
    );
    gh.lazySingleton<_i40.RestartEventDraftUseCase>(
      () => _i40.RestartEventDraftUseCase(gh<_i309.EventDraftRepository>()),
    );
    gh.lazySingleton<_i1005.SetEventSavedUseCase>(
      () => _i1005.SetEventSavedUseCase(gh<_i954.EventSaveRepository>()),
    );
    gh.singleton<_i879.EventAuthorRemoteDataSource>(
      () => _i879.EventAuthorRemoteDataSourceImpl(
        gh<_i1046.KezinEventAuthorApi>(),
      ),
    );
    gh.factory<_i370.EventScheduleBloc>(
      () =>
          _i370.EventScheduleBloc(gh<_i376.ApplyEventScheduleChangeUseCase>()),
    );
    gh.singleton<_i740.EventPlaceRemoteDataSource>(
      () =>
          _i740.EventPlaceRemoteDataSourceImpl(gh<_i535.KezinEventPlacesApi>()),
    );
    gh.singleton<_i310.EventEditRemoteDataSource>(
      () => _i310.EventEditRemoteDataSourceImpl(gh<_i159.KezinEventEditApi>()),
    );
    gh.singleton<_i120.EventEditRepository>(
      () =>
          _i902.EventEditRepositoryImpl(gh<_i310.EventEditRemoteDataSource>()),
    );
    gh.lazySingleton<_i434.DeclineInvitationUseCase>(
      () => _i434.DeclineInvitationUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i347.GetReceivedInvitationUseCase>(
      () =>
          _i347.GetReceivedInvitationUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i813.ReportInvitationSpamUseCase>(
      () => _i813.ReportInvitationSpamUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i471.CreatePrivateLinkUseCase>(
      () => _i471.CreatePrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i140.GetInvitationQuotaUseCase>(
      () => _i140.GetInvitationQuotaUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i688.GetPrivateLinkUseCase>(
      () => _i688.GetPrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i1047.PreviewPrivateLinkUseCase>(
      () => _i1047.PreviewPrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i579.RedeemPrivateLinkUseCase>(
      () => _i579.RedeemPrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i638.RegeneratePrivateLinkUseCase>(
      () =>
          _i638.RegeneratePrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i635.RevokePrivateLinkUseCase>(
      () => _i635.RevokePrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i1072.SearchInvitationCandidatesUseCase>(
      () => _i1072.SearchInvitationCandidatesUseCase(
        gh<_i683.InvitationRepository>(),
      ),
    );
    gh.lazySingleton<_i374.SendInvitationsUseCase>(
      () => _i374.SendInvitationsUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.lazySingleton<_i864.UpdatePrivateLinkUseCase>(
      () => _i864.UpdatePrivateLinkUseCase(gh<_i683.InvitationRepository>()),
    );
    gh.singleton<_i1073.EventCancelRemoteDataSource>(
      () => _i1073.EventCancelRemoteDataSourceImpl(
        gh<_i507.KezinEventCancelApi>(),
      ),
    );
    gh.singleton<_i380.JoinRequestRepository>(
      () => _i19.JoinRequestRepositoryImpl(
        gh<_i940.JoinRequestRemoteDataSource>(),
      ),
    );
    gh.singleton<_i96.EventCancelRepository>(
      () => _i781.EventCancelRepositoryImpl(
        gh<_i1073.EventCancelRemoteDataSource>(),
      ),
    );
    gh.singleton<_i71.EventMembersRepository>(
      () => _i31.EventMembersRepositoryImpl(gh<_i540.KezinParticipationApi>()),
    );
    gh.factory<_i254.EventCalendarBloc>(
      () => _i254.EventCalendarBloc(gh<_i232.AddEventToCalendarUseCase>()),
    );
    gh.singleton<_i932.EventPhotoRemoteDataSource>(
      () =>
          _i932.EventPhotoRemoteDataSourceImpl(gh<_i485.KezinEventMediaApi>()),
    );
    gh.lazySingleton<_i240.UpdateEventUseCase>(
      () => _i240.UpdateEventUseCase(gh<_i120.EventEditRepository>()),
    );
    gh.singleton<_i882.ParticipationRepository>(
      () => _i89.ParticipationRepositoryImpl(
        gh<_i435.ParticipationRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i988.LoadRosterUseCase>(
      () => _i988.LoadRosterUseCase(gh<_i117.EventRosterRepository>()),
    );
    gh.lazySingleton<_i736.LoadWaitlistUseCase>(
      () => _i736.LoadWaitlistUseCase(gh<_i117.EventRosterRepository>()),
    );
    gh.lazySingleton<_i1030.PromoteWaitlistEntryUseCase>(
      () =>
          _i1030.PromoteWaitlistEntryUseCase(gh<_i117.EventRosterRepository>()),
    );
    gh.lazySingleton<_i502.ReleaseUnconfirmedUseCase>(
      () => _i502.ReleaseUnconfirmedUseCase(gh<_i117.EventRosterRepository>()),
    );
    gh.singleton<_i905.EventPublishRemoteDataSource>(
      () => _i905.EventPublishRemoteDataSourceImpl(
        gh<_i209.KezinEventPublishApi>(),
      ),
    );
    gh.factoryParam<_i734.WaitlistBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i734.WaitlistBloc(
        eventId,
        gh<_i736.LoadWaitlistUseCase>(),
        gh<_i1030.PromoteWaitlistEntryUseCase>(),
      ),
    );
    gh.singleton<_i811.MyEventDraftsSource>(
      () => _i536.MyEventDraftsSourceImpl(gh<_i309.EventDraftRepository>()),
    );
    gh.lazySingleton<_i653.CancelJoinRequestUseCase>(
      () => _i653.CancelJoinRequestUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i326.ConfirmAttendanceUseCase>(
      () => _i326.ConfirmAttendanceUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i59.GetMyParticipationUseCase>(
      () => _i59.GetMyParticipationUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i189.JoinEventUseCase>(
      () => _i189.JoinEventUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i168.JoinWaitlistUseCase>(
      () => _i168.JoinWaitlistUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i997.LeaveEventUseCase>(
      () => _i997.LeaveEventUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i230.LeaveWaitlistUseCase>(
      () => _i230.LeaveWaitlistUseCase(gh<_i882.ParticipationRepository>()),
    );
    gh.lazySingleton<_i811.AttendanceConfirmer>(
      () =>
          _i92.UseCaseAttendanceConfirmer(gh<_i326.ConfirmAttendanceUseCase>()),
    );
    gh.lazySingleton<_i674.DecideJoinRequestUseCase>(
      () => _i674.DecideJoinRequestUseCase(gh<_i380.JoinRequestRepository>()),
    );
    gh.lazySingleton<_i517.ListJoinRequestsUseCase>(
      () => _i517.ListJoinRequestsUseCase(gh<_i380.JoinRequestRepository>()),
    );
    gh.lazySingleton<_i951.CancelEventUseCase>(
      () => _i951.CancelEventUseCase(gh<_i96.EventCancelRepository>()),
    );
    gh.factoryParam<_i1019.EventSaveBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i1019.EventSaveBloc(
        eventId,
        gh<_i1005.SetEventSavedUseCase>(),
      ),
    );
    gh.lazySingleton<_i811.EventSaver>(
      () => _i693.UseCaseEventSaver(gh<_i1005.SetEventSavedUseCase>()),
    );
    gh.factoryParam<_i684.PrivateLinkBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i684.PrivateLinkBloc(
        eventId,
        gh<_i688.GetPrivateLinkUseCase>(),
        gh<_i471.CreatePrivateLinkUseCase>(),
        gh<_i864.UpdatePrivateLinkUseCase>(),
        gh<_i638.RegeneratePrivateLinkUseCase>(),
        gh<_i635.RevokePrivateLinkUseCase>(),
      ),
    );
    gh.singleton<_i446.EventPageRepository>(
      () =>
          _i925.EventPageRepositoryImpl(gh<_i285.EventPageRemoteDataSource>()),
    );
    gh.singleton<_i404.EventPublishRepository>(
      () => _i518.EventPublishRepositoryImpl(
        gh<_i905.EventPublishRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i591.ShareEventUseCase>(
      () => _i591.ShareEventUseCase(
        gh<_i683.InvitationRepository>(),
        gh<_i221.SystemShare>(),
        gh<String>(instanceName: 'publicWebUrl'),
      ),
    );
    gh.lazySingleton<_i175.PublishEventUseCase>(
      () => _i175.PublishEventUseCase(
        gh<_i811.BeforeFirstJoinGate>(),
        gh<_i811.CatalogRepository>(),
        gh<_i404.EventPublishRepository>(),
        gh<_i309.EventDraftRepository>(),
      ),
    );
    gh.singleton<_i789.EventPlaceRepository>(
      () =>
          _i17.EventPlaceRepositoryImpl(gh<_i740.EventPlaceRemoteDataSource>()),
    );
    gh.factoryParam<_i46.ParticipationBloc, String, _i811.BeforeFirstJoinGate>(
      (
        eventId,
        gate,
      ) => _i46.ParticipationBloc(
        eventId,
        gate,
        gh<_i59.GetMyParticipationUseCase>(),
        gh<_i189.JoinEventUseCase>(),
        gh<_i168.JoinWaitlistUseCase>(),
        gh<_i653.CancelJoinRequestUseCase>(),
        gh<_i230.LeaveWaitlistUseCase>(),
        gh<_i997.LeaveEventUseCase>(),
        gh<_i326.ConfirmAttendanceUseCase>(),
      ),
    );
    gh.lazySingleton<_i11.ListEventMembersUseCase>(
      () => _i11.ListEventMembersUseCase(gh<_i71.EventMembersRepository>()),
    );
    gh.singleton<_i558.EventAuthorRepository>(
      () => _i521.EventAuthorRepositoryImpl(
        gh<_i879.EventAuthorRemoteDataSource>(),
      ),
    );
    gh.factoryParam<_i264.ReceivedInvitationBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i264.ReceivedInvitationBloc(
        eventId,
        gh<_i347.GetReceivedInvitationUseCase>(),
        gh<_i434.DeclineInvitationUseCase>(),
        gh<_i813.ReportInvitationSpamUseCase>(),
      ),
    );
    gh.factoryParam<_i806.PrivateInviteBloc, String, dynamic>(
      (
        token,
        _,
      ) => _i806.PrivateInviteBloc(
        token,
        gh<_i1047.PreviewPrivateLinkUseCase>(),
        gh<_i579.RedeemPrivateLinkUseCase>(),
      ),
    );
    gh.factoryParam<_i267.InviteUsersBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i267.InviteUsersBloc(
        eventId,
        gh<_i140.GetInvitationQuotaUseCase>(),
        gh<_i1072.SearchInvitationCandidatesUseCase>(),
        gh<_i374.SendInvitationsUseCase>(),
      ),
    );
    gh.lazySingleton<_i811.JoinRequestCanceller>(
      () => _i985.UseCaseJoinRequestCanceller(
        gh<_i653.CancelJoinRequestUseCase>(),
      ),
    );
    gh.lazySingleton<_i792.SetPlaceEventSavedUseCase>(
      () => _i792.SetPlaceEventSavedUseCase(gh<_i811.EventSaver>()),
    );
    gh.factoryParam<_i692.EventShareBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i692.EventShareBloc(
        eventId,
        gh<_i591.ShareEventUseCase>(),
      ),
    );
    gh.singleton<_i788.EventPhotoRepository>(
      () => _i226.EventPhotoRepositoryImpl(
        gh<_i932.EventPhotoRemoteDataSource>(),
      ),
    );
    gh.factoryParam<_i415.RosterBloc, String, DateTime?>(
      (
        eventId,
        startAt,
      ) => _i415.RosterBloc(
        eventId,
        startAt,
        gh<_i988.LoadRosterUseCase>(),
        gh<_i502.ReleaseUnconfirmedUseCase>(),
      ),
    );
    gh.factoryParam<_i584.EventCancelBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i584.EventCancelBloc(
        eventId,
        gh<_i951.CancelEventUseCase>(),
      ),
    );
    gh.lazySingleton<_i748.GetEventPageUseCase>(
      () => _i748.GetEventPageUseCase(gh<_i446.EventPageRepository>()),
    );
    gh.factoryParam<_i644.EventMembersBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i644.EventMembersBloc(
        eventId,
        gh<_i11.ListEventMembersUseCase>(),
      ),
    );
    gh.factoryParam<_i568.JoinRequestsBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i568.JoinRequestsBloc(
        eventId,
        gh<_i517.ListJoinRequestsUseCase>(),
        gh<_i674.DecideJoinRequestUseCase>(),
      ),
    );
    gh.lazySingleton<_i1033.GetEventPlaceUseCase>(
      () => _i1033.GetEventPlaceUseCase(gh<_i789.EventPlaceRepository>()),
    );
    gh.lazySingleton<_i176.ListEventPlacesUseCase>(
      () => _i176.ListEventPlacesUseCase(gh<_i789.EventPlaceRepository>()),
    );
    gh.lazySingleton<_i995.ListPlaceEventsUseCase>(
      () => _i995.ListPlaceEventsUseCase(gh<_i789.EventPlaceRepository>()),
    );
    gh.lazySingleton<_i450.SearchEventAddressesUseCase>(
      () => _i450.SearchEventAddressesUseCase(gh<_i789.EventPlaceRepository>()),
    );
    gh.lazySingleton<_i9.OpenEventEditorUseCase>(
      () => _i9.OpenEventEditorUseCase(
        gh<_i309.EventDraftRepository>(),
        gh<_i811.CatalogRepository>(),
        gh<_i789.EventPlaceRepository>(),
        gh<_i120.EventEditRepository>(),
        gh<_i558.EventAuthorRepository>(),
      ),
    );
    gh.factoryParam<_i752.PlaceListBloc, _i176.ListEventPlacesParams, dynamic>(
      (
        params,
        _,
      ) => _i752.PlaceListBloc(
        params,
        gh<_i176.ListEventPlacesUseCase>(),
        gh<_i369.ListEventCategoriesUseCase>(),
      ),
    );
    gh.lazySingleton<_i475.UploadEventPhotoUseCase>(
      () => _i475.UploadEventPhotoUseCase(gh<_i788.EventPhotoRepository>()),
    );
    gh.factoryParam<_i367.EventEditorBloc, String, String?>(
      (
        ownerId,
        editEventId,
      ) => _i367.EventEditorBloc(
        ownerId,
        editEventId,
        gh<_i9.OpenEventEditorUseCase>(),
        gh<_i608.ChangeEventDraftUseCase>(),
        gh<_i40.RestartEventDraftUseCase>(),
        gh<_i1008.PickEventPhotosUseCase>(),
        gh<_i475.UploadEventPhotoUseCase>(),
        gh<_i175.PublishEventUseCase>(),
        gh<_i468.CheckEventSaveUseCase>(),
        gh<_i240.UpdateEventUseCase>(),
        gh<_i595.CheckEventEditorConnectionUseCase>(),
        gh<_i369.ListEventCategoriesUseCase>(),
      ),
    );
    gh.factory<_i1020.AddressSearchBloc>(
      () => _i1020.AddressSearchBloc(gh<_i450.SearchEventAddressesUseCase>()),
    );
    gh.factoryParam<_i296.EventPageBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i296.EventPageBloc(
        eventId,
        gh<_i748.GetEventPageUseCase>(),
      ),
    );
    gh.factoryParam<_i515.PlaceDetailBloc, _i1033.GetEventPlaceParams, dynamic>(
      (
        params,
        _,
      ) => _i515.PlaceDetailBloc(
        params,
        gh<_i1033.GetEventPlaceUseCase>(),
      ),
    );
    gh.factory<_i639.PlaceHoursBloc>(
      () => _i639.PlaceHoursBloc(gh<_i1033.GetEventPlaceUseCase>()),
    );
    gh.factoryParam<_i386.PlaceEventsBloc, String, dynamic>(
      (
        placeId,
        _,
      ) => _i386.PlaceEventsBloc(
        placeId,
        gh<_i995.ListPlaceEventsUseCase>(),
        gh<_i792.SetPlaceEventSavedUseCase>(),
      ),
    );
  }
}

class _$ClientEventsBrandModule extends _i533.ClientEventsBrandModule {}

class _$InvitationApiModule extends _i990.InvitationApiModule {}

class _$EventAuthorApiModule extends _i122.EventAuthorApiModule {}

class _$EventCancelApiModule extends _i39.EventCancelApiModule {}

class _$EventEditApiModule extends _i327.EventEditApiModule {}

class _$EventMediaApiModule extends _i581.EventMediaApiModule {}

class _$EventPlaceApiModule extends _i429.EventPlaceApiModule {}

class _$EventPublishApiModule extends _i936.EventPublishApiModule {}

class _$EventRequestsApiModule extends _i279.EventRequestsApiModule {}

class _$EventPageApiModule extends _i989.EventPageApiModule {}

class _$ParticipationApiModule extends _i991.ParticipationApiModule {}
