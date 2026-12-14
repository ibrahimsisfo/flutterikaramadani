import 'dart:async';
import 'package:flutter/material.dart';

const String namaToko = 'Kencana Emas';

class C {
  static const burgundy = Color(0xFF3D0F1C);
  static const wine = Color(0xFF6B1D33);
  static const gold = Color(0xFFC9A24B);
  static const paleGold = Color(0xFFF0DFA8);
  static const paper = Color(0xFFF6F3EE);
  static const ink = Color(0xFF2A1A1F);
}

void main() => runApp(const EmasApp());

class EmasApp extends StatelessWidget {
  const EmasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: namaToko,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: C.gold,
          primary: C.burgundy,
          secondary: C.gold,
          surface: C.paper,
        ),
        fontFamily: 'Roboto',
      ),
      home: const AppShell(),
    );
  }
}

// ---------- Data ----------
class Produk {
  final String nama;
  final String berat;
  final String kadar;
  final int harga;
  const Produk(this.nama, this.berat, this.kadar, this.harga);
}

// Harga hanya contoh. Ganti dengan data asli / API.
const produkList = <Produk>[
  Produk('Emas Antam', '1 gram', '24K', 1450000),
  Produk('Emas Kenanga', '5 gram', '24K', 7150000),
  Produk('Emas Cempaka', '10 gram', '24K', 14200000),
  Produk('Emas Mentari', '25 gram', '24K', 35300000),
  Produk('Cincin Polos', '3 gram', '22K', 4350000),
  Produk('Kalung Rantai', '8 gram', '22K', 11400000),
  Produk('Gelang Bangle', '12 gram', '22K', 17200000),
  Produk('Liontin Klasik', '2 gram', '18K', 2250000),
];

String rupiah(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

// ---------- Shell + Navbar ----------
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final Map<Produk, int> _keranjang = {};

  int get _jumlahBarang =>
      _keranjang.values.fold(0, (jumlah, kuantitas) => jumlah + kuantitas);

  static const _menu = ['Beranda', 'Produk', 'Kontak'];
  static const _ikon = [
    Icons.home_outlined,
    Icons.diamond_outlined,
    Icons.chat_bubble_outline
  ];

  void _tambah(Produk p) {
    setState(
        () => _keranjang.update(p, (jumlah) => jumlah + 1, ifAbsent: () => 1));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${p.nama} ${p.berat} masuk keranjang'),
        duration: const Duration(seconds: 2),
      ));
  }

  void _ubahJumlah(Produk produk, int jumlah) {
    setState(() {
      if (jumlah <= 0) {
        _keranjang.remove(produk);
      } else {
        _keranjang[produk] = jumlah;
      }
    });
  }

  void _bukaKeranjang() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => KeranjangPage(
        items: _keranjang.entries
            .map((item) => MapEntry(item.key, item.value))
            .toList(),
        onUbahJumlah: _ubahJumlah,
        onCheckout: _bukaCheckout,
      ),
    ));
  }

  void _bukaCheckout(List<MapEntry<Produk, int>> items) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CheckoutPage(
        items: items,
        onPesananSelesai: () {
          setState(_keranjang.clear);
          Navigator.of(context).popUntil((route) => route.isFirst);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pesanan berhasil dicatat.')),
          );
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final desktop = lebar >= 1024;

    final pages = <Widget>[
      HomePage(
          onTambah: _tambah, onLihatSemua: () => setState(() => _index = 1)),
      ProdukPage(onTambah: _tambah),
      const KontakPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.burgundy,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: desktop ? 32 : 16,
        title: const Row(children: [
          Icon(Icons.workspace_premium, color: C.gold),
          SizedBox(width: 10),
          Text(namaToko,
              style:
                  TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        ]),
        actions: [
          if (desktop)
            for (int i = 0; i < _menu.length; i++)
              _NavLink(
                  label: _menu[i],
                  aktif: _index == i,
                  onTap: () => setState(() => _index = i)),
          Padding(
            padding: EdgeInsets.only(right: desktop ? 24 : 8, left: 8),
            child: Badge(
              isLabelVisible: _jumlahBarang > 0,
              label: Text('$_jumlahBarang'),
              backgroundColor: C.gold,
              textColor: C.burgundy,
              child: IconButton(
                tooltip: 'Keranjang',
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: _bukaKeranjang,
              ),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              selectedIndex: _index,
              backgroundColor: Colors.white,
              indicatorColor: C.paleGold,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (int i = 0; i < _menu.length; i++)
                  NavigationDestination(icon: Icon(_ikon[i]), label: _menu[i]),
              ],
            ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool aktif;
  final VoidCallback onTap;
  const _NavLink(
      {required this.label, required this.aktif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: aktif ? C.gold : Colors.white70,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                  color: aktif ? C.gold : Colors.transparent, width: 2),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class KeranjangPage extends StatefulWidget {
  final List<MapEntry<Produk, int>> items;
  final void Function(Produk, int) onUbahJumlah;
  final void Function(List<MapEntry<Produk, int>>) onCheckout;

  const KeranjangPage({
    super.key,
    required this.items,
    required this.onUbahJumlah,
    required this.onCheckout,
  });

  @override
  State<KeranjangPage> createState() => _KeranjangPageState();
}

class _KeranjangPageState extends State<KeranjangPage> {
  late final Map<Produk, int> _items = {
    for (final item in widget.items) item.key: item.value,
  };

  int get _total => _items.entries
      .fold(0, (total, item) => total + item.key.harga * item.value);

  void _ubahJumlah(Produk produk, int jumlah) {
    setState(() {
      if (jumlah <= 0) {
        _items.remove(produk);
      } else {
        _items[produk] = jumlah;
      }
    });
    widget.onUbahJumlah(produk, jumlah);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang belanja'),
        backgroundColor: C.burgundy,
        foregroundColor: Colors.white,
      ),
      body: _items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: C.paleGold.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: C.gold.withValues(alpha: 0.5)),
                      ),
                      child: const Icon(Icons.shopping_bag_outlined,
                          size: 48, color: C.burgundy),
                    ),
                    const SizedBox(height: 20),
                    const Text('Keranjang masih kosong',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: C.burgundy)),
                    const SizedBox(height: 8),
                    const Text(
                      'Temukan emas pilihan Anda dan tambahkan ke keranjang '
                      'untuk mulai membuat pesanan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: C.burgundy,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                      ),
                      child: const Text('Jelajahi produk'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [C.burgundy, C.wine],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: C.burgundy.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: C.gold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.workspace_premium,
                            color: C.paleGold, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pilihan istimewa Anda',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(
                              '${_items.length} jenis produk • '
                              '${_items.values.fold(0, (a, b) => a + b)} barang',
                              style: const TextStyle(
                                  color: C.paleGold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                for (final item in _items.entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.paleGold),
                      boxShadow: [
                        BoxShadow(
                          color: C.ink.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [C.paleGold, C.gold],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(Icons.workspace_premium,
                                  color: C.burgundy, size: 32),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.key.nama,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                          color: C.ink)),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _InfoChip(label: item.key.berat),
                                      _InfoChip(label: item.key.kadar),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Harga satuan ${rupiah(item.key.harga)}',
                                      style: const TextStyle(
                                          color: C.wine,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus produk',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _ubahJumlah(item.key, 0),
                              icon: const Icon(Icons.delete_outline,
                                  color: C.wine),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: C.paper),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Text('Jumlah',
                                    style: TextStyle(
                                        color: Colors.black54,
                                        fontWeight: FontWeight.w600)),
                                const Spacer(),
                                Container(
                                  decoration: BoxDecoration(
                                    color: C.paper,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: C.paleGold),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Kurangi jumlah',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _ubahJumlah(
                                            item.key, item.value - 1),
                                        icon: const Icon(
                                            Icons.remove_circle_outline,
                                            size: 20),
                                      ),
                                      Text('${item.value}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800)),
                                      IconButton(
                                        tooltip: 'Tambah jumlah',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _ubahJumlah(
                                            item.key, item.value + 1),
                                        icon: const Icon(
                                            Icons.add_circle_outline,
                                            size: 20),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Total produk',
                                    style: TextStyle(
                                        color: Colors.black54, fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(rupiah(item.key.harga * item.value),
                                    style: const TextStyle(
                                        color: C.burgundy,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                _RingkasanTotal(total: _total),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: C.paleGold.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_user_outlined,
                          color: C.wine, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pesanan emas dikemas dengan aman. Ongkos kirim '
                          'dan asuransi akan dikonfirmasi oleh toko.',
                          style: TextStyle(
                              color: C.ink, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => widget.onCheckout(
                    _items.entries
                        .map((item) => MapEntry(item.key, item.value))
                        .toList(),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: C.burgundy,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Lanjut ke pemesanan',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
    );
  }
}

class _RingkasanTotal extends StatelessWidget {
  final int total;
  const _RingkasanTotal({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFFFCF5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: C.gold.withValues(alpha: 0.65)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: C.wine, size: 20),
              SizedBox(width: 8),
              Text('Ringkasan harga',
                  style: TextStyle(
                      color: C.ink, fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estimasi total produk',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 4),
              Text(rupiah(total),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: C.burgundy)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Belum termasuk ongkir dan asuransi pengiriman.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: C.paleGold.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              color: C.wine, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }
}

InputDecoration _formDecoration(String label, IconData icon, {String? hint}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: C.paleGold),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: C.wine),
    filled: true,
    fillColor: C.paper,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: C.gold, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
  );
}

class _CheckoutBanner extends StatelessWidget {
  final int jumlahBarang;
  const _CheckoutBanner({required this.jumlahBarang});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [C.burgundy, C.wine],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: C.burgundy.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: C.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    const Icon(Icons.lock_outline, color: C.paleGold, size: 24),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Checkout aman',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Lengkapi detail untuk membuat pesanan',
                        style: TextStyle(color: C.paleGold, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.verified_outlined, color: C.paleGold, size: 23),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag_outlined,
                    color: C.paleGold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('$jumlahBarang barang dalam pesanan',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutSection extends StatelessWidget {
  final String nomor;
  final IconData ikon;
  final String judul;
  final Widget child;

  const _CheckoutSection({
    required this.nomor,
    required this.ikon,
    required this.judul,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: C.paleGold),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: C.ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: C.paleGold.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(ikon, color: C.burgundy, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(judul,
                    style: const TextStyle(
                        color: C.burgundy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: C.paper,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('LANGKAH $nomor',
                    style: const TextStyle(
                        color: C.wine,
                        fontSize: 9,
                        letterSpacing: 0.4,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final bool selected;
  final Widget child;
  const _ChoiceCard({required this.selected, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? C.paleGold.withValues(alpha: 0.18) : Colors.white,
        border: Border.all(
            color: selected ? C.gold : const Color(0xFFE9E4DC),
            width: selected ? 1.4 : 1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

enum MetodePengiriman { kurir, ambilDiToko }

enum MetodePembayaran { transfer, qris, diToko }

class CheckoutPage extends StatefulWidget {
  final List<MapEntry<Produk, int>> items;
  final VoidCallback onPesananSelesai;

  const CheckoutPage({
    super.key,
    required this.items,
    required this.onPesananSelesai,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  MetodePengiriman _pengiriman = MetodePengiriman.kurir;
  MetodePembayaran _pembayaran = MetodePembayaran.transfer;

  int get _total => widget.items
      .fold(0, (total, item) => total + item.key.harga * item.value);

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  String? _wajibDiisi(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) return 'Bagian ini wajib diisi';
    return null;
  }

  void _kirimPesanan() {
    if (!_formKey.currentState!.validate()) return;
    final metodePengiriman = _pengiriman == MetodePengiriman.kurir
        ? 'Kurir dengan asuransi'
        : 'Ambil langsung di toko';
    final metodePembayaran = switch (_pembayaran) {
      MetodePembayaran.transfer => 'Transfer bank',
      MetodePembayaran.qris => 'QRIS',
      MetodePembayaran.diToko => 'Bayar langsung di toko',
    };

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Periksa pesanan Anda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${_namaController.text.trim()}'),
            Text('Telepon: ${_teleponController.text.trim()}'),
            Text('Pengiriman: $metodePengiriman'),
            Text('Pembayaran: $metodePembayaran'),
            const SizedBox(height: 8),
            Text('Total: ${rupiah(_total)}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              widget.onPesananSelesai();
            },
            style: FilledButton.styleFrom(backgroundColor: C.burgundy),
            child: const Text('Selesaikan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data pemesanan'),
        backgroundColor: C.burgundy,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CheckoutBanner(
                jumlahBarang:
                    widget.items.fold(0, (total, item) => total + item.value),
              ),
              _CheckoutSection(
                nomor: '01',
                ikon: Icons.person_outline,
                judul: 'Informasi pemesan',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _namaController,
                      decoration:
                          _formDecoration('Nama lengkap', Icons.person_outline),
                      validator: _wajibDiisi,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _teleponController,
                      decoration: _formDecoration(
                          'Nomor WhatsApp/telepon', Icons.phone_outlined),
                      keyboardType: TextInputType.phone,
                      validator: _wajibDiisi,
                      textInputAction: TextInputAction.next,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _CheckoutSection(
                nomor: '02',
                ikon: Icons.local_shipping_outlined,
                judul: 'Metode pengiriman',
                child: RadioGroup<MetodePengiriman>(
                  groupValue: _pengiriman,
                  onChanged: (value) => setState(() {
                    _pengiriman = value!;
                    if (_pembayaran == MetodePembayaran.diToko) {
                      _pembayaran = MetodePembayaran.transfer;
                    }
                  }),
                  child: Column(
                    children: [
                      _ChoiceCard(
                        selected: _pengiriman == MetodePengiriman.kurir,
                        child: const RadioListTile<MetodePengiriman>(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                          title: Text('Kurir dengan asuransi'),
                          subtitle: Text('Aman sampai ke alamat tujuan'),
                          value: MetodePengiriman.kurir,
                        ),
                      ),
                      if (_pengiriman == MetodePengiriman.kurir) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _alamatController,
                          decoration: _formDecoration(
                            'Alamat lengkap',
                            Icons.location_on_outlined,
                            hint: 'Nama jalan, nomor, kota, dan kode pos',
                          ),
                          minLines: 2,
                          maxLines: 3,
                          validator: _wajibDiisi,
                        ),
                      ],
                      const SizedBox(height: 10),
                      _ChoiceCard(
                        selected: _pengiriman == MetodePengiriman.ambilDiToko,
                        child: const RadioListTile<MetodePengiriman>(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                          title: Text('Ambil langsung di toko'),
                          subtitle: Text('Atur waktu pengambilan dengan toko'),
                          value: MetodePengiriman.ambilDiToko,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _CheckoutSection(
                nomor: '03',
                ikon: Icons.account_balance_wallet_outlined,
                judul: 'Metode pembayaran',
                child: RadioGroup<MetodePembayaran>(
                  groupValue: _pembayaran,
                  onChanged: (value) {
                    if (value == MetodePembayaran.diToko &&
                        _pengiriman != MetodePengiriman.ambilDiToko) {
                      return;
                    }
                    setState(() => _pembayaran = value!);
                  },
                  child: Column(
                    children: [
                      _ChoiceCard(
                        selected: _pembayaran == MetodePembayaran.transfer,
                        child: const RadioListTile<MetodePembayaran>(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                          title: Text('Transfer bank'),
                          subtitle: Text('Detail rekening setelah konfirmasi'),
                          value: MetodePembayaran.transfer,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ChoiceCard(
                        selected: _pembayaran == MetodePembayaran.qris,
                        child: const RadioListTile<MetodePembayaran>(
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                          title: Text('QRIS'),
                          subtitle: Text('Bayar lewat aplikasi pilihan Anda'),
                          value: MetodePembayaran.qris,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ChoiceCard(
                        selected: _pembayaran == MetodePembayaran.diToko,
                        child: RadioListTile<MetodePembayaran>(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 8),
                          title: const Text('Bayar langsung di toko'),
                          subtitle: const Text(
                              'Khusus pesanan ambil langsung di toko'),
                          value: MetodePembayaran.diToko,
                          enabled: _pengiriman == MetodePengiriman.ambilDiToko,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _RingkasanTotal(total: _total),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.paleGold.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, color: C.wine, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Data Anda digunakan untuk memproses pesanan. '
                        'Pastikan detail kontak dan alamat sudah benar.',
                        style:
                            TextStyle(color: C.ink, fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _kirimPesanan,
                style: FilledButton.styleFrom(
                  backgroundColor: C.burgundy,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.lock_outline),
                label: const Text('Konfirmasi pemesanan',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Harga yang ditampilkan adalah contoh dan dapat berubah. '
                'Konfirmasi ketersediaan serta pembayaran dengan toko sebelum transaksi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Halaman ----------
class HomePage extends StatelessWidget {
  final void Function(Produk) onTambah;
  final VoidCallback onLihatSemua;
  const HomePage(
      {super.key, required this.onTambah, required this.onLihatSemua});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const HeroCarousel(),
        const _HargaHariIni(),
        _Bagian(
          judul: 'Produk pilihan',
          aksi: TextButton(
              onPressed: onLihatSemua, child: const Text('Lihat semua produk')),
          child: ProdukGrid(
              items: produkList.take(4).toList(), onTambah: onTambah),
        ),
        const _Footer(),
      ],
    );
  }
}

class ProdukPage extends StatelessWidget {
  final void Function(Produk) onTambah;
  const ProdukPage({super.key, required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _Bagian(
          judul: 'Semua produk',
          child: ProdukGrid(items: produkList, onTambah: onTambah),
        ),
        const _Footer(),
      ],
    );
  }
}

class KontakPage extends StatelessWidget {
  const KontakPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget baris(IconData i, String judul, String isi) => ListTile(
          leading: CircleAvatar(
            backgroundColor: C.paleGold,
            child: Icon(i, color: C.burgundy),
          ),
          title:
              Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(isi),
        );

    return ListView(
      children: [
        _Bagian(
          judul: 'Hubungi kami',
          child: Container(
            constraints: const BoxConstraints(maxWidth: 560),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.paleGold),
            ),
            child: Column(children: [
              baris(Icons.chat, 'WhatsApp', '+62 812-0000-0000'),
              baris(Icons.location_on_outlined, 'Toko',
                  'Jl. Contoh No. 1, Makassar'),
              baris(
                  Icons.schedule, 'Jam buka', 'Senin–Sabtu, 09.00–17.00 WITA'),
            ]),
          ),
        ),
        const _Footer(),
      ],
    );
  }
}

// ---------- Carousel ----------
class _Slide {
  final String judul;
  final String teks;
  final IconData ikon;
  final List<Color> warna;
  const _Slide(this.judul, this.teks, this.ikon, this.warna);
}

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  static const _slides = <_Slide>[
    _Slide(
        'Emas Melati 24K',
        'Bersertifikat, siap simpan untuk jangka panjang.',
        Icons.workspace_premium,
        [C.burgundy, C.wine]),
    _Slide(
        'Perhiasan untuk hari istimewa',
        'Cincin, kalung, dan gelang 18K–22K.',
        Icons.diamond_outlined,
        [Color(0xFF4A2A0B), Color(0xFF8A5A14)]),
    _Slide(
        'Beli hari ini, kirim aman',
        'Pengiriman diasuransikan ke seluruh Indonesia.',
        Icons.local_shipping_outlined,
        [Color(0xFF14352B), Color(0xFF225C48)]),
  ];

  final _controller = PageController();
  Timer? _timer;
  int _halaman = 0;

  @override
  void initState() {
    super.initState();
    _mulaiOtomatis();
  }

  void _mulaiOtomatis() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5),
        (_) => _ke((_halaman + 1) % _slides.length));
  }

  void _ke(int i) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(i,
        duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final tinggi = lebar >= 800 ? 380.0 : 260.0;

    return SizedBox(
      height: tinggi,
      child: Stack(children: [
        PageView.builder(
          controller: _controller,
          itemCount: _slides.length,
          onPageChanged: (i) {
            setState(() => _halaman = i);
            _mulaiOtomatis();
          },
          itemBuilder: (_, i) {
            final s = _slides[i];
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: s.warna,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: lebar >= 800 ? 96 : 28),
              child: Row(children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.judul,
                          style: TextStyle(
                            color: C.paleGold,
                            fontSize: lebar >= 800 ? 40 : 26,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          )),
                      const SizedBox(height: 12),
                      Text(s.teks,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: lebar >= 800 ? 18 : 15)),
                    ],
                  ),
                ),
                if (lebar >= 560)
                  Icon(s.ikon,
                      size: lebar >= 800 ? 160 : 110,
                      color: C.gold.withValues(alpha: 0.9)),
              ]),
            );
          },
        ),
        if (lebar >= 800) ...[
          _Panah(
              kiri: true,
              onTap: () =>
                  _ke((_halaman - 1 + _slides.length) % _slides.length)),
          _Panah(
              kiri: false, onTap: () => _ke((_halaman + 1) % _slides.length)),
        ],
        Positioned(
          bottom: 14,
          left: 0,
          right: 0,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 0; i < _slides.length; i++)
              GestureDetector(
                onTap: () => _ke(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _halaman == i ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _halaman == i ? C.gold : Colors.white54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Panah extends StatelessWidget {
  final bool kiri;
  final VoidCallback onTap;
  const _Panah({required this.kiri, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: kiri ? 16 : null,
      right: kiri ? null : 16,
      child: Center(
        child: IconButton.filledTonal(
          onPressed: onTap,
          style: IconButton.styleFrom(
              backgroundColor: Colors.white24, foregroundColor: Colors.white),
          icon: Icon(kiri ? Icons.chevron_left : Icons.chevron_right),
        ),
      ),
    );
  }
}

// ---------- Komponen ----------
class _Bagian extends StatelessWidget {
  final String judul;
  final Widget child;
  final Widget? aksi;
  const _Bagian({required this.judul, required this.child, this.aksi});

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 800;
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: desktop ? 64 : 16, vertical: 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(judul,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: C.burgundy)),
          ),
          if (aksi != null) aksi!,
        ]),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

class _HargaHariIni extends StatelessWidget {
  const _HargaHariIni();

  @override
  Widget build(BuildContext context) {
    const data = [
      ('Beli (per gram)', 1450000),
      ('Jual kembali (per gram)', 1370000),
    ];
    return Container(
      color: Colors.white,
      child: _Bagian(
        judul: 'Harga emas hari ini',
        child: Wrap(spacing: 16, runSpacing: 16, children: [
          for (final d in data)
            Container(
              width: 260,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.gold),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.$1, style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 6),
                    Text(rupiah(d.$2),
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: C.ink)),
                  ]),
            ),
        ]),
      ),
    );
  }
}

class ProdukGrid extends StatelessWidget {
  final List<Produk> items;
  final void Function(Produk) onTambah;
  const ProdukGrid({super.key, required this.items, required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final kolom = c.maxWidth >= 1000
          ? 4
          : c.maxWidth >= 640
              ? 3
              : 2;
      const jarak = 14.0;
      final lebar = (c.maxWidth - jarak * (kolom - 1)) / kolom;
      return Wrap(spacing: jarak, runSpacing: jarak, children: [
        for (final p in items)
          SizedBox(width: lebar, child: _KartuProduk(p: p, onTambah: onTambah)),
      ]);
    });
  }
}

class _KartuProduk extends StatelessWidget {
  final Produk p;
  final void Function(Produk) onTambah;
  const _KartuProduk({required this.p, required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.paleGold),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 1.5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [C.paleGold, C.gold],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
                child:
                    Icon(Icons.workspace_premium, size: 52, color: C.burgundy)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${p.berat} · ${p.kadar}',
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text(rupiah(p.harga),
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: C.wine)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton.filled(
                tooltip: 'Tambah ke keranjang',
                style: IconButton.styleFrom(
                  backgroundColor: C.burgundy,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(44, 44),
                  fixedSize: const Size(48, 48),
                  shape: const CircleBorder(),
                ),
                onPressed: () => onTambah(p),
                icon: const Icon(Icons.shopping_bag_outlined, size: 22),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.burgundy,
      padding: const EdgeInsets.all(24),
      child: const Center(
        child: Text('© 2026 $namaToko. Harga dapat berubah sewaktu-waktu.',
            textAlign: TextAlign.center, style: TextStyle(color: C.paleGold)),
      ),
    );
  }
}
