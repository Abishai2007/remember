import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/blocs/tab/tab_bloc.dart';
import 'package:remem_me/blocs/tab/tab_event.dart';
import 'package:remem_me/models/box.dart';

void main() {
  group('TabBloc', () {
    late TabBloc tabBloc;

    setUp(() {
      tabBloc = TabBloc();
    });

    tearDown(() {
      tabBloc.close();
    });

    test('initial state should be uninitialized', () {
      expect(tabBloc.state.isInitialized, false);
      expect(tabBloc.state.box, VerseBox.DUE);
      expect(tabBloc.state.isBoxed, true);
    });

    test('TabInitialized should set isInitialized to true', () async {
      // Act
      tabBloc.add(const TabInitialized(VerseBox.NEW, isBoxed: true));
      
      // Wait for event to be processed
      await Future.delayed(Duration.zero);
      
      // Assert
      expect(tabBloc.state.isInitialized, true);
      expect(tabBloc.state.box, VerseBox.NEW);
      expect(tabBloc.state.isBoxed, true);
    });

    test('TabInitialized should only update box and keep other state', () async {
      // Act
      tabBloc.add(const TabInitialized(VerseBox.KNOWN));
      
      // Wait for event to be processed
      await Future.delayed(Duration.zero);
      
      // Assert
      expect(tabBloc.state.isInitialized, true);
      expect(tabBloc.state.box, VerseBox.KNOWN);
      expect(tabBloc.state.isBoxed, true); // Should remain true from initial state
    });

    test('TabUpdated should not change isInitialized state', () async {
      // First initialize
      tabBloc.add(const TabInitialized(VerseBox.NEW));
      await Future.delayed(Duration.zero);
      
      // Then update
      tabBloc.add(const TabUpdated(VerseBox.DUE));
      await Future.delayed(Duration.zero);
      
      // Assert
      expect(tabBloc.state.isInitialized, true);
      expect(tabBloc.state.box, VerseBox.DUE);
    });
  });
}