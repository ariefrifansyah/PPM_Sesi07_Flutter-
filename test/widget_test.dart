import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:nusa_kampus/app.dart';
import 'package:nusa_kampus/config/dependencies.dart';

void main() {
  testWidgets('NusaKampus menampilkan navigasi utama',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const AppDependencies(
        child: NusaKampusApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Pengumuman'), findsOneWidget);
  });
}
