import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/box/verse_tile.dart';
import 'package:repository/repository.dart';

import '../../shared_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  setUpAll(() {
    // Register fallback values
    registerFallbackValue(const Locale('en'));
  });
  
  late MockSettings mockSettings;
  late MockCurrentAccount mockCurrentAccount;
  late MockL10n mockL10n;
  
  setUp(() {
    mockSettings = MockSettings();
    mockCurrentAccount = MockCurrentAccount();
    mockL10n = MockL10n();
    
    // Clear any existing registrations
    I.reset();
    
    // Register all required mocks
    I.registerSingleton<Settings>(mockSettings);
    I.registerSingleton<CurrentAccount>(mockCurrentAccount);
    I.registerSingleton<L10n>(mockL10n);
    
    // Setup mock behaviors
    when(() => mockSettings.getBool(any())).thenReturn(false);
    when(() => mockSettings.getDouble(any())).thenReturn(1.0);
    when(() => mockSettings.getInt(any())).thenReturn(0);
  });
  
  tearDown(() {
    I.reset();
  });
  
  group('VerseTile Height Calculation', () {
    test('should calculate correct height for verse with source and topic', () {
      final verse = Verse(
        'John 3:16', 
        'For God so loved the world',
        source: 'NIV',
        topic: 'Salvation',
        tags: {1: 'love', 2: 'salvation'},
        accountId: 1,
      );
      
      // Test with different text scale factors
      expect(VerseTile.verseHeight(1.0, verse), 9.0 + 23.0 + 20.0 + 17.0); // Full size
      expect(VerseTile.verseHeight(1.5, verse), 9.0 + 35.0 + 30.0 + 26.0); // Scaled up
      expect(VerseTile.verseHeight(0.5, verse), 9.0 + 12.0 + 10.0 + 9.0); // Scaled down
    });
    
    test('should calculate correct height for verse without source and topic', () {
      final verse = Verse(
        'John 3:16', 
        'For God so loved the world',
        source: null,
        topic: null,
        tags: {},
        accountId: 1,
      );
      
      // Test with different text scale factors
      expect(VerseTile.verseHeight(1.0, verse), 14.0 + 23.0 + 20.0); // Reduced size
      expect(VerseTile.verseHeight(1.5, verse), 14.0 + 35.0 + 30.0); // Scaled up
      expect(VerseTile.verseHeight(0.5, verse), 14.0 + 12.0 + 10.0); // Scaled down
    });
    
    test('should calculate correct height for verse with empty source and topic but with tags', () {
      final verse = Verse(
        'John 3:16', 
        'For God so loved the world',
        source: '',
        topic: '',
        tags: {1: 'love'},
        accountId: 1,
      );
      
      // This should use reduced size since source AND topic are empty
      // The logic is: ((source empty AND topic empty) OR tags empty) => reduced
      expect(VerseTile.verseHeight(1.0, verse), 14.0 + 23.0 + 20.0);
    });
    
    test('should use ceiling for scaled values', () {
      final verse = Verse(
        'John 3:16', 
        'For God so loved the world',
        source: 'NIV',
        topic: 'Salvation',
        tags: {1: 'love'},
        accountId: 1,
      );
      
      // Test that fractional values are properly ceiled
      // For scale 1.1: (23.0 * 1.1) = 25.3 -> ceil = 26.0
      expect(VerseTile.verseHeight(1.1, verse), 
        9.0 + (23.0 * 1.1).ceilToDouble() + 
        (20.0 * 1.1).ceilToDouble() + 
        (17.0 * 1.1).ceilToDouble());
    });
  });
  
  group('VerseTile Widget', () {
    Widget createTestWidget(Verse verse, {double? height}) {
      return MaterialApp(
        home: Scaffold(
          body: VerseTile(
            verse: verse,
            height: height ?? 100.0,
            onTap: () {},
            onLongPress: () {},
            selected: false,
          ),
        ),
      );
    }
    
    testWidgets('should render with required height parameter', (WidgetTester tester) async {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world',
        source: 'NIV',
        topic: 'Salvation',
        accountId: 1,
      );
      
      await tester.pumpWidget(createTestWidget(verse, height: 80.0));
      
      // Verify the SizedBox has the correct height
      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(sizedBox.height, 80.0);
    });
    
    testWidgets('should render ListTile with proper structure', (WidgetTester tester) async {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world',
        source: 'NIV',
        topic: 'Salvation',
        accountId: 1,
      );
      
      await tester.pumpWidget(createTestWidget(verse));
      
      // Verify ListTile exists
      expect(find.byType(ListTile), findsOneWidget);
      
      // Verify Column structure exists
      expect(find.byType(Column), findsWidgets);
      
      // Verify the widget tree structure is intact - there should be at least one Expanded
      expect(find.byType(Expanded), findsWidgets);
    });
    
    testWidgets('should handle tap and long press callbacks', (WidgetTester tester) async {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world',
        accountId: 1,
      );
      
      bool tapped = false;
      bool longPressed = false;
      
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: VerseTile(
            verse: verse,
            height: 100.0,
            onTap: () => tapped = true,
            onLongPress: () => longPressed = true,
            selected: false,
          ),
        ),
      ));
      
      // Test tap
      await tester.tap(find.byType(ListTile));
      expect(tapped, true);
      
      // Test long press
      await tester.longPress(find.byType(ListTile));
      expect(longPressed, true);
    });
    
    testWidgets('should apply selected state correctly', (WidgetTester tester) async {
      final verse = Verse(
        'John 3:16',
        'For God so loved the world',
        accountId: 1,
      );
      
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: VerseTile(
            verse: verse,
            height: 100.0,
            onTap: () {},
            onLongPress: () {},
            selected: true,
          ),
        ),
      ));
      
      // Verify ListTile has selected property set
      final listTile = tester.widget<ListTile>(find.byType(ListTile));
      expect(listTile.selected, true);
    });
  });
}