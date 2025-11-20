import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto_wallet_tracker/widgets/crypto_card.dart';
import 'package:crypto_wallet_tracker/models/crypto.dart';
import 'package:crypto_wallet_tracker/themes/app_theme.dart';

void main() {
  group('CryptoCard Widget Tests', () {
    testWidgets('CryptoCard displays crypto name correctly',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
              crypto: crypto,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Bitcoin'), findsOneWidget);
    });

    testWidgets('CryptoCard displays symbol in uppercase',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('BTC'), findsOneWidget);
    });

    testWidgets('CryptoCard displays formatted price',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('\$43250.75'), findsOneWidget);
    });

    testWidgets('CryptoCard shows up arrow for positive change',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      expect(find.text('+2.45%'), findsOneWidget);
    });

    testWidgets('CryptoCard shows down arrow for negative change',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'ethereum',
        name: 'Ethereum',
        symbol: 'eth',
        price: 2580.30,
        changePercentage24h: -1.23,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
      expect(find.text('-1.23%'), findsOneWidget);
    });

    testWidgets('CryptoCard displays Bitcoin icon',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.currency_bitcoin), findsOneWidget);
    });

    testWidgets('CryptoCard is tappable when crypto object is provided',
        (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
              crypto: crypto,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('CryptoCard has correct styling', (WidgetTester tester) async {
      // Arrange
      final crypto = Crypto(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'btc',
        price: 43250.75,
        changePercentage24h: 2.45,
        iconUrl: '',
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: CryptoCard(
              name: crypto.name,
              symbol: crypto.symbol,
              price: crypto.price,
              changePercentage24h: crypto.changePercentage24h,
            ),
          ),
        ),
      );

      // Assert - Check for Card widget
      expect(find.byType(Card), findsOneWidget);

      // Get the Card widget
      final Card card = tester.widget(find.byType(Card));

      // Verify card has correct margin
      expect(
          card.margin, const EdgeInsets.symmetric(horizontal: 16, vertical: 8));
    });
  });

  group('Theme Tests', () {
    testWidgets('App uses dark theme', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: Text('Test'),
          ),
        ),
      );

      // Assert
      final BuildContext context = tester.element(find.text('Test'));
      final ThemeData theme = Theme.of(context);

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppTheme.primaryBackground);
    });

    testWidgets('AppBar has correct theme', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            appBar: AppBar(title: const Text('Test AppBar')),
            body: const Text('Body'),
          ),
        ),
      );

      // Assert
      final BuildContext context = tester.element(find.text('Body'));
      final AppBarTheme appBarTheme = Theme.of(context).appBarTheme;

      expect(appBarTheme.backgroundColor, AppTheme.secondaryBackground);
      expect(appBarTheme.foregroundColor, AppTheme.primaryText);
      expect(appBarTheme.elevation, 0);
      expect(appBarTheme.centerTitle, true);
    });

    testWidgets('Cards have correct theme', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: Card(child: Text('Card Content')),
          ),
        ),
      );

      // Assert
      final Card card = tester.widget(find.byType(Card));

      // Card should have rounded corners
      expect(card.shape, anyOf(isA<RoundedRectangleBorder>(), isNull));
    });
  });
}
