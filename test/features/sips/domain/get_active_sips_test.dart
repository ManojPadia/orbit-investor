import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/core/domain/usecase.dart';
import 'package:orbit_investor/features/sips/domain/entities/sip.dart';
import 'package:orbit_investor/features/sips/domain/repositories/sip_repository.dart';
import 'package:orbit_investor/features/sips/domain/usecases/get_active_sips.dart';

class _MockSipRepository extends Mock implements SipRepository {}

void main() {
  test('returns the repository result, offline flag included', () async {
    final repo = _MockSipRepository();
    final cachedAt = DateTime(2026, 12, 1);
    final fetched = Fetched(
      const ActiveSips(activeCount: 0, totalMonthlyAmount: 0, sips: []),
      cachedAt: cachedAt,
    );
    when(repo.fetchActiveSips).thenAnswer((_) async => fetched);

    final result = await GetActiveSips(repo)(const NoParams());

    expect(result, same(fetched));
    expect(result.cachedAt, cachedAt);
  });
}
