/// One business action. Presentation calls use cases, never repositories, so
/// each rule (validate, then sign in; page 1 of the history…) lives in one
/// testable place and the repository behind it can be swapped.
abstract interface class UseCase<T, P> {
  Future<T> call(P params);
}

/// For use cases that need no input.
final class NoParams {
  const NoParams();
}
