import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/scheme_details.dart';
import '../repositories/portfolio_repository.dart';

class SchemeDetailsParams {
  const SchemeDetailsParams({
    required this.schemeCode,
    required this.folioNumber,
  });

  final String schemeCode;
  final String folioNumber;
}

/// SCH-01: one scheme as held in one folio, always from the API (never built
/// from the holdings row).
class GetSchemeDetails
    implements UseCase<Fetched<SchemeDetails>, SchemeDetailsParams> {
  const GetSchemeDetails(this._repository);

  final PortfolioRepository _repository;

  @override
  Future<Fetched<SchemeDetails>> call(SchemeDetailsParams params) =>
      _repository.fetchScheme(
        schemeCode: params.schemeCode,
        folioNumber: params.folioNumber,
      );
}
