import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umkm_go/main.dart';
import 'package:umkm_go/screens/umkm_screens.dart';

void main() {
  testWidgets('login demo membuka dashboard dan tab kasir', (tester) async {
    await _signIn(tester, 'pemilik@contoh.id');

    expect(find.text('Omzet penjualan hari ini'), findsOneWidget);
    await tester.tap(find.text('Kasir'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih barang'), findsOneWidget);
    expect(find.text('Biji Kopi Arabika Gayo'), findsOneWidget);
  });

  testWidgets('pemilik dapat mengganti cabang aktif dari dashboard', (
    tester,
  ) async {
    await _signIn(tester, 'pemilik@contoh.id');

    await tester.tap(find.byTooltip('Pilih cabang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cabang Selatan'));
    await tester.pumpAndSettle();

    expect(find.text('Kopi & Sembako • Cabang Selatan'), findsOneWidget);
  });

  testWidgets('keranjang POS menghitung total dan menerima pembayaran campuran',
      (tester) async {
    await _signIn(tester, 'kasir@contoh.id');
    await tester.tap(find.text('Kasir'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah Biji Kopi Arabika Gayo'));
    await tester.pumpAndSettle();
    final payButton = find.text('Bayar Rp 160.950');
    await tester.drag(find.byType(PosScreen), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(payButton);
    await tester.pumpAndSettle();
    expect(payButton, findsOneWidget);
    await tester.tap(payButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Campuran'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan & posting jurnal'), findsOneWidget);
    await tester.tap(find.text('Simpan & posting jurnal'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Nota tersimpan • pembayaran Campuran • jurnal penjualan dibuat.',
      ),
      findsOneWidget,
    );
  });
}

Future<void> _signIn(WidgetTester tester, String email) async {
  await tester.pumpWidget(const UmkmGoApp());
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text('Masuk ke UMKM.go'),
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Masuk ke UMKM.go'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), 'contoh123');
  await tester.scrollUntilVisible(
    find.text('Masuk ke dashboard'),
    220,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.text('Masuk ke dashboard'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Masuk ke dashboard'));
  await tester.pumpAndSettle();
}
