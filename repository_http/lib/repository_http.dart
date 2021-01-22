library repository_http;
export 'src/repositories/tags_repository.dart';
export 'src/repositories/verses_repository.dart';
export 'src/repositories/accounts_repository.dart';
export 'src/repositories/scores_repository.dart';
export 'src/blocs/auth/auth.dart';
export 'src/services/auth_service.dart';


class RepositoryHttpService {
  static final RepositoryHttpService _instance = RepositoryHttpService
      ._internal();

  factory RepositoryHttpService() {
    return _instance;
  }

  RepositoryHttpService._internal();

}
