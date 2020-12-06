library repository_http;
export 'src/repositories/tags_repository.dart';
export 'src/repositories/verses_repository.dart';
export 'src/repositories/accounts_repository.dart';


class RepositoryHttpService {
  static final RepositoryHttpService _instance = RepositoryHttpService
      ._internal();

  factory RepositoryHttpService() {
    return _instance;
  }

  RepositoryHttpService._internal();

}
