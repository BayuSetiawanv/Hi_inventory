import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

final sl = GetIt.instance;

Future<void> init() async {
  // External dependencies
  sl.registerLazySingleton(() => http.Client());
  
  // For now, just register the HTTP client
  // We'll add more dependencies as we build the architecture
  
  print('Dependency injection initialized');
}
