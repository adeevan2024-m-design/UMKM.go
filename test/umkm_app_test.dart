import 'package:flutter_test/flutter_test.dart';
import 'package:umkm_go/main.dart';

void main() {
  testWidgets('requires Supabase configuration instead of demo login', (
    tester,
  ) async {
    await tester.pumpWidget(const UmkmGoApp());

    expect(find.text('Hubungkan layanan usaha'), findsOneWidget);
    expect(find.text('Konfigurasi build'), findsOneWidget);
    expect(find.text('Masuk ke UMKM.go'), findsNothing);
    expect(find.textContaining('akun demo'), findsOneWidget);
  });

  testWidgets('shows backend initialization errors', (tester) async {
    await tester.pumpWidget(
      const UmkmGoApp(backendStartupError: 'Supabase gagal diinisialisasi.'),
    );

    expect(find.text('Hubungkan layanan usaha'), findsOneWidget);
    expect(find.text('Supabase gagal diinisialisasi.'), findsOneWidget);
  });
}
