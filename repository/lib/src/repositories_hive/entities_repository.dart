import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';

abstract class EntitiesRepositoryHive<T extends Entity>
    extends EntitiesRepository<T> {
  static final _log = Logger('EntitiesRepositoryHive');
  final Type entityType = Entity;

  EntitiesRepositoryHive();

  /// Whether this repository should use LazyBox for read operations
  /// Override in subclasses for large collections (verses, scores, tags)
  bool get useLazyBox => false;
  

  Future<void> clear([int? accountId]) async {
    final boxName = repositoryKey(entityType, id: accountId);
    if (await Hive.boxExists(boxName)) {
      // Clear box contents instead of deleting from disk
      // This maintains data isolation without complex box coordination
      if (useLazyBox) {
        final lazyBox = Hive.isBoxOpen(boxName) 
            ? Hive.lazyBox<T>(boxName)
            : await Hive.openLazyBox<T>(boxName);
        await lazyBox.clear();
      } else {
        final box = Hive.isBoxOpen(boxName)
            ? Hive.box<T>(boxName) 
            : await Hive.openBox<T>(boxName);
        await box.clear();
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

    // Use LazyBox for memory efficient reads, fallback to regular Box
    if (useLazyBox) {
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
  /// Uses batch reading for optimal performance on large datasets
  Future<List<T>> _readListFromLazyBox(String boxName, 
      {bool? deleted, int? since}) async {
    final lazyBox = await I<HiveService>().getLazyBox<T>(boxName);
    _log.fine('Reading entities from LazyBox ${lazyBox.name}: ${lazyBox.length} total');
    
    final keys = lazyBox.keys.toList();
    if (keys.isEmpty) return <T>[];
    
    // Batch reading optimization: Process keys in parallel batches
    return await _readEntitiesBatched(lazyBox, keys, deleted: deleted, since: since);
  }

  /// Batch read entities for optimal performance
  /// Reduces individual async calls from N to batches, with parallel processing
  Future<List<T>> _readEntitiesBatched(LazyBox<T> lazyBox, List<dynamic> keys,
      {bool? deleted, int? since}) async {
    final entities = <T>[];
    const batchSize = 100; // Process 100 entities per batch for optimal performance
    const concurrentBatches = 3; // Run up to 3 batches in parallel
    
    // Process keys in batches with controlled parallelism
    for (int i = 0; i < keys.length; i += batchSize * concurrentBatches) {
      final batchFutures = <Future<List<T>>>[];
      
      // Create concurrent batch futures
      for (int j = 0; j < concurrentBatches && (i + j * batchSize) < keys.length; j++) {
        final batchStart = i + j * batchSize;
        final batchEnd = math.min(batchStart + batchSize, keys.length);
        final batchKeys = keys.sublist(batchStart, batchEnd);
        
        batchFutures.add(_processBatch(lazyBox, batchKeys, deleted: deleted, since: since));
      }
      
      // Wait for all batches in this group to complete
      final batchResults = await Future.wait(batchFutures);
      for (final batchEntities in batchResults) {
        entities.addAll(batchEntities);
      }
      
      // Yield control between batch groups to prevent ANR
      if (i + batchSize * concurrentBatches < keys.length) {
        await Future.delayed(Duration.zero);
      }
    }
    
    _log.fine('Batch read completed: ${entities.length} entities loaded from ${keys.length} keys');
    return entities;
  }

  /// Process a single batch of keys in parallel
  Future<List<T>> _processBatch(LazyBox<T> lazyBox, List<dynamic> batchKeys,
      {bool? deleted, int? since}) async {
    final entities = <T>[];
    
    // Read all entities in this batch concurrently
    final entityFutures = batchKeys.map((key) => lazyBox.get(key)).toList();
    final batchEntities = await Future.wait(entityFutures);
    
    // Apply filters and collect valid entities
    for (int i = 0; i < batchEntities.length; i++) {
      final entity = batchEntities[i];
      if (entity != null) {
        try {
          // Apply filters
          if (deleted != null && entity.deleted != deleted) continue;
          if (since != null && entity.modified < since) continue;
          entities.add(entity);
        } catch (e) {
          _log.warning('Failed to process entity with key ${batchKeys[i]}: $e');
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
    if (entities.isEmpty) return entities;
    
    // Single box access for entire batch - major performance improvement
    final boxName = repositoryKey(entityType,
        id: entities.first is Accountable ? (entities.first as Accountable).accountId : null);
    
    // Get the appropriate box type
    final box = useLazyBox 
        ? await I<HiveService>().getLazyBox<T>(boxName)
        : await I<HiveService>().getBox<T>(boxName);
    
    // Unified batch processing with yielding to prevent ANR
    await _processBatchUpdates(entities, box);
    
    return entities;
  }

  /// Process entity updates in batches with yielding to prevent ANR
  /// Works with both LazyBox and regular Box types
  Future<void> _processBatchUpdates<BoxType>(List<T> entities, BoxType box) async {
    const batchSize = 25; // Small batches to prevent ANR while maximizing throughput
    
    for (int i = 0; i < entities.length; i += batchSize) {
      final batchEnd = math.min(i + batchSize, entities.length);
      
      // Process current batch
      for (int j = i; j < batchEnd; j++) {
        final entity = entities[j];
        try {
          final entityKey = entity.id.toString();
          final shouldDelete = entity.deleted && I<AuthBloc>().state is AccessLocal;
          
          if (shouldDelete) {
            await (box as dynamic).delete(entityKey);
          } else {
            await (box as dynamic).put(entityKey, entity);
          }
        } catch (e) {
          _log.warning('Failed to update entity ${entity.id} in batch: $e');
          // Continue processing other entities in batch
        }
      }
      
      // Yield control between batches to prevent ANR
      if (batchEnd < entities.length) {
        await Future.delayed(Duration.zero);
      }
    }
  }

  @override
  Future<void> deleteList(List<T> entities) {
    // TODO: implement createList
    throw UnimplementedError();
  }

  @override
  Future<T?> read(int id, {int? accountId}) async {
    final boxName = repositoryKey(entityType, id: accountId);
    
    // Use LazyBox for memory efficient reads, fallback to regular Box
    if (useLazyBox) {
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
    
    // Use LazyBox for writes when available, fallback to regular Box
    if (useLazyBox) {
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
    
    // Use LazyBox for deletes when available, fallback to regular Box
    if (useLazyBox) {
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
