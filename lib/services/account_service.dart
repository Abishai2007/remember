import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';

import 'book_service.dart';

/// Convenience class to globally access the current account preferences
/// Variables need to be set (and updated) by the corresponding bloc before use
class AccountService {
  static final AccountService _instance = AccountService._internal();
  Account? _account;
  Publisher? _publisher;
  Map<String, Book>? _publisherBooks;

  factory AccountService() {
    return _instance;
  }

  AccountService._internal();

  /// Sets the current account
  /// needs to be set (and unset) by AccountsBloc
  set account(Account? account) {
    _account = account;
  }

  /// Sets the current publisher
  /// needs to be set (and unset) by CollectionDetailBloc
  Future<void> setPublisher(Publisher? publisher) async {
    _publisher = publisher;
    if(publisher != null) {
      _publisherBooks = await BookService()
          .loadBooks(publisher.referenceLanguage(), 'lut');  // todo: canon
    } else {
      _publisherBooks = null;
    }
  }

  int? get accountId {
    return _account?.id;
  }

  bool get topicPreferred {
    return _account != null && _account!.topicPreferred;
  }

  bool get referenceIncluded {
    return _account != null && _account!.referenceIncluded;
  }

  String get language {
    return _publisher != null
        ? _publisher!.language
        : _account != null
            ? _account!.language
            : 'en';
  }

  String get langRef {
    return _publisher != null
        ? _publisher!.referenceLanguage()
        : _account != null
            ? _account!.referenceLanguage()
            : 'en';
  }

  double get reviewFrequency {
    return _account != null ? _account!.reviewFrequency : 2.0;
  }

  int get reviewLimit {
    return _account != null ? _account!.reviewLimit : 100;
  }

  int get dailyGoal {
    return _account != null ? _account!.dailyGoal : 0;
  }

  Map<String, Book> get books {
    return _publisherBooks ?? _account?.books ?? {};
  }

  String? get defaultSource {
    return _account?.defaultSource;
  }

}
