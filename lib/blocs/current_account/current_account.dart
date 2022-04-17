import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../services/book_service.dart';

class CurrentAccountState extends Equatable {
  final Account? prev;
  final Account? next;

  CurrentAccountState(this.prev, this.next);

  @override
  List<Object?> get props => [prev, next];
}

/// Manages the states and properties of the current account
/// An existing publisher overrules the current account's properties
class CurrentAccount extends Cubit<CurrentAccountState> {
  static final CurrentAccount _instance = CurrentAccount._internal();
  late Future<void> _init;
  Publisher? _publisher;
  Map<String, Book>? _publisherBooks;

  factory CurrentAccount() {
    return _instance;
  }

  CurrentAccount._internal() : super(CurrentAccountState(null, null)) {
    _init = _loadAccount();
  }

  void _push(Account? account) {
    emit(CurrentAccountState(state.next, account));
  }

  Future<CurrentAccount> init() async {
    await _init;
    return this;
  }

  Future<void> _loadAccount() async {
    final entity = _entityFromSettings();
    if (entity != null) {
      _push(await fromEntity(entity));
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
    _push(account);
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
  int? get id {
    if (state.next != null) {
      return state.next!.id;
    } else {
      final entity = _entityFromSettings();
      return entity != null ? entity.id : null;
    }
  }

  AccountEntity? _entityFromSettings() {
    dynamic result = Settings().get(Settings.CURRENT_ACCOUNT);
    if (result != null) result = jsonDecode(result!);
    return result is Map<String, dynamic>
        ? AccountEntity.fromJson(result)
        : null;
  }

  bool get topicPreferred {
    return state.next != null && state.next!.topicPreferred;
  }

  bool get referenceIncluded {
    return state.next != null && state.next!.referenceIncluded;
  }

  String get language {
    return _publisher?.language ?? state.next?.language ?? 'en';
  }

  String get langRef {
    return _publisher?.referenceLanguage() ??
        state.next?.referenceLanguage() ??
        'en';
  }

  double get reviewFrequency {
    return state.next?.reviewFrequency ?? 2.0;
  }

  int get reviewLimit {
    return state.next?.reviewLimit ?? 100;
  }

  int get dailyGoal {
    return state.next?.dailyGoal ?? 0;
  }

  Map<String, Book> get books {
    return _publisherBooks ?? state.next?.books ?? {};
  }

  String? get defaultSource {
    return state.next?.defaultSource;
  }

  VerseOrder get orderNew {
    return state.next?.orderNew ?? VerseOrder.CANON;
  }

  VerseOrder get orderDue {
    return state.next?.orderDue ?? VerseOrder.LEVEL;
  }

  VerseOrder get orderKnown {
    return state.next?.orderKnown ?? VerseOrder.DATE;
  }

  VerseOrder get orderAll {
    return state.next?.orderAll ?? VerseOrder.DATE;
  }
}
