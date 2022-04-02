import 'dart:convert';

import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import 'book_service.dart';

/// Convenience class to globally access the current account preferences
/// Variables need to be set (and updated) by the corresponding bloc before use
class AccountService {
  static final AccountService _instance = AccountService._internal();
  late Future<void> _init;
  Account? _account;
  Publisher? _publisher;
  Map<String, Book>? _publisherBooks;

  factory AccountService() {
    return _instance;
  }

  AccountService._internal() {
    _init = _loadAccount();
  }

  Future<void> init() => _init;

  Future<void> _loadAccount() async {
    await Settings().init();
    final entity = _entityFromSettings();
    if (entity != null) {
      _account = await fromEntity(entity);
    }
  }

  Future<Account> fromEntity(AccountEntity entity) async {
    final books =
        await BookService().loadBooks(entity.referenceLanguage(), entity.canon);
    return Account.fromEntity(entity, books: books);
  }

  /// Sets the current account
  /// needs to be set (and unset) by AccountsBloc
  set account(Account? account) {
    _account = account;
    if (account != null) {
      Settings().put(Settings.CURRENT_ACCOUNT, jsonEncode(account.toJson()));
    } else {
      Settings().delete(Settings.CURRENT_ACCOUNT);
    }
  }

  /// Sets the current publisher
  /// needs to be set (and unset) by CollectionDetailBloc
  Future<void> setPublisher(Publisher? publisher) async {
    _publisher = publisher;
    if (publisher != null) {
      _publisherBooks = await BookService()
          .loadBooks(publisher.referenceLanguage(), 'lut'); // todo: canon
    } else {
      _publisherBooks = null;
    }
  }

  /// Works without initialization
  int? get accountId {
    if (_account != null) {
      return _account!.id;
    } else {
      final entity = _entityFromSettings();
      return entity !=  null ? entity.id : null;
    }
  }

  AccountEntity? _entityFromSettings() {
    dynamic result = Settings().get(Settings.CURRENT_ACCOUNT);
    if(result != null) result = jsonDecode(result!);
    return result is Map<String, dynamic>
        ? AccountEntity.fromJson(result)
        : null;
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

  VerseOrder get orderNew {
    return _account != null ? _account!.orderNew : VerseOrder.CANON;
  }

  VerseOrder get orderDue {
    return _account != null ? _account!.orderDue : VerseOrder.LEVEL;
  }

  VerseOrder get orderKnown {
    return _account != null ? _account!.orderKnown : VerseOrder.DATE;
  }
}
