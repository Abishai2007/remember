/// Essential timeout constants for ANR prevention
class TimeoutConstants {
  // Core timeouts - covers all use cases with sensible defaults
  static const Duration shortTimeout = Duration(seconds: 5);      // Platform channels, database open
  static const Duration standardTimeout = Duration(seconds: 10);   // Service init, audio, assets
  static const Duration longTimeout = Duration(seconds: 30);       // Network, repository operations
  
  // Retry configuration
  static const int maxRetryAttempts = 3;
  static const Duration initialRetryDelay = Duration(seconds: 1);
  
  // Batch processing
  static const int defaultBatchSize = 50;
  static const Duration batchYieldDuration = Duration.zero;

  // Debounce configuration
  // Replication debounce: 250ms chosen to fix race condition where VersesBloc
  // (~300ms pause on yield) completes after ScoresBloc (~200ms). Also efficiently
  // coalesces rapid entity updates into single replication cycle.
  // Adjust if needed: <200ms risks race on slow devices, >300ms adds UX delay.
  static const Duration replicationDebounce = Duration(milliseconds: 250);

  // Backwards compatibility - map old constants to new simplified ones
  static const Duration platformChannelTimeout = shortTimeout;
  static const Duration serviceInitTimeout = standardTimeout;
  static const Duration databaseOpenTimeout = shortTimeout;
  static const Duration databaseReadTimeout = standardTimeout;
  static const Duration databaseWriteTimeout = standardTimeout;
  static const Duration networkTimeout = longTimeout;
  static const Duration bibleApiTimeout = standardTimeout;
  static const Duration imageTimeout = standardTimeout;
  static const Duration assetLoadTimeout = standardTimeout;
  static const Duration audioSessionTimeout = standardTimeout;
  static const Duration repositoryReadTimeout = longTimeout;
}