import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peladeiros_mobile/core/theme/app_theme.dart';
import 'package:peladeiros_mobile/shared/models/domain_models.dart';
import 'package:peladeiros_mobile/shared/widgets/match_card.dart';
import 'package:peladeiros_mobile/shared/widgets/peladeiros_button.dart';
import 'package:peladeiros_mobile/shared/widgets/status_badge.dart';

void main() {
  test('PlayerProfileModel deserializes API payload cleanly', () {
    final profile = PlayerProfileModel.fromJson({
      'user_id': 7,
      'full_name': 'Júnior Fernandes',
      'position': 'midfielder',
      'province': {'id': 11, 'name': 'Luanda'},
      'statistics': {'matches': 87, 'goals': 34, 'teams': 3},
    });

    expect(profile.fullName, 'Júnior Fernandes');
    expect(profile.positionLabel, 'Médio');
    expect(profile.locationLabel, 'Luanda, Angola');
    expect(profile.matchesCount, 87);
    expect(profile.goalsCount, 34);
    expect(profile.teamsCount, 3);
  });

  testWidgets('PeladeirosButton and StatusBadge render Stitch labels',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              StatusBadge.fromMatchStatus('proposed'),
              StatusBadge.fromMatchStatus('confirmed'),
              PeladeirosButton(
                label: 'Marcar Partida',
                onPressed: () => tapped = true,
              ),
              const MatchLifecycleStepper(
                match: MatchModel(
                  id: 1,
                  status: 'confirmed',
                  matchDate: '2026-12-10',
                  matchTime: '20:00',
                  fieldName: 'Campo do Kilamba',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Proposto'), findsNWidgets(2));
    expect(find.text('Confirmado'), findsNWidgets(3));
    await tester.tap(find.text('Marcar Partida'));
    expect(tapped, isTrue);
  });
}
