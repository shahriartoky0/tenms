import 'app/bootstrap.dart';
import 'core/config/app_environment.dart';

/// Production entry point: `bash scripts/build.sh prod appbundle`.
void main() => bootstrap(AppEnvironment.prod);
