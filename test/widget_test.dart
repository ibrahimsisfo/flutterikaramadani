import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toko_emas/main.dart';

const produkUji = Produk('Emas Kenanga', '1 gram', '24K', 1450000);

void aturLayarPonsel(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('menampilkan nama toko', (tester) async {
    await tester.pumpWidget(const EmasApp());
    expect(find.text(namaToko), findsOneWidget);
  });

  testWidgets('keranjang memperbarui jumlah dan checkout memakai jumlah baru',
      (tester) async {
    aturLayarPonsel(tester);
    List<MapEntry<Produk, int>>? checkoutItems;
    await tester.pumpWidget(MaterialApp(
      home: KeranjangPage(
        items: const [MapEntry(produkUji, 1)],
        onUbahJumlah: (_, __) {},
        onCheckout: (items) => checkoutItems = items,
      ),
    ));

    await tester.tap(find.byTooltip('Tambah jumlah'));
    await tester.pump();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('Rp 2.900.000'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('Lanjut ke pemesanan'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Lanjut ke pemesanan'));
    expect(checkoutItems!.single.value, 2);
  });

  testWidgets(
      'checkout menyediakan metode pemesanan dan mewajibkan data pemesan',
      (tester) async {
    aturLayarPonsel(tester);
    var pesananSelesai = false;
    await tester.pumpWidget(MaterialApp(
      home: CheckoutPage(
        items: const [MapEntry(produkUji, 1)],
        onPesananSelesai: () => pesananSelesai = true,
      ),
    ));

    await tester.ensureVisible(find.text('Ambil langsung di toko'));
    await tester.ensureVisible(find.text('Transfer bank'));
    expect(find.text('Transfer bank'), findsOneWidget);
    await tester.ensureVisible(find.text('QRIS'));
    expect(find.text('QRIS'), findsOneWidget);
    await tester.ensureVisible(find.text('Bayar langsung di toko'));
    expect(find.text('Bayar langsung di toko'), findsOneWidget);

    await tester.ensureVisible(find.text('Konfirmasi pemesanan'));
    await tester.tap(find.text('Konfirmasi pemesanan'));
    await tester.pump();

    expect(find.text('Bagian ini wajib diisi'), findsNWidgets(3));
    expect(pesananSelesai, isFalse);
  });

  testWidgets(
      'checkout menampilkan rincian pilihan sebelum menyelesaikan pesanan',
      (tester) async {
    aturLayarPonsel(tester);
    var pesananSelesai = false;
    await tester.pumpWidget(MaterialApp(
      home: CheckoutPage(
        items: const [MapEntry(produkUji, 1)],
        onPesananSelesai: () => pesananSelesai = true,
      ),
    ));

    await tester.enterText(find.byType(TextFormField).at(0), 'Dewi');
    await tester.enterText(find.byType(TextFormField).at(1), '08123456789');
    await tester.enterText(
        find.byType(TextFormField).at(2), 'Jl. Melati No. 5');
    await tester.ensureVisible(find.text('Konfirmasi pemesanan'));
    await tester.tap(find.text('Konfirmasi pemesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Periksa pesanan Anda'), findsOneWidget);
    expect(find.text('Pengiriman: Kurir dengan asuransi'), findsOneWidget);
    expect(find.text('Pembayaran: Transfer bank'), findsOneWidget);
    expect(find.text('Total: Rp 1.450.000'), findsOneWidget);

    await tester.tap(find.text('Selesaikan'));
    await tester.pumpAndSettle();
    expect(pesananSelesai, isTrue);
  });
}
