import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/domain_models.dart';
import '../network/api_client.dart';
import 'firebase_auth_service.dart';
import 'image_upload_service.dart';
import 'token_storage_service.dart';

final tokenStorageProvider =
    Provider<TokenStorageService>((ref) => TokenStorageService());
final firebaseAuthServiceProvider =
    Provider<FirebaseAuthService>((ref) => FirebaseAuthService());
final imageUploadServiceProvider =
    Provider<ImageUploadService>((ref) => ImageUploadService());

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._storage) : super(ThemeMode.light) {
    _load();
  }

  final TokenStorageService _storage;

  Future<void> _load() async {
    try {
      final saved = await _storage.readThemeMode();
      if (saved == 'dark') {
        state = ThemeMode.dark;
      } else if (saved == 'light') {
        state = ThemeMode.light;
      }
    } catch (_) {}
  }

  Future<void> setDarkMode(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    try {
      await _storage.saveThemeMode(isDark ? 'dark' : 'light');
    } catch (_) {}
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.read(tokenStorageProvider));
});

class ActiveZoneState {
  const ActiveZoneState({this.province, this.municipality});

  final LocationItem? province;
  final LocationItem? municipality;

  bool get isConfigured => province != null && municipality != null;

  String get label {
    if (municipality != null && province != null) {
      return '${municipality!.name}, ${province!.name}';
    }
    if (province != null) return '${province!.name}, Angola';
    return 'Angola';
  }
}

class ActiveZoneNotifier extends StateNotifier<ActiveZoneState> {
  ActiveZoneNotifier(this._storage) : super(const ActiveZoneState()) {
    _load();
  }

  final TokenStorageService _storage;

  Future<void> _load() async {
    try {
      final raw = await _storage.readActiveZoneJson();
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      state = ActiveZoneState(
        province: map['province'] is Map<String, dynamic>
            ? LocationItem.fromJson(map['province'] as Map<String, dynamic>)
            : null,
        municipality: map['municipality'] is Map<String, dynamic>
            ? LocationItem.fromJson(map['municipality'] as Map<String, dynamic>)
            : null,
      );
    } catch (_) {}
  }

  Future<void> setZone({
    required LocationItem province,
    required LocationItem municipality,
  }) async {
    state = ActiveZoneState(province: province, municipality: municipality);
    try {
      await _storage.saveActiveZoneJson(jsonEncode({
        'province': {
          'id': province.id,
          'name': province.name,
          if (province.code != null) 'code': province.code,
        },
        'municipality': {
          'id': municipality.id,
          'name': municipality.name,
        },
      }));
    } catch (_) {}
  }
}

final activeZoneProvider =
    StateNotifierProvider<ActiveZoneNotifier, ActiveZoneState>((ref) {
  return ActiveZoneNotifier(ref.read(tokenStorageProvider));
});

class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

class TeamMatchesResult {
  const TeamMatchesResult({
    required this.wins,
    required this.draws,
    required this.losses,
    required this.matches,
    required this.hasMore,
  });

  final int wins;
  final int draws;
  final int losses;
  final List<MatchModel> matches;
  final bool hasMore;
}

enum AuthStatus { unknown, unauthenticated, needsOnboarding, authenticated }

class AuthSessionState {
  const AuthSessionState({
    this.status = AuthStatus.unknown,
    this.userId,
    this.name,
    this.email,
    this.phoneE164,
    this.playerProfile,
    this.managedTeamsCount = 0,
    this.unreadNotificationsCount = 0,
    this.pendingInvitationsCount = 0,
  });

  final AuthStatus status;
  final int? userId;
  final String? name;
  final String? email;
  final String? phoneE164;
  final PlayerProfileModel? playerProfile;
  final int managedTeamsCount;
  final int unreadNotificationsCount;
  final int pendingInvitationsCount;

  String get displayName {
    final pName = playerProfile?.fullName.trim();
    if (pName != null && pName.isNotEmpty) return pName;
    final uName = name?.trim();
    if (uName != null && uName.isNotEmpty) return uName;
    return 'Peladeiro';
  }

  AuthSessionState copyWith({
    AuthStatus? status,
    int? userId,
    String? name,
    String? email,
    String? phoneE164,
    PlayerProfileModel? playerProfile,
    int? managedTeamsCount,
    int? unreadNotificationsCount,
    int? pendingInvitationsCount,
  }) {
    return AuthSessionState(
      status: status ?? this.status,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneE164: phoneE164 ?? this.phoneE164,
      playerProfile: playerProfile ?? this.playerProfile,
      managedTeamsCount: managedTeamsCount ?? this.managedTeamsCount,
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
      pendingInvitationsCount:
          pendingInvitationsCount ?? this.pendingInvitationsCount,
    );
  }
}

class AuthSessionNotifier extends StateNotifier<AuthSessionState> {
  AuthSessionNotifier(this._ref) : super(const AuthSessionState());

  final Ref _ref;

  Future<void> bootstrap() async {
    final token = await _ref.read(tokenStorageProvider).readToken();
    if (token == null || token.isEmpty) {
      state = const AuthSessionState(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      await refreshMe();
    } catch (_) {
      await _ref.read(tokenStorageProvider).clearToken();
      state = const AuthSessionState(status: AuthStatus.unauthenticated);
    }
  }

  Future<AuthStatus> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await _ref.read(apiClientProvider).post(
      '/auth/register',
      data: {
        'email': email.trim(),
        'password': password,
        'platform': Platform.isIOS ? 'ios' : 'android',
      },
    );
    return _applyAuthPayload(res['data'] as Map<String, dynamic>);
  }

  Future<AuthStatus> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await _ref.read(apiClientProvider).post(
      '/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
        'platform': Platform.isIOS ? 'ios' : 'android',
      },
    );
    return _applyAuthPayload(res['data'] as Map<String, dynamic>);
  }

  Future<AuthStatus> exchangeFirebaseToken(String firebaseIdToken) async {
    final api = _ref.read(apiClientProvider);
    final res = await api.post(
      '/auth/firebase',
      data: {
        'firebase_id_token': firebaseIdToken,
        'platform': Platform.isIOS ? 'ios' : 'android',
      },
    );
    return _applyAuthPayload(res['data'] as Map<String, dynamic>);
  }

  Future<AuthStatus> _applyAuthPayload(Map<String, dynamic> data) async {
    final token = data['token']?.toString() ?? '';
    await _ref.read(tokenStorageProvider).saveToken(token);

    final onboardingCompleted = data['onboarding_completed'] == true;
    final user = data['user'] as Map<String, dynamic>;
    final profileJson = user['player_profile'] as Map<String, dynamic>?;

    final nextStatus = onboardingCompleted
        ? AuthStatus.authenticated
        : AuthStatus.needsOnboarding;

    state = AuthSessionState(
      status: nextStatus,
      userId: (user['id'] as num?)?.toInt(),
      name: user['name']?.toString(),
      email: user['email']?.toString(),
      phoneE164: user['phone_e164']?.toString(),
      playerProfile:
          profileJson != null ? PlayerProfileModel.fromJson(profileJson) : null,
      managedTeamsCount: (user['managed_teams_count'] as num?)?.toInt() ?? 0,
    );

    return nextStatus;
  }

  Future<void> refreshMe() async {
    final api = _ref.read(apiClientProvider);
    final res = await api.get('/auth/me');
    final data = res['data'] as Map<String, dynamic>;
    final onboardingCompleted = data['onboarding_completed'] == true;
    final profileJson = data['player_profile'] as Map<String, dynamic>?;

    state = AuthSessionState(
      status: onboardingCompleted
          ? AuthStatus.authenticated
          : AuthStatus.needsOnboarding,
      userId: (data['id'] as num?)?.toInt(),
      name: data['name']?.toString(),
      email: data['email']?.toString(),
      phoneE164: data['phone_e164']?.toString(),
      playerProfile:
          profileJson != null ? PlayerProfileModel.fromJson(profileJson) : null,
      managedTeamsCount: (data['managed_teams_count'] as num?)?.toInt() ?? 0,
      unreadNotificationsCount:
          (data['unread_notifications_count'] as num?)?.toInt() ?? 0,
      pendingInvitationsCount:
          (data['pending_invitations_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> signOut({String? fcmToken}) async {
    try {
      await _ref.read(apiClientProvider).post('/auth/logout', data: {
        if (fcmToken != null) 'fcm_token': fcmToken,
      });
    } catch (_) {}

    await _ref.read(tokenStorageProvider).clearToken();
    try {
      await _ref.read(firebaseAuthServiceProvider).signOut();
    } catch (_) {}

    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }

  Future<void> deleteAccount() async {
    await _ref.read(apiClientProvider).delete('/auth/account');
    await _ref.read(tokenStorageProvider).clearToken();
    try {
      await _ref.read(firebaseAuthServiceProvider).signOut();
    } catch (_) {}
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }

  void markUnauthenticated() {
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }
}

final authSessionProvider =
    StateNotifierProvider<AuthSessionNotifier, AuthSessionState>((ref) {
  return AuthSessionNotifier(ref);
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    tokenStorage: ref.read(tokenStorageProvider),
    onUnauthorized: () =>
        ref.read(authSessionProvider.notifier).markUnauthenticated(),
  );
});

class PeladeirosRepository {
  PeladeirosRepository(this._api);

  final ApiClient _api;

  PaginatedResult<T> _parsePaginated<T>(
    Map<String, dynamic> res,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final meta = (res['meta'] as Map<String, dynamic>?) ?? const {};
    final items = ((res['data'] as List<dynamic>?) ?? const [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
    return PaginatedResult<T>(
      items: items,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }

  Future<List<LocationItem>> getProvinces() async {
    final res = await _api.get('/locations/provinces');
    return (res['data'] as List<dynamic>)
        .map((e) => LocationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LocationItem>> getMunicipalities(int provinceId) async {
    final res =
        await _api.get('/locations/provinces/$provinceId/municipalities');
    return (res['data'] as List<dynamic>)
        .map((e) => LocationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LocationItem>> getAllMunicipalities() async {
    final res = await _api.get('/locations/municipalities');
    return (res['data'] as List<dynamic>)
        .map((e) => LocationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<FieldModel>> getFields({
    int? provinceId,
    int? municipalityId,
    int? teamId,
    bool? official,
    String? query,
  }) async {
    final res = await _api.get('/fields', queryParameters: {
      if (provinceId != null) 'province_id': provinceId,
      if (municipalityId != null) 'municipality_id': municipalityId,
      if (teamId != null) 'team_id': teamId,
      if (official != null) 'official': official ? 1 : 0,
      if (query != null && query.isNotEmpty) 'q': query,
    });
    return (res['data'] as List<dynamic>)
        .map((e) => FieldModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<FieldModel> createField(Map<String, dynamic> payload) async {
    final res = await _api.post('/fields', data: payload);
    return FieldModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getHome({
    int? provinceId,
    int? municipalityId,
  }) =>
      _api.get('/home', queryParameters: {
        if (provinceId != null) 'province_id': provinceId,
        if (municipalityId != null) 'municipality_id': municipalityId,
      });

  Future<PaginatedResult<TeamModel>> discoverTeamsPaged({
    String? query,
    int? provinceId,
    int? municipalityId,
    String? day,
    bool? acceptingPlayers,
    bool? official,
    int page = 1,
  }) async {
    final res = await _api.get('/discovery/teams', queryParameters: {
      'page': page,
      if (query != null && query.isNotEmpty) 'q': query,
      if (provinceId != null) 'province_id': provinceId,
      if (municipalityId != null) 'municipality_id': municipalityId,
      if (day != null && day.isNotEmpty) 'day': day,
      if (acceptingPlayers == true) 'accepting_players': 1,
      if (official != null) 'official': official ? 1 : 0,
    });
    return _parsePaginated(res, TeamModel.fromJson);
  }

  Future<List<TeamModel>> discoverTeams({
    String? query,
    int? provinceId,
    int? municipalityId,
    bool? acceptingPlayers,
  }) async {
    final paged = await discoverTeamsPaged(
      query: query,
      provinceId: provinceId,
      municipalityId: municipalityId,
      acceptingPlayers: acceptingPlayers,
    );
    return paged.items;
  }

  Future<PaginatedResult<MatchModel>> discoverOpportunitiesPaged({
    String? query,
    int? provinceId,
    int? municipalityId,
    int page = 1,
  }) async {
    final res = await _api.get('/discovery/opportunities', queryParameters: {
      'page': page,
      if (query != null && query.isNotEmpty) 'q': query,
      if (provinceId != null) 'province_id': provinceId,
      if (municipalityId != null) 'municipality_id': municipalityId,
    });
    return _parsePaginated(res, MatchModel.fromJson);
  }

  Future<PaginatedResult<PlayerProfileModel>> discoverPlayersPaged({
    String? query,
    int? provinceId,
    int? municipalityId,
    String? position,
    int page = 1,
  }) async {
    final res = await _api.get('/discovery/players', queryParameters: {
      'page': page,
      if (query != null && query.isNotEmpty) 'q': query,
      if (provinceId != null) 'province_id': provinceId,
      if (municipalityId != null) 'municipality_id': municipalityId,
      if (position != null && position.isNotEmpty) 'position': position,
    });
    return _parsePaginated(res, PlayerProfileModel.fromJson);
  }

  Future<PlayerProfileModel> createPlayerProfile(
      Map<String, dynamic> payload) async {
    final res = await _api.post('/profile/player', data: payload);
    return PlayerProfileModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<PlayerProfileModel> updatePlayerProfile(
      Map<String, dynamic> payload) async {
    final res = await _api.patch('/profile/player', data: payload);
    return PlayerProfileModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<PlayerProfileModel> uploadPlayerPhoto(String filePath) async {
    final res = await _api.postMultipart(
      '/profile/player/photo',
      fieldName: 'photo',
      filePath: filePath,
    );
    return PlayerProfileModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<PlayerProfileModel> getPlayer(int userId) async {
    final res = await _api.get('/players/$userId');
    return PlayerProfileModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<TeamModel>> getPlayerTeams(int userId) async {
    final res = await _api.get('/players/$userId/teams');
    return (res['data'] as List<dynamic>)
        .map((e) => TeamModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PaginatedResult<MatchModel>> getPlayerMatches(int userId,
      {int page = 1}) async {
    final res = await _api
        .get('/players/$userId/matches', queryParameters: {'page': page});
    return _parsePaginated(res, MatchModel.fromJson);
  }

  Future<({List<TeamModel> managed, List<TeamModel> member})>
      getMyTeams() async {
    final res = await _api.get('/my-teams');
    final data = res['data'] as Map<String, dynamic>;
    return (
      managed: (data['managed_teams'] as List<dynamic>)
          .map((e) => TeamModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      member: (data['member_teams'] as List<dynamic>)
          .map((e) => TeamModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<TeamModel> createTeam(Map<String, dynamic> payload) async {
    final res = await _api.post('/teams', data: payload);
    return TeamModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<TeamModel> updateTeam(int teamId, Map<String, dynamic> payload) async {
    final res = await _api.patch('/teams/$teamId', data: payload);
    return TeamModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteTeam(int teamId) => _api.delete('/teams/$teamId');

  Future<TeamModel> uploadTeamEmblem(int teamId, String filePath) async {
    final res = await _api.postMultipart(
      '/teams/$teamId/emblem',
      fieldName: 'emblem',
      filePath: filePath,
    );
    return TeamModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<TeamModel> uploadTeamCover(int teamId, String filePath) async {
    final res = await _api.postMultipart(
      '/teams/$teamId/cover',
      fieldName: 'cover',
      filePath: filePath,
    );
    return TeamModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<TeamModel> getTeam(int teamId) async {
    final res = await _api.get('/teams/$teamId');
    return TeamModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> getTeamPlayers(int teamId,
      {String? q}) async {
    final res = await _api.get('/teams/$teamId/players', queryParameters: {
      if (q != null && q.isNotEmpty) 'q': q,
    });
    return (res['data'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<void> updateTeamPlayer(
    int teamId,
    int userId, {
    int? jerseyNumber,
    String? role,
  }) async {
    await _api.patch('/teams/$teamId/players/$userId', data: {
      if (jerseyNumber != null) 'jersey_number': jerseyNumber,
      if (role != null) 'role': role,
    });
  }

  Future<void> removeTeamPlayer(int teamId, int userId) =>
      _api.delete('/teams/$teamId/players/$userId');

  Future<void> leaveTeam(int teamId) => _api.post('/teams/$teamId/leave');

  Future<void> reportTeam(
    int teamId, {
    required String reason,
    String? description,
  }) async {
    await _api.post('/teams/$teamId/report', data: {
      'reason': reason,
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
  }

  Future<TeamMatchesResult> getTeamMatches(int teamId, {int page = 1}) async {
    final res = await _api
        .get('/teams/$teamId/matches', queryParameters: {'page': page});
    final data = (res['data'] as Map<String, dynamic>?) ?? const {};
    final summary = (data['summary'] as Map<String, dynamic>?) ?? const {};
    final meta = (res['meta'] as Map<String, dynamic>?) ?? const {};
    final matches = ((data['matches'] as List<dynamic>?) ?? const [])
        .map((e) => MatchModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final currentPage = (meta['current_page'] as num?)?.toInt() ?? 1;
    final lastPage = (meta['last_page'] as num?)?.toInt() ?? 1;

    return TeamMatchesResult(
      wins: (summary['wins'] as num?)?.toInt() ?? 0,
      draws: (summary['draws'] as num?)?.toInt() ?? 0,
      losses: (summary['losses'] as num?)?.toInt() ?? 0,
      matches: matches,
      hasMore: currentPage < lastPage,
    );
  }

  Future<void> requestToJoinTeam(int teamId) =>
      _api.post('/teams/$teamId/join-requests');

  Future<void> invitePlayer(int teamId, int playerUserId) =>
      _api.post('/teams/$teamId/invitations',
          data: {'player_user_id': playerUserId});

  Future<List<MembershipRequestModel>> getMyMembershipRequests(
      {String? direction}) async {
    final res = await _api.get('/me/membership-requests', queryParameters: {
      if (direction != null) 'direction': direction,
    });
    return (res['data'] as List<dynamic>)
        .map((e) => MembershipRequestModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MembershipRequestModel>> getTeamMembershipRequests(
    int teamId, {
    String? direction,
    String? status,
  }) async {
    final res =
        await _api.get('/teams/$teamId/membership-requests', queryParameters: {
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
    });
    return (res['data'] as List<dynamic>)
        .map((e) => MembershipRequestModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> acceptMembershipRequest(int requestId) =>
      _api.post('/membership-requests/$requestId/accept');

  Future<void> rejectMembershipRequest(int requestId) =>
      _api.post('/membership-requests/$requestId/reject');

  Future<void> cancelMembershipRequest(int requestId) =>
      _api.post('/membership-requests/$requestId/cancel');

  Future<PaginatedResult<MatchModel>> getMatchesPaged({
    String filter = 'all',
    String? status,
    int page = 1,
  }) async {
    final res = await _api.get('/matches', queryParameters: {
      'filter': filter,
      'page': page,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return _parsePaginated(res, MatchModel.fromJson);
  }

  Future<MatchModel> createMatch(Map<String, dynamic> payload) async {
    final res = await _api.post('/matches', data: payload);
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> getMatch(int matchId) async {
    final res = await _api.get('/matches/$matchId');
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> acceptMatch(int matchId) async {
    final res = await _api.post('/matches/$matchId/accept');
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> rejectMatch(int matchId, {String? reason}) async {
    final res = await _api.post('/matches/$matchId/reject', data: {
      if (reason != null) 'reason': reason,
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> cancelMatch(int matchId, {String? reason}) async {
    final res = await _api.post('/matches/$matchId/cancel', data: {
      if (reason != null) 'reason': reason,
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> joinOpenMatch(int matchId) async {
    final res = await _api.post('/matches/$matchId/join');
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> leaveOpenMatch(int matchId) async {
    final res = await _api.deleteWithResponse('/matches/$matchId/join');
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> respondMatchAttendance(int matchId, String status) async {
    final res = await _api.post('/matches/$matchId/attendance', data: {
      'status': status,
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> updateMatchOpenSlots(
    int matchId, {
    required bool isOpen,
    int? limit,
  }) async {
    final res = await _api.patch('/matches/$matchId/open-slots', data: {
      'is_open_for_players': isOpen,
      if (isOpen && limit != null && limit > 0) 'open_slots_limit': limit,
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> rateOpponentTeam(
    int matchId, {
    required int rating,
    String? comment,
  }) async {
    final res = await _api.post('/matches/$matchId/rate-team', data: {
      'rating': rating,
      if (comment != null && comment.trim().isNotEmpty)
        'comment': comment.trim(),
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> submitMatchResult(
    int matchId,
    int hostScore,
    int guestScore, {
    List<Map<String, dynamic>>? goals,
  }) async {
    final res = await _api.post('/matches/$matchId/result', data: {
      'inviting_team_score': hostScore,
      'invited_team_score': guestScore,
      if (goals != null && goals.isNotEmpty) 'goals': goals,
    });
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> confirmMatchResult(int matchId) async {
    final res = await _api.post('/matches/$matchId/result/confirm');
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<MatchModel> contestMatchResult(int matchId, String reason) async {
    final res = await _api
        .post('/matches/$matchId/result/contest', data: {'reason': reason});
    return MatchModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<AppNotificationModel>> getNotifications() async {
    final res = await _api.get('/notifications');
    return (res['data'] as List<dynamic>)
        .map((e) => AppNotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> markNotificationRead(String id) =>
      _api.patch('/notifications/$id/read');

  Future<void> markAllNotificationsRead() =>
      _api.post('/notifications/read-all');

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _api.patch('/auth/password', data: {
      'current_password': currentPassword,
      'password': newPassword,
      'password_confirmation': confirmPassword,
    });
  }

  Future<String> forgotPassword(String email) async {
    final res = await _api.post('/auth/forgot-password', data: {
      'email': email.trim(),
    });
    return res['message']?.toString() ??
        'Se existir uma conta com este email, enviámos instruções de recuperação.';
  }

  Future<String> requestDeletion({
    required String targetType, // 'account' | 'team'
    int? teamId,
    String? reason,
  }) async {
    final res = await _api.post('/deletion-requests', data: {
      'target_type': targetType,
      if (teamId != null) 'team_id': teamId,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
    return res['message']?.toString() ??
        'Pedido enviado. O Backoffice irá responder dentro de 48 horas.';
  }

  Future<AppDistributionConfig> getAppDistributionConfig() async {
    final res = await _api.get('/public/app-config');
    return AppDistributionConfig.fromJson(
      (res['data'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

class AppDistributionConfig {
  const AppDistributionConfig({
    this.appStoreUrl,
    this.googlePlayUrl,
    required this.updateEnabled,
    required this.updateForce,
    this.latestVersion,
    required this.updateTitle,
    required this.updateMessage,
  });

  final String? appStoreUrl;
  final String? googlePlayUrl;
  final bool updateEnabled;
  final bool updateForce;
  final String? latestVersion;
  final String updateTitle;
  final String updateMessage;

  factory AppDistributionConfig.fromJson(Map<String, dynamic> json) {
    final notice = (json['update_notice'] as Map<String, dynamic>?) ?? const {};
    return AppDistributionConfig(
      appStoreUrl: json['app_store_url'] as String?,
      googlePlayUrl: json['google_play_url'] as String?,
      updateEnabled: notice['enabled'] == true,
      updateForce: notice['force'] == true,
      latestVersion: notice['latest_version'] as String?,
      updateTitle:
          (notice['title'] as String?) ?? 'Nova atualização disponível!',
      updateMessage: (notice['message'] as String?) ??
          'Existe uma nova versão da App Peladeiros com melhorias e novidades.',
    );
  }
}

final repositoryProvider = Provider<PeladeirosRepository>(
  (ref) => PeladeirosRepository(ref.read(apiClientProvider)),
);

final appDistributionConfigProvider =
    FutureProvider<AppDistributionConfig>((ref) async {
  try {
    return await ref.read(repositoryProvider).getAppDistributionConfig();
  } catch (_) {
    return const AppDistributionConfig(
      updateEnabled: false,
      updateForce: false,
      updateTitle: '',
      updateMessage: '',
    );
  }
});
