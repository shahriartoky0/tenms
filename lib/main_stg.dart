import 'app/bootstrap.dart';
import 'core/config/app_environment.dart';

/// Staging entry point: `flutter run -t lib/main_stg.dart` or `bash scripts/run.sh stg`.
void main() => bootstrap(AppEnvironment.stg);
