import 'app/bootstrap.dart';
import 'core/config/active_environment.dart';

/// Default entry point. Runs whichever environment `scripts/switch-to-<env>.sh`
/// last wrote into `active_environment.dart` (dev on a fresh checkout).
/// `lib/main_stg.dart` / `lib/main_prod.dart` pin an environment explicitly.
void main() => bootstrap(activeEnvironment);
