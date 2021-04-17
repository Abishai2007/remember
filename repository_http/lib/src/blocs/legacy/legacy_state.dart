
import '../../../repository_http.dart';


class AttachFailure extends AuthMessageState {
  AttachFailure(Map<String, List<String>> messages, Map<String, String> credentials)
      : super(messages, credentials);
}

class AttachSuccess extends AuthMessageState {
  AttachSuccess(Map<String, List<String>> messages, Map<String, String> credentials)
      : super(messages, credentials);
}
