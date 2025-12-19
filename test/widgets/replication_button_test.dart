import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/replication/replication_button.dart';

import '../shared_mocks.dart';

class MockReplicationBloc extends Mock implements ReplicationBloc {
  final _stateController = StreamController<ReplicationState>.broadcast();
  ReplicationState _state;

  MockReplicationBloc(this._state);

  @override
  ReplicationState get state => _state;

  @override
  Stream<ReplicationState> get stream => _stateController.stream;

  void emitState(ReplicationState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  void dispose() {
    _stateController.close();
  }
}

class FakeReplicationEvent extends Fake implements ReplicationEvent {}

void main() {
  late MockReplicationBloc mockReplicationBloc;
  late MockL10n mockL10n;

  setUpAll(() {
    registerFallbackValue(FakeReplicationEvent());
  });

  setUp(() {
    mockL10n = MockL10n();
    I.registerSingleton<L10n>(mockL10n);
  });

  tearDown(() {
    mockReplicationBloc.dispose();
    I.reset();
  });

  Widget createTestWidget(MockReplicationBloc bloc) {
    return MaterialApp(
      home: Scaffold(
        body: BlocProvider<ReplicationBloc>.value(
          value: bloc,
          child: ReplicationButton(onDone: () {}),
        ),
      ),
    );
  }

  group('ReplicationButton icon states', () {
    testWidgets('displays sync_lock icon when ReplicationAuthSuspended',
        (tester) async {
      mockReplicationBloc =
          MockReplicationBloc(const ReplicationAuthSuspended('Access issue'));

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.sync_lock), findsOneWidget);
    });

    testWidgets('displays sync_problem icon when ReplicationFailure',
        (tester) async {
      mockReplicationBloc = MockReplicationBloc(
          const ReplicationFailure({'messages': ['Error']}));

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.sync_problem_rounded), findsOneWidget);
    });

    testWidgets('displays sync icon when ReplicationDirty', (tester) async {
      mockReplicationBloc = MockReplicationBloc(ReplicationDirty());

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.sync_rounded), findsOneWidget);
    });

    testWidgets('displays refresh icon when ReplicationSuccess',
        (tester) async {
      mockReplicationBloc = MockReplicationBloc(ReplicationSuccess());

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    });

    testWidgets('displays CircularProgressIndicator when ReplicationInProgress',
        (tester) async {
      mockReplicationBloc = MockReplicationBloc(ReplicationInProgress());

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pump(); // Don't use pumpAndSettle as progress indicator animates

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
    });
  });

  group('ReplicationButton interactions', () {
    testWidgets('dispatches RplStarted on tap', (tester) async {
      mockReplicationBloc = MockReplicationBloc(ReplicationSuccess());
      when(() => mockReplicationBloc.add(any())).thenReturn(null);

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      verify(() => mockReplicationBloc.add(const RplStarted())).called(1);
    });

    testWidgets('dispatches RplStarted(all: true) on long press',
        (tester) async {
      mockReplicationBloc = MockReplicationBloc(ReplicationSuccess());
      when(() => mockReplicationBloc.add(any())).thenReturn(null);

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(InkWell));
      await tester.pumpAndSettle();

      verify(() => mockReplicationBloc.add(const RplStarted(all: true)))
          .called(1);
    });

    testWidgets('still allows tap when ReplicationAuthSuspended',
        (tester) async {
      // User should be able to retry sync even when auth is suspended
      mockReplicationBloc =
          MockReplicationBloc(const ReplicationAuthSuspended('Access issue'));
      when(() => mockReplicationBloc.add(any())).thenReturn(null);

      await tester.pumpWidget(createTestWidget(mockReplicationBloc));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      verify(() => mockReplicationBloc.add(const RplStarted())).called(1);
    });
  });
}
