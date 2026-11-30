import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cinebox_flutter/domain/entities/movie.dart';
import 'package:cinebox_flutter/domain/entities/snack_item.dart';
import 'package:cinebox_flutter/main.dart';
import 'package:cinebox_flutter/presentation/providers/movie_provider.dart';
import 'package:cinebox_flutter/presentation/providers/snack_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CRUD List Film via MovieListNotifier', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // 1. READ initial movies
    final initial = await container.read(movieListProvider.future);
    expect(initial.length, 15);

    // 2. CREATE new movie
    const newMovie = Movie(
      id: 'test-mov-99',
      title: 'Film Uji Admin',
      director: 'Sutradara Uji',
      year: 2026,
      genre: 'Aksi',
      duration: 125,
      mood: MoodType.adrenalin,
      status: MovieStatus.now_showing,
      format: 'IMAX',
      cinema: 'Cinema XXI',
      priority: true,
      palette: ['#F59E0B', '#78350F', '#1C1917'],
      synopsis: 'Sinopsis uji',
      watchPlan: 'Rencana uji',
      companions: ['Admin'],
    );
    await container.read(movieListProvider.notifier).addMovie(newMovie);
    var current = container.read(movieListProvider).value!;
    expect(current.any((m) => m.id == 'test-mov-99'), isTrue);

    // 3. UPDATE movie
    final updatedMovie = newMovie.copyWith(
      title: 'Film Uji Admin Edited',
      status: MovieStatus.watchlist,
    );
    await container.read(movieListProvider.notifier).updateMovie(updatedMovie);
    current = container.read(movieListProvider).value!;
    final found = current.firstWhere((m) => m.id == 'test-mov-99');
    expect(found.title, 'Film Uji Admin Edited');
    expect(found.status, MovieStatus.watchlist);

    // 4. DELETE movie
    await container.read(movieListProvider.notifier).deleteMovie('test-mov-99');
    current = container.read(movieListProvider).value!;
    expect(current.any((m) => m.id == 'test-mov-99'), isFalse);
  });

  test('CRUD Makanan & Stok via SnackItemsNotifier', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // 1. READ initial snacks
    final initial = await container.read(snackItemsProvider.future);
    expect(initial.length, 14);

    // 2. CREATE new snack
    const newSnack = SnackItem(
      id: 'test-snk-99',
      name: 'Burger Bioskop Spesial',
      category: 'Makanan',
      size: 'Large',
      price: 55000,
      stock: 15,
      emoji: '🍔',
      popular: true,
      description: 'Burger daging sapi panggang',
    );
    await container.read(snackItemsProvider.notifier).addItem(newSnack);
    var current = container.read(snackItemsProvider).value!;
    expect(current.any((s) => s.id == 'test-snk-99'), isTrue);

    // 3. UPDATE snack & ADJUST STOCK
    await container.read(snackItemsProvider.notifier).adjustStock('test-snk-99', 10);
    await container.read(snackItemsProvider.notifier).adjustStock('test-snk-99', -3);
    current = container.read(snackItemsProvider).value!;
    var found = current.firstWhere((s) => s.id == 'test-snk-99');
    expect(found.stock, 22);

    await container
        .read(snackItemsProvider.notifier)
        .updateItem(found.copyWith(name: 'Burger Bioskop Double', price: 65000));
    current = container.read(snackItemsProvider).value!;
    found = current.firstWhere((s) => s.id == 'test-snk-99');
    expect(found.name, 'Burger Bioskop Double');
    expect(found.price, 65000);

    // 4. DELETE snack
    await container.read(snackItemsProvider.notifier).deleteItem('test-snk-99');
    current = container.read(snackItemsProvider).value!;
    expect(current.any((s) => s.id == 'test-snk-99'), isFalse);
  });

  testWidgets('UI Responsive Test: Desktop (1440x900) dan Mobile (390x844)',
      (WidgetTester tester) async {
    // 1. Desktop Web Viewport
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const ProviderScope(child: CineBoxApp()));
    await tester.pumpAndSettle();

    expect(find.text('CineBox Admin'), findsOneWidget);
    expect(find.text('List Film'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Tiket'), findsOneWidget);
    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Putar Film'), findsNothing);

    // 2. Mobile Viewport - pindah tab tanpa overflow
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Makanan'));
    await tester.pumpAndSettle();
    expect(find.text('Menu & Manajemen Stok Bioskop'), findsOneWidget);

    await tester.tap(find.text('Tiket'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi & Daftar Tiket'), findsOneWidget);

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Peta Kursi Favoritmu'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
  });
}
