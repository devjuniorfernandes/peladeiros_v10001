class LocationItem {
  const LocationItem({required this.id, required this.name, this.code});

  final int id;
  final String name;
  final String? code;

  factory LocationItem.fromJson(Map<String, dynamic> json) => LocationItem(
        id: (json['id'] as num).toInt(),
        name: json['name']?.toString() ?? '',
        code: json['code']?.toString(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class FieldModel {
  const FieldModel({
    required this.id,
    required this.name,
    this.address,
    this.isOfficial = false,
    this.teamId,
    this.teamName,
  });

  final int id;
  final String name;
  final String? address;
  final bool isOfficial;
  final int? teamId;
  final String? teamName;

  String get originLabel {
    if (isOfficial) return 'Campo Oficial';
    if (teamName != null && teamName!.isNotEmpty) {
      return 'Campo da Equipa ($teamName)';
    }
    return 'Campo Comunitário';
  }

  factory FieldModel.fromJson(Map<String, dynamic> json) => FieldModel(
        id: (json['id'] as num).toInt(),
        name: json['name']?.toString() ?? '',
        address: json['address']?.toString(),
        isOfficial:
            json['is_official'] == true || json['is_verified'] == true,
        teamId: (json['team_id'] as num?)?.toInt(),
        teamName: json['team_name']?.toString(),
      );
}

class PlayerProfileModel {
  const PlayerProfileModel({
    required this.userId,
    required this.fullName,
    this.photoUrl,
    this.province,
    this.municipality,
    required this.position,
    this.bio,
    this.matchesCount = 0,
    this.goalsCount = 0,
    this.teamsCount = 0,
  });

  final int userId;
  final String fullName;
  final String? photoUrl;
  final LocationItem? province;
  final LocationItem? municipality;
  final String position;
  final String? bio;
  final int matchesCount;
  final int goalsCount;
  final int teamsCount;

  String get positionLabel => switch (position) {
        'goalkeeper' => 'Guarda-redes',
        'defender' => 'Defesa',
        'midfielder' => 'Médio',
        'forward' => 'Avançado',
        _ => position,
      };

  String get locationLabel {
    final m = municipality?.name;
    final p = province?.name;
    if (m != null && m.isNotEmpty && p != null && p.isNotEmpty) {
      return '$m, $p';
    }
    if (p == null || p.isEmpty) return 'Angola';
    return '$p, Angola';
  }

  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) {
    final stats = (json['statistics'] as Map<String, dynamic>?) ?? const {};
    return PlayerProfileModel(
      userId: (json['user_id'] as num).toInt(),
      fullName: json['full_name']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
      province: json['province'] is Map<String, dynamic>
          ? LocationItem.fromJson(json['province'] as Map<String, dynamic>)
          : null,
      municipality: json['municipality'] is Map<String, dynamic>
          ? LocationItem.fromJson(json['municipality'] as Map<String, dynamic>)
          : null,
      position: json['position']?.toString() ?? 'midfielder',
      bio: json['bio']?.toString(),
      matchesCount: (stats['matches'] as num?)?.toInt() ?? 0,
      goalsCount: (stats['goals'] as num?)?.toInt() ?? 0,
      teamsCount: (stats['teams'] as num?)?.toInt() ?? 0,
    );
  }
}

class TeamModel {
  const TeamModel({
    required this.id,
    required this.name,
    required this.description,
    this.emblemUrl,
    this.coverUrl,
    this.province,
    this.municipality,
    this.favoriteField,
    this.availableDays = const [],
    this.isOfficial = false,
    this.ratingAverage,
    this.ratingsCount = 0,
    this.matchesCount = 0,
    this.playersCount = 0,
    this.viewerRole = 'none',
    this.canRequestJoin = false,
    this.pendingRequestStatus,
  });

  final int id;
  final String name;
  final String description;
  final String? emblemUrl;
  final String? coverUrl;
  final LocationItem? province;
  final LocationItem? municipality;
  final String? favoriteField;
  final List<String> availableDays;
  final bool isOfficial;
  final double? ratingAverage;
  final int ratingsCount;
  final int matchesCount;
  final int playersCount;
  final String viewerRole;
  final bool canRequestJoin;
  final String? pendingRequestStatus;

  bool get isManager => viewerRole == 'manager';

  String get locationLabel {
    final m = municipality?.name;
    final p = province?.name;
    if (m != null && m.isNotEmpty && p != null && p.isNotEmpty) {
      return '$m, $p';
    }
    return p != null ? '$p, Angola' : 'Angola';
  }

  String get availableDaysLabel {
    if (availableDays.isEmpty) return 'A definir';
    const labels = {
      'mon': 'Segunda',
      'tue': 'Terça',
      'wed': 'Quarta',
      'thu': 'Quinta',
      'fri': 'Sexta',
      'sat': 'Sábado',
      'sun': 'Domingo',
    };
    return availableDays.map((d) => labels[d] ?? d).join(', ');
  }

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    final stats = (json['statistics'] as Map<String, dynamic>?) ?? const {};
    final viewer = (json['viewer_context'] as Map<String, dynamic>?) ?? const {};
    return TeamModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      emblemUrl: json['emblem_url']?.toString(),
      coverUrl: json['cover_url']?.toString(),
      province: json['province'] is Map<String, dynamic>
          ? LocationItem.fromJson(json['province'] as Map<String, dynamic>)
          : null,
      municipality: json['municipality'] is Map<String, dynamic>
          ? LocationItem.fromJson(json['municipality'] as Map<String, dynamic>)
          : null,
      favoriteField: json['favorite_field']?.toString(),
      availableDays: (json['available_days'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isOfficial: json['is_official'] == true,
      ratingAverage: (json['rating_average'] as num?)?.toDouble(),
      ratingsCount: (json['ratings_count'] as num?)?.toInt() ?? 0,
      matchesCount: (stats['matches'] as num?)?.toInt() ?? 0,
      playersCount: (stats['players'] as num?)?.toInt() ?? 0,
      viewerRole: viewer['role']?.toString() ?? 'none',
      canRequestJoin: viewer['can_request_join'] == true,
      pendingRequestStatus: viewer['pending_request_status']?.toString(),
    );
  }
}

class MatchResultModel {
  const MatchResultModel({
    required this.invitingTeamScore,
    required this.invitedTeamScore,
    required this.status,
    required this.submittedByTeamId,
    this.contestedReason,
  });

  final int invitingTeamScore;
  final int invitedTeamScore;
  final String status;
  final int submittedByTeamId;
  final String? contestedReason;

  String get scoreLabel => '$invitingTeamScore – $invitedTeamScore';

  factory MatchResultModel.fromJson(Map<String, dynamic> json) => MatchResultModel(
        invitingTeamScore: (json['inviting_team_score'] as num).toInt(),
        invitedTeamScore: (json['invited_team_score'] as num).toInt(),
        status: json['status']?.toString() ?? 'submitted',
        submittedByTeamId: (json['submitted_by_team_id'] as num).toInt(),
        contestedReason: json['contested_reason']?.toString(),
      );
}

class MatchAllowedActions {
  const MatchAllowedActions({
    this.canAccept = false,
    this.canReject = false,
    this.canCancel = false,
    this.canSubmitResult = false,
    this.canConfirmResult = false,
    this.canContestResult = false,
    this.canJoinOpenMatch = false,
    this.canLeaveOpenMatch = false,
    this.canRsvp = false,
    this.canToggleOpenSlots = false,
    this.canRateOpponent = false,
  });

  final bool canAccept;
  final bool canReject;
  final bool canCancel;
  final bool canSubmitResult;
  final bool canConfirmResult;
  final bool canContestResult;
  final bool canJoinOpenMatch;
  final bool canLeaveOpenMatch;
  final bool canRsvp;
  final bool canToggleOpenSlots;
  final bool canRateOpponent;

  factory MatchAllowedActions.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MatchAllowedActions();
    return MatchAllowedActions(
      canAccept: json['can_accept'] == true,
      canReject: json['can_reject'] == true,
      canCancel: json['can_cancel'] == true,
      canSubmitResult: json['can_submit_result'] == true,
      canConfirmResult: json['can_confirm_result'] == true,
      canContestResult: json['can_contest_result'] == true,
      canJoinOpenMatch: json['can_join_open_match'] == true,
      canLeaveOpenMatch: json['can_leave_open_match'] == true,
      canRsvp: json['can_rsvp'] == true,
      canToggleOpenSlots: json['can_toggle_open_slots'] == true,
      canRateOpponent: json['can_rate_opponent'] == true,
    );
  }
}

class MatchTeamRatingModel {
  const MatchTeamRatingModel({
    required this.ratedTeamId,
    required this.rating,
    this.raterName,
    this.ratedTeamName,
    this.comment,
  });

  final int ratedTeamId;
  final int rating;
  final String? raterName;
  final String? ratedTeamName;
  final String? comment;

  factory MatchTeamRatingModel.fromJson(Map<String, dynamic> json) =>
      MatchTeamRatingModel(
        ratedTeamId: (json['rated_team_id'] as num).toInt(),
        rating: (json['rating'] as num).toInt(),
        raterName: json['rater_name']?.toString(),
        ratedTeamName: json['rated_team_name']?.toString(),
        comment: json['comment']?.toString(),
      );
}

class MatchAttendanceModel {
  const MatchAttendanceModel({
    required this.userId,
    required this.teamId,
    required this.status,
    required this.fullName,
    this.position,
    this.photoUrl,
  });

  final int userId;
  final int teamId;
  final String status; // 'going' | 'not_going'
  final String fullName;
  final String? position;
  final String? photoUrl;

  bool get isGoing => status == 'going';

  String get positionLabel => switch (position) {
        'goalkeeper' => 'Guarda-redes',
        'defender' => 'Defesa',
        'midfielder' => 'Médio',
        'forward' => 'Avançado',
        _ => position ?? '',
      };

  factory MatchAttendanceModel.fromJson(Map<String, dynamic> json) =>
      MatchAttendanceModel(
        userId: (json['user_id'] as num).toInt(),
        teamId: (json['team_id'] as num).toInt(),
        status: json['status']?.toString() ?? 'going',
        fullName: json['full_name']?.toString() ?? 'Jogador',
        position: json['position']?.toString(),
        photoUrl: json['photo_url']?.toString(),
      );
}

class MatchOpenParticipantModel {
  const MatchOpenParticipantModel({
    required this.userId,
    required this.fullName,
    this.position,
    this.photoUrl,
    this.joinedAt,
  });

  final int userId;
  final String fullName;
  final String? position;
  final String? photoUrl;
  final String? joinedAt;

  String get positionLabel => switch (position) {
        'goalkeeper' => 'Guarda-redes',
        'defender' => 'Defesa',
        'midfielder' => 'Médio',
        'forward' => 'Avançado',
        _ => position ?? '',
      };

  factory MatchOpenParticipantModel.fromJson(Map<String, dynamic> json) =>
      MatchOpenParticipantModel(
        userId: (json['user_id'] as num).toInt(),
        fullName: json['full_name']?.toString() ?? 'Jogador',
        position: json['position']?.toString(),
        photoUrl: json['photo_url']?.toString(),
        joinedAt: json['joined_at']?.toString(),
      );
}

class MatchGoalModel {
  const MatchGoalModel({
    required this.teamId,
    required this.playerUserId,
    required this.goalsCount,
    this.playerName,
  });

  final int teamId;
  final int playerUserId;
  final int goalsCount;
  final String? playerName;

  factory MatchGoalModel.fromJson(Map<String, dynamic> json) => MatchGoalModel(
        teamId: (json['team_id'] as num).toInt(),
        playerUserId: (json['player_user_id'] as num).toInt(),
        goalsCount: (json['goals_count'] as num).toInt(),
        playerName: json['player_name']?.toString(),
      );
}

class MatchModel {
  const MatchModel({
    required this.id,
    required this.status,
    required this.matchDate,
    required this.matchTime,
    required this.fieldName,
    this.alternativeDays = const [],
    this.observations,
    this.isOpenForPlayers = false,
    this.openSlotsLimit,
    this.openParticipantsCount = 0,
    this.isViewerJoined = false,
    this.openParticipants = const [],
    this.viewerAttendance,
    this.goingCount = 0,
    this.notGoingCount = 0,
    this.attendances = const [],
    this.needsResultAttention = false,
    this.attentionLabel,
    this.viewerRating,
    this.teamRatings = const [],
    this.invitingTeam,
    this.invitedTeam,
    this.result,
    this.goals = const [],
    this.allowedActions = const MatchAllowedActions(),
  });

  final int id;
  final String status;
  final String matchDate;
  final String matchTime;
  final String fieldName;
  final List<String> alternativeDays;
  final String? observations;
  final bool isOpenForPlayers;
  final int? openSlotsLimit;
  final int openParticipantsCount;
  final bool isViewerJoined;
  final List<MatchOpenParticipantModel> openParticipants;
  final String? viewerAttendance;
  final int goingCount;
  final int notGoingCount;
  final List<MatchAttendanceModel> attendances;
  final bool needsResultAttention;
  final String? attentionLabel;
  final MatchTeamRatingModel? viewerRating;
  final List<MatchTeamRatingModel> teamRatings;
  final TeamModel? invitingTeam;
  final TeamModel? invitedTeam;
  final MatchResultModel? result;
  final List<MatchGoalModel> goals;
  final MatchAllowedActions allowedActions;

  String get formattedDateTime => '$matchDate • ${matchTime.replaceAll(':', 'h')}';

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final attSummary =
        (json['attendance_summary'] as Map<String, dynamic>?) ?? const {};
    return MatchModel(
        id: (json['id'] as num).toInt(),
        status: json['status']?.toString() ?? 'proposed',
        matchDate: json['match_date']?.toString() ?? '',
        matchTime: json['match_time']?.toString() ?? '',
        fieldName: json['field_name']?.toString() ?? '',
        alternativeDays: (json['alternative_days'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        observations: json['observations']?.toString(),
        isOpenForPlayers: json['is_open_for_players'] == true,
        openSlotsLimit: (json['open_slots_limit'] as num?)?.toInt(),
        openParticipantsCount:
            (json['open_participants_count'] as num?)?.toInt() ?? 0,
        isViewerJoined: json['is_viewer_joined'] == true,
        openParticipants: (json['open_participants'] as List<dynamic>?)
                ?.map((e) => MatchOpenParticipantModel.fromJson(
                    e as Map<String, dynamic>))
                .toList() ??
            const [],
        viewerAttendance: json['viewer_attendance']?.toString(),
        goingCount: (attSummary['going_count'] as num?)?.toInt() ?? 0,
        notGoingCount: (attSummary['not_going_count'] as num?)?.toInt() ?? 0,
        attendances: (json['attendances'] as List<dynamic>?)
                ?.map((e) => MatchAttendanceModel.fromJson(
                    e as Map<String, dynamic>))
                .toList() ??
            const [],
        needsResultAttention: json['needs_result_attention'] == true,
        attentionLabel: json['attention_label']?.toString(),
        viewerRating: json['viewer_rating'] is Map<String, dynamic>
            ? MatchTeamRatingModel.fromJson(
                json['viewer_rating'] as Map<String, dynamic>)
            : null,
        teamRatings: (json['team_ratings'] as List<dynamic>?)
                ?.map((e) => MatchTeamRatingModel.fromJson(
                    e as Map<String, dynamic>))
                .toList() ??
            const [],
        invitingTeam: json['inviting_team'] is Map<String, dynamic>
            ? TeamModel.fromJson(json['inviting_team'] as Map<String, dynamic>)
            : null,
        invitedTeam: json['invited_team'] is Map<String, dynamic>
            ? TeamModel.fromJson(json['invited_team'] as Map<String, dynamic>)
            : null,
        result: json['result'] is Map<String, dynamic>
            ? MatchResultModel.fromJson(json['result'] as Map<String, dynamic>)
            : null,
        goals: (json['goals'] as List<dynamic>?)
                ?.map((e) => MatchGoalModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        allowedActions: MatchAllowedActions.fromJson(
          json['allowed_actions'] as Map<String, dynamic>?,
        ),
      );
  }
}

class MembershipRequestModel {
  const MembershipRequestModel({
    required this.id,
    required this.direction,
    required this.status,
    this.team,
    this.player,
    this.createdAt,
  });

  final int id;
  final String direction;
  final String status;
  final TeamModel? team;
  final PlayerProfileModel? player;
  final String? createdAt;

  factory MembershipRequestModel.fromJson(Map<String, dynamic> json) =>
      MembershipRequestModel(
        id: (json['id'] as num).toInt(),
        direction: json['direction']?.toString() ?? 'player_to_team',
        status: json['status']?.toString() ?? 'pending',
        team: json['team'] is Map<String, dynamic>
            ? TeamModel.fromJson(json['team'] as Map<String, dynamic>)
            : null,
        player: json['player'] is Map<String, dynamic>
            ? PlayerProfileModel.fromJson(json['player'] as Map<String, dynamic>)
            : null,
        createdAt: json['created_at']?.toString(),
      );
}

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.route,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final String? route;
  final String? readAt;
  final String? createdAt;

  bool get isUnread => readAt == null;

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return AppNotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      route: data['route']?.toString(),
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
