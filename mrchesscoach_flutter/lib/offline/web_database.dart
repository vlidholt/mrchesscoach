// The database of the web app runs in a worker of its own, so that all tabs
// share it. The package has the program, but only inside.
// ignore: depend_on_referenced_packages, implementation_imports
import 'package:sqlite_async/src/web/worker/worker.dart' as worker;

void main() => worker.main();
