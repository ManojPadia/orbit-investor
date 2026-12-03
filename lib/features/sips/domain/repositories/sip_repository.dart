import '../../../../core/domain/fetched.dart';
import '../entities/sip.dart';

/// The investor's SIPs. Throws only `Failure`s.
abstract interface class SipRepository {
  /// Active SIPs, fresh from the server or, when it cannot be reached, the
  /// last copy saved for offline use (flagged by `Fetched.cachedAt`).
  Future<Fetched<ActiveSips>> fetchActiveSips();
}
