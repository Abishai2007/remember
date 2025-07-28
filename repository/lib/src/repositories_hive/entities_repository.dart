import 'package:app_core/app_core.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';

abstract class EntitiesRepositoryHive<T extends Entity> // todo: use LazyBox
    extends EntitiesRepository<T> {
  static final _log = Logger('EntitiesRepositoryHive');
  final Type entityType = Entity;

  EntitiesRepositoryHive();

  /// Whether this repository should use LazyBox for better memory management
  /// Override in subclasses for large collections (verses, scores, tags)
  bool get useLazyBox => false;
  
  /// Whether this repository should use IsolatedHive for complete ANR prevention
  /// Override in subclasses for maximum ANR protection (future migration)
  bool get useIsolatedHive => false;

  Future<void> clear([int? accountId]) async {
    final boxName = repositoryKey(entityType, id: accountId);
    if (await Hive.boxExists(boxName)) {
      // Close any open boxes before deleting
      if (useIsolatedHive) {
        // IsolatedHive handles closing automatically
        await IsolatedHive.deleteBoxFromDisk(boxName);
      } else if (useLazyBox && Hive.isBoxOpen(boxName)) {
        await Hive.lazyBox(boxName).close();
        Hive.deleteBoxFromDisk(boxName);
      } else if (!useLazyBox && Hive.isBoxOpen(boxName)) {
        await Hive.box(boxName).close();
        Hive.deleteBoxFromDisk(boxName);
      } else {
        Hive.deleteBoxFromDisk(boxName);
      }
    }
  }

  @override
  Future<List<T>> readList(
      {int? accountId, bool? deleted, int? since, int? client}) async {
    final boxName = repositoryKey(entityType, id: accountId);
    if (!await Hive.boxExists(boxName)) {
      return []; // fail silently   RETURN
    }

    if (useIsolatedHive) {
      return _readListFromIsolatedBox(boxName, deleted: deleted, since: since);
    } else if (useLazyBox) {
      return _readListFromLazyBox(boxName, deleted: deleted, since: since);
    } else {
      final box = await I<HiveService>().getBox<T>(boxName);
      _log.fine('Entities from box ${box.name}: ${box.values.length}');
      var entities = box.values;
      if (deleted != null) entities = entities.where((e) => e.deleted == deleted);
      if (since != null) entities = entities.where((e) => e.modified >= since);
      return entities.toList();
    }
  }

  /// Read all entities from LazyBox with filtering
  /// Processes keys incrementally to prevent memory spikes on large datasets
  Future<List<T>> _readListFromLazyBox(String boxName, 
      {bool? deleted, int? since}) async {
    final lazyBox = await I<HiveService>().getLazyBox<T>(boxName);
    _log.fine('Reading entities from LazyBox ${lazyBox.name}: ${lazyBox.length} total');
    
    final entities = <T>[];
    int processed = 0;
    const yieldInterval = 50; // Yield control every 50 items
    
    // Process keys incrementally using iterator - avoids materializing all keys
    for (final key in lazyBox.keys) {
      // Yield control periodically to prevent ANR
      if (processed % yieldInterval == 0) {
        await Future.delayed(Duration.zero);
      }
      
      try {
        final entity = await lazyBox.get(key);
        if (entity != null) {
          // Apply filters
          if (deleted != null && entity.deleted != deleted) continue;
          if (since != null && entity.modified < since) continue;
          entities.add(entity);
        }
      } catch (e) {
        _log.warning('Failed to read entity with key $key: $e');
      }
      
      processed++;
    }
    
    return entities;
  }
  
  /// Read all entities from IsolatedBox with filtering
  /// All operations run in separate isolate for complete ANR prevention
  /// Note: IsolatedBox keys must be materialized due to isolate communication limitations
  Future<List<T>> _readListFromIsolatedBox(String boxName, 
      {bool? deleted, int? since}) async {
    final isolatedBox = await I<HiveService>().getIsolatedBox<T>(boxName);
    _log.fine('Reading entities from IsolatedBox ${isolatedBox.name}: ${await isolatedBox.length} total');
    
    final entities = <T>[];
    final keys = (await isolatedBox.keys).toList();
    
    // Process in larger batches for isolate efficiency
    // Isolate communication has overhead, so fewer round trips are better
    const batchSize = 100;
    for (int i = 0; i < keys.length; i += batchSize) {
      final batchEnd = (i + batchSize > keys.length) ? keys.length : i + batchSize;
      final batchKeys = keys.skip(i).take(batchEnd - i).toList();
      
      // Batch read from isolate - more efficient than individual gets
      final batchEntities = await Future.wait(
        batchKeys.map((key) => isolatedBox.get(key)).cast<Future<T?>>()
      );
      
      for (final entity in batchEntities) {
        if (entity != null) {
          // Apply filters
          if (deleted != null && entity.deleted != deleted) continue;
          if (since != null && entity.modified < since) continue;
          entities.add(entity);
        }
      }
    }
    
    return entities;
  }

  @override
  Future<List<T>> createList(List<T> entities) {
    return updateList(entities);
  }

  @override
  Future<List<T>> updateList(List<T> entities) async {
    for (var entity in entities) {
      await update(entity);
    }
    return entities;
  }

  @override
  Future<void> deleteList(List<T> entities) {
    // TODO: implement createList
    throw UnimplementedError();
  }

  @override
  Future<T?> read(int id, {int? accountId}) async {
    final boxName = repositoryKey(entityType, id: accountId);
    
    if (useIsolatedHive) {
      final isolatedBox = await I<HiveService>().getIsolatedBox<T>(boxName);
      return await isolatedBox.get(id.toString());
    } else if (useLazyBox) {
      final lazyBox = await I<HiveService>().getLazyBox<T>(boxName);
      return await lazyBox.get(id.toString());
    } else {
      final box = await I<HiveService>().getBox<T>(boxName);
      return box.get(id.toString());
    }
  }

  @override
  Future<T> create(T entity) => update(entity);

  @override
  Future<T> update(T entity) async {
    final boxName = repositoryKey(entityType,
        id: entity is Accountable ? entity.accountId : null);
    
    if (useIsolatedHive) {
      final isolatedBox = await I<HiveService>().getIsolatedBox<T>(boxName);
      (entity.deleted && I<AuthBloc>().state is AccessLocal)
          ? await isolatedBox.delete(entity.id.toString())
          : await isolatedBox.put(entity.id.toString(), entity);
    } else if (useLazyBox) {
      final lazyBox = await I<HiveService>().getLazyBox<T>(boxName);
      (entity.deleted && I<AuthBloc>().state is AccessLocal)
          ? await lazyBox.delete(entity.id.toString())
          : await lazyBox.put(entity.id.toString(), entity);
    } else {
      final box = await I<HiveService>().getBox<T>(boxName);
      (entity.deleted && I<AuthBloc>().state is AccessLocal)
          ? await box.delete(entity.id.toString())
          : await box.put(entity.id.toString(), entity);
    }
    return entity;
  }

  @override
  Future<void> delete(T entity) async {
    final boxName = repositoryKey(entityType,
        id: entity is Accountable ? entity.accountId : null);
    
    if (useIsolatedHive) {
      final isolatedBox = await I<HiveService>().getIsolatedBox<T>(boxName);
      await isolatedBox.delete(entity.id.toString());
    } else if (useLazyBox) {
      final lazyBox = await I<HiveService>().getLazyBox<T>(boxName);
      await lazyBox.delete(entity.id.toString());
    } else {
      final box = await I<HiveService>().getBox<T>(boxName);
      await box.delete(entity.id.toString());
    }
  }

  List<T> sample({int? accountId}) {
    return [];
  }
}
