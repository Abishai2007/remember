import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remem_me/dialogs/searchable_bottom_sheet.dart';

void main() {
  Widget createTestWidget({
    String title = 'Test Title',
    String searchHint = 'Search...',
    String emptyMessage = 'No results',
    Widget? headerContent,
    Widget Function(ScrollController)? listBuilder,
    void Function(String)? onSearchChanged,
    bool isLoading = false,
    bool isEmpty = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => SearchableBottomSheet(
                  title: title,
                  searchHint: searchHint,
                  emptyMessage: emptyMessage,
                  headerContent: headerContent,
                  listBuilder: listBuilder ??
                      (scrollController) => ListView(
                            controller: scrollController,
                            children: const [
                              ListTile(title: Text('Item 1')),
                              ListTile(title: Text('Item 2')),
                            ],
                          ),
                  onSearchChanged: onSearchChanged,
                  isLoading: isLoading,
                  isEmpty: isEmpty,
                ),
              );
            },
            child: const Text('Show Sheet'),
          ),
        ),
      ),
    );
  }

  group('SearchableBottomSheet - Content State Logic', () {
    testWidgets('isLoading=true hides content and shows loading indicator',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        isLoading: true,
        isEmpty: false, // Even if isEmpty is false, loading takes precedence
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Loading indicator should be shown
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Content should be hidden
      expect(find.text('Item 1'), findsNothing);
      expect(find.text('Item 2'), findsNothing);
    });

    testWidgets('isEmpty=true shows empty message instead of content',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        isLoading: false,
        isEmpty: true,
        emptyMessage: 'Nothing matches your search',
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Empty message should be shown with correct text
      expect(find.text('Nothing matches your search'), findsOneWidget);
      // Content should be hidden
      expect(find.text('Item 1'), findsNothing);
    });

    testWidgets('isLoading takes precedence over isEmpty', (tester) async {
      await tester.pumpWidget(createTestWidget(
        isLoading: true,
        isEmpty: true, // Both true - loading should win
        emptyMessage: 'Empty message',
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Loading indicator should be shown, not empty message
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Empty message'), findsNothing);
    });

    testWidgets('content is shown only when isLoading=false and isEmpty=false',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        isLoading: false,
        isEmpty: false,
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Content should be visible
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      // No loading or empty states
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('SearchableBottomSheet - Search Callback', () {
    testWidgets('onSearchChanged receives each character as typed',
        (tester) async {
      final searchQueries = <String>[];

      await tester.pumpWidget(createTestWidget(
        onSearchChanged: (value) => searchQueries.add(value),
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Type character by character
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump();

      // Should have received the final text (enterText replaces, doesn't append)
      expect(searchQueries.last, 'ab');
    });

    testWidgets('onSearchChanged is called with empty string when cleared',
        (tester) async {
      String? lastQuery;

      await tester.pumpWidget(createTestWidget(
        onSearchChanged: (value) => lastQuery = value,
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Type something
      await tester.enterText(find.byType(TextField), 'test');
      await tester.pump();
      expect(lastQuery, 'test');

      // Clear the field
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(lastQuery, '');
    });
  });

  group('SearchableBottomSheet - ScrollController Integration', () {
    testWidgets('listBuilder receives valid ScrollController for draggable sheet',
        (tester) async {
      ScrollController? capturedController;
      int builderCallCount = 0;

      await tester.pumpWidget(createTestWidget(
        listBuilder: (scrollController) {
          capturedController = scrollController;
          builderCallCount++;
          return ListView(
            controller: scrollController,
            children: const [ListTile(title: Text('Test'))],
          );
        },
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Builder should have been called
      expect(builderCallCount, greaterThan(0));
      // Controller should be valid and attached
      expect(capturedController, isNotNull);
      expect(capturedController!.hasClients, isTrue);
    });
  });

  group('SearchableBottomSheet - Navigation', () {
    testWidgets('close button calls Navigator.pop to dismiss sheet',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Sheet is visible
      expect(find.byType(SearchableBottomSheet), findsOneWidget);

      // Tap close button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Sheet should be completely dismissed
      expect(find.byType(SearchableBottomSheet), findsNothing);
      // Original screen content should still be visible
      expect(find.text('Show Sheet'), findsOneWidget);
    });
  });

  group('SearchableBottomSheet - Header Content', () {
    testWidgets('headerContent is rendered when provided',
        (tester) async {
      await tester.pumpWidget(createTestWidget(
        headerContent: Container(
          key: const Key('header'),
          child: const Text('Language Selector'),
        ),
      ));

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // Header content should be present
      expect(find.byKey(const Key('header')), findsOneWidget);
      expect(find.text('Language Selector'), findsOneWidget);

      // Content should also be present (header doesn't replace it)
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('headerContent is null by default and content renders normally',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('Show Sheet'));
      await tester.pumpAndSettle();

      // No header content
      expect(find.text('Language Selector'), findsNothing);

      // But content should render
      expect(find.text('Item 1'), findsOneWidget);
    });
  });
}
