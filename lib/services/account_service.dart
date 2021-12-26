import 'package:remem_me/models/models.dart';

/// Convenience class to globally access the current account
/// Variables need to be set (and updated) by the corresponding bloc before use
class AccountService {
  static final AccountService _instance = AccountService._internal();
  Account? _account;

  factory AccountService() {
    return _instance;
  }

  AccountService._internal();

  /// Sets the current account
  set current(Account account) {
    _account = account;
  }

  /// Gets the current account
  /// Throws if the account is null
  Account get current {
    return _account!;
  }
}
