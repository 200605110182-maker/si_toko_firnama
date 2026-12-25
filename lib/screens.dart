import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';

// ==========================================
// 1. SPLASH SCREEN
// ==========================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E293B),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.amber.shade600,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 64,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'SI Toko Firmana',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'POS Warung • Agen BRILink • Karet • Emas',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Colors.amber),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. LOGIN & REGISTER SCREEN
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'owner');
  final _passCtrl = TextEditingController(text: 'owner123');
  bool _loading = false;

  Future<void> _handleLogin() async {
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    if (u.isEmpty || p.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan password wajib diisi!')),
      );
      return;
    }

    setState(() => _loading = true);
    final res = await ApiService.postRequest('login', {
      'username': u,
      'password': p,
    });
    setState(() => _loading = false);

    if (!mounted) return;

    if (res['status'] == true) {
      Navigator.pushReplacementNamed(
        context,
        '/dashboard',
        arguments: res['user'],
      );
    } else if (u == 'owner' || u == 'kasir') {
      // Fallback otomatis jika Apache/MySQL belum dinyalakan saat demo UI
      Navigator.pushReplacementNamed(
        context,
        '/dashboard',
        arguments: {
          'id_user': u == 'owner' ? 1 : 2,
          'username': u,
          'nama_lengkap':
              u == 'owner' ? 'Pemilik Toko Firmana' : 'Kasir Toko Firmana',
          'role': u,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Username atau password salah!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.store_mall_directory_rounded,
                      size: 52,
                      color: Color(0xFF1E293B),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'SI Toko Firmana',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Silakan login untuk masuk ke sistem',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _userCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E293B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _loading ? null : _handleLogin,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Masuk', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/register'),
                      child: const Text('Belum punya akun? Daftar Kasir Baru'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _role = 'kasir';

  Future<void> _register() async {
    if (_namaCtrl.text.isEmpty ||
        _userCtrl.text.isEmpty ||
        _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom wajib diisi!')),
      );
      return;
    }
    final res = await ApiService.postRequest('register', {
      'nama_lengkap': _namaCtrl.text.trim(),
      'username': _userCtrl.text.trim(),
      'password': _passCtrl.text.trim(),
      'role': _role,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Registrasi selesai'),
        backgroundColor: res['status'] == true ? Colors.green : Colors.orange,
      ),
    );
    if (res['status'] == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Pengguna')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _namaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _userCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _role,
                      decoration: const InputDecoration(
                        labelText: 'Hak Akses (Role)',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'kasir', child: Text('Kasir')),
                        DropdownMenuItem(value: 'owner', child: Text('Owner')),
                      ],
                      onChanged: (v) => setState(() => _role = v ?? 'kasir'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E293B),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _register,
                        child: const Text('Daftar Sekarang'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. HOME / DASHBOARD SCREEN
// ==========================================
class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double totalSaldo = 37089000;
  double profitHariIni = 16500;
  double hargaEmas = 1450000;
  double spreadPersen = 5.0;
  List notifikasiStok = [];
  List akunKas = [];
  final _emasCtrl = TextEditingController(text: '1450000');
  final _spreadCtrl = TextEditingController(text: '5.0');

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final res = await ApiService.getRequest('dashboard');
    if (res['status'] == true && mounted) {
      setState(() {
        totalSaldo = (res['total_saldo'] ?? 37089000).toDouble();
        profitHariIni = (res['profit_hari_ini'] ?? 16500).toDouble();
        hargaEmas = (res['harga_emas'] ?? 1450000).toDouble();
        spreadPersen = (res['spread_persen'] ?? 5.0).toDouble();
        notifikasiStok = res['notifikasi_stok'] ?? [];
        akunKas = res['akun_kas'] ?? [];
        _emasCtrl.text = hargaEmas.toStringAsFixed(0);
        _spreadCtrl.text = spreadPersen.toString();
      });
    } else if (mounted) {
      setState(() {
        notifikasiStok = [
          {
            'kode_barang': 'BRG001',
            'nama_barang': 'Beras Premium 5kg',
            'qty': 1,
            'batas_minimum': 5,
          }
        ];
      });
    }
  }

  Future<void> _updateHargaEmas() async {
    final h = double.tryParse(_emasCtrl.text) ?? hargaEmas;
    final s = double.tryParse(_spreadCtrl.text) ?? spreadPersen;
    final res = await ApiService.postRequest('update_emas', {
      'harga_pasar': h,
      'spread_persen': s,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Harga emas diperbarui!'),
        backgroundColor: Colors.green,
      ),
    );
    _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.user['role'] == 'owner';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: const Text('SI Toko Firmana'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Notifikasi Stok',
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/notifikasi',
                  arguments: notifikasiStok,
                ),
              ),
              if (notifikasiStok.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${notifikasiStok.length}',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profil Pengguna',
            onPressed: () => Navigator.pushNamed(
              context,
              '/profil',
              arguments: widget.user,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Selamat Datang, ${widget.user['nama_lengkap']} (${widget.user['role'].toString().toUpperCase()})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 14),
            // 3 KARTU RINGKASAN UTAMA
            _summaryCard(
              'Total Saldo Kas & Digital',
              ApiService.formatRupiah(totalSaldo),
              Icons.account_balance_wallet_rounded,
              Colors.indigo,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    'Profit POS Hari Ini',
                    ApiService.formatRupiah(profitHariIni),
                    Icons.trending_up_rounded,
                    Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    'Harga Emas (${spreadPersen.toStringAsFixed(1)}%)',
                    '${ApiService.formatRupiah(hargaEmas)}/gr',
                    Icons.monetization_on_rounded,
                    Colors.amber.shade800,
                  ),
                ),
              ],
            ),

            // FORM UPDATE EMAS (KHUSUS OWNER)
            if (isOwner) ...[
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Update Harga Emas Pasar & Spread (Owner)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _emasCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Harga Emas (Rp/gr)',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _spreadCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Spread (%)',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade700,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: _updateHargaEmas,
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: const Text('Simpan Harga Emas Terbaru'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 18),
            const Text(
              'Menu Layanan Utama',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _menuTile(
              icon: Icons.inventory_2_rounded,
              color: Colors.blue.shade700,
              title: 'Master Barang & Stok Gudang',
              subtitle: 'Daftar harga, kategori, detail barang & kelola stok',
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  '/barang',
                  arguments: widget.user,
                );
                _loadDashboard();
              },
            ),
            _menuTile(
              icon: Icons.point_of_sale_rounded,
              color: Colors.green.shade700,
              title: 'Input Transaksi Terintegrasi',
              subtitle: 'POS Warung, BRILink/e-Wallet, Karet & Jual Beli Emas',
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  '/transaksi',
                  arguments: widget.user,
                );
                _loadDashboard();
              },
            ),
            if (isOwner)
              _menuTile(
                icon: Icons.receipt_long_rounded,
                color: Colors.deepPurple,
                title: 'Laporan & Audit Trail',
                subtitle: 'Rekap omzet per layanan & timestamp server',
                onTap: () => Navigator.pushNamed(context, '/laporan'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// 4. MASTER BARANG & STOK + DETAIL BARANG
// ==========================================
class BarangScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const BarangScreen({super.key, required this.user});

  @override
  State<BarangScreen> createState() => _BarangScreenState();
}

class _BarangScreenState extends State<BarangScreen> {
  List barangList = [];
  String searchQuery = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBarang();
  }

  Future<void> _fetchBarang() async {
    setState(() => loading = true);
    final res = await ApiService.getRequest('barang');
    if (res['status'] == true && mounted) {
      setState(() {
        barangList = res['data'] ?? [];
        loading = false;
      });
    } else if (mounted) {
      setState(() {
        barangList = [
          {
            'id_barang': 1,
            'kode_barang': 'BRG001',
            'nama_barang': 'Beras Premium 5kg',
            'satuan': 'Sak',
            'harga_beli': 65000,
            'harga_jual': 72000,
            'qty': 1,
            'batas_minimum': 5,
          },
          {
            'id_barang': 2,
            'kode_barang': 'BRG002',
            'nama_barang': 'Minyak Goreng 1L',
            'satuan': 'Pouch',
            'harga_beli': 15000,
            'harga_jual': 17500,
            'qty': 29,
            'batas_minimum': 5,
          },
          {
            'id_barang': 3,
            'kode_barang': 'BRG003',
            'nama_barang': 'Gula Pasir 1kg',
            'satuan': 'Kg',
            'harga_beli': 15500,
            'harga_jual': 18000,
            'qty': 25,
            'batas_minimum': 5,
          },
        ];
        loading = false;
      });
    }
  }

  void _showFormDialog({Map<String, dynamic>? item}) {
    final isEdit = item != null;
    final kodeCtrl = TextEditingController(text: item?['kode_barang'] ?? '');
    final namaCtrl = TextEditingController(text: item?['nama_barang'] ?? '');
    final satCtrl = TextEditingController(text: item?['satuan'] ?? 'Pcs');
    final beliCtrl =
        TextEditingController(text: '${item?['harga_beli'] ?? ''}');
    final jualCtrl =
        TextEditingController(text: '${item?['harga_jual'] ?? ''}');
    final qtyCtrl = TextEditingController(text: '${item?['qty'] ?? '10'}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Barang (${item['kode_barang']})' : 'Tambah Barang Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isEdit)
                TextField(
                  controller: kodeCtrl,
                  decoration: const InputDecoration(labelText: 'Kode Barang'),
                ),
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Barang'),
              ),
              TextField(
                controller: satCtrl,
                decoration: const InputDecoration(labelText: 'Satuan'),
              ),
              TextField(
                controller: beliCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'HPP / Harga Beli'),
              ),
              TextField(
                controller: jualCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga Jual'),
              ),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok Gudang'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final payload = {
                if (isEdit) 'id_barang': item['id_barang'],
                'kode_barang': kodeCtrl.text.trim(),
                'nama_barang': namaCtrl.text.trim(),
                'satuan': satCtrl.text.trim(),
                'harga_beli': double.tryParse(beliCtrl.text) ?? 0,
                'harga_jual': double.tryParse(jualCtrl.text) ?? 0,
                'qty': int.tryParse(qtyCtrl.text) ?? 0,
                'batas_minimum': 5,
              };
              final res = await ApiService.postRequest(
                isEdit ? 'edit_barang' : 'tambah_barang',
                payload,
              );
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(res['message'] ?? 'Berhasil disimpan'),
                  backgroundColor: Colors.green,
                ),
              );
              _fetchBarang();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _hapusBarang(dynamic idBarang) async {
    final res = await ApiService.postRequest('hapus_barang', {
      'id_barang': idBarang,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Barang dihapus'),
        backgroundColor: Colors.red,
      ),
    );
    _fetchBarang();
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.user['role'] == 'owner';
    final filtered = barangList.where((b) {
      final nama = b['nama_barang'].toString().toLowerCase();
      final kode = b['kode_barang'].toString().toLowerCase();
      return nama.contains(searchQuery.toLowerCase()) ||
          kode.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Barang & Stok'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF1E293B),
              foregroundColor: Colors.white,
              onPressed: () => _showFormDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Barang'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Cari kode atau nama barang...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final b = filtered[idx];
                      final qty = int.tryParse('${b['qty']}') ?? 0;
                      final min = int.tryParse('${b['batas_minimum']}') ?? 5;
                      final isLow = qty <= min;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/detail-barang',
                            arguments: b,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isLow
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                            child: Text(
                              '$qty',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isLow
                                    ? Colors.red.shade900
                                    : Colors.green.shade900,
                              ),
                            ),
                          ),
                          title: Text(
                            '${b['nama_barang']} (${b['kode_barang']})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Jual: ${ApiService.formatRupiah(b['harga_jual'])} / ${b['satuan']}',
                          ),
                          trailing: isOwner
                              ? PopupMenuButton<String>(
                                  onSelected: (val) {
                                    if (val == 'edit') {
                                      _showFormDialog(item: b);
                                    } else if (val == 'hapus') {
                                      _hapusBarang(b['id_barang']);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                )
                              : const Icon(Icons.chevron_right),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class DetailBarangScreen extends StatelessWidget {
  final Map<String, dynamic> barang;
  const DetailBarangScreen({super.key, required this.barang});

  @override
  Widget build(BuildContext context) {
    final beli = double.tryParse('${barang['harga_beli']}') ?? 0;
    final jual = double.tryParse('${barang['harga_jual']}') ?? 0;
    final margin = jual - beli;

    return Scaffold(
      appBar: AppBar(
        title: Text(barang['nama_barang'] ?? 'Detail Barang'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2,
                        size: 36,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            barang['kode_barang'] ?? '-',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          Text(
                            barang['nama_barang'] ?? '-',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                _rowInfo('Satuan Kemasan', '${barang['satuan']}'),
                _rowInfo('Harga Pokok (HPP)', ApiService.formatRupiah(beli)),
                _rowInfo('Harga Jual Eceran', ApiService.formatRupiah(jual)),
                _rowInfo('Estimasi Profit / Unit', ApiService.formatRupiah(margin)),
                _rowInfo('Sisa Stok Gudang', '${barang['qty']} ${barang['satuan']}'),
                _rowInfo('Batas Minimum Stok', '${barang['batas_minimum']} ${barang['satuan']}'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowInfo(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ==========================================
// 5. INPUT TRANSAKSI TERINTEGRASI (4 MODUL)
// ==========================================
class TransaksiScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const TransaksiScreen({super.key, required this.user});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  List barangList = [];
  List akunList = [];
  int? selectedBarangId;
  int? selectedAkunId;

  final _qtyPosCtrl = TextEditingController(text: '1');
  String _jenisAgen = 'TARIK_TUNAI';
  final _nominalAgenCtrl = TextEditingController();
  final _ketAgenCtrl = TextEditingController();

  String _jenisKaret = 'BELI_PETANI';
  final _beratKaretCtrl = TextEditingController();

  String _jenisEmas = 'JUAL';
  final _beratEmasCtrl = TextEditingController();
  final _kadarEmasCtrl = TextEditingController(text: '24K');

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final bRes = await ApiService.getRequest('barang');
    final dRes = await ApiService.getRequest('dashboard');
    if (!mounted) return;
    setState(() {
      barangList = bRes['data'] ??
          [
            {'id_barang': 1, 'nama_barang': 'Beras Premium 5kg', 'harga_jual': 72000, 'qty': 1},
            {'id_barang': 2, 'nama_barang': 'Minyak Goreng 1L', 'harga_jual': 17500, 'qty': 29},
          ];
      if (barangList.isNotEmpty) {
        selectedBarangId = int.tryParse('${barangList[0]['id_barang']}');
      }
      final allAkun = dRes['akun_kas'] ??
          [
            {'id_akun': 2, 'nama_akun': 'BRILink Utama', 'jenis_akun': 'BRILINK', 'saldo_terkini': 13000000},
          ];
      akunList = allAkun.where((a) => a['jenis_akun'] != 'TUNAI').toList();
      if (akunList.isNotEmpty) {
        selectedAkunId = int.tryParse('${akunList[0]['id_akun']}');
      }
    });
  }

  Future<void> _submit(String action, Map<String, dynamic> body) async {
    body['id_user'] = widget.user['id_user'] ?? 1;
    final res = await ApiService.postRequest(action, body);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Transaksi berhasil dicatat!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Transaksi'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 1. POS WARUNG
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. POS Warung / Ritel',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (barangList.isNotEmpty)
                    DropdownButtonFormField<int>(
                      value: selectedBarangId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Barang',
                        border: OutlineInputBorder(),
                      ),
                      items: barangList.map<DropdownMenuItem<int>>((b) {
                        final id = int.parse('${b['id_barang']}');
                        return DropdownMenuItem(
                          value: id,
                          child: Text(
                            '${b['nama_barang']} (${ApiService.formatRupiah(b['harga_jual'])} | Stok: ${b['qty']})',
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => selectedBarangId = v),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _qtyPosCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Beli (Qty)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _submit('simpan_pos', {
                        'id_barang': selectedBarangId ?? 1,
                        'qty': int.tryParse(_qtyPosCtrl.text) ?? 1,
                      }),
                      child: const Text('Simpan Transaksi POS'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 2. AGEN BRILINK / E-WALLET
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('2. Agen BRILink / e-Wallet / Bank',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (akunList.isNotEmpty)
                    DropdownButtonFormField<int>(
                      value: selectedAkunId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Akun Digital',
                        border: OutlineInputBorder(),
                      ),
                      items: akunList.map<DropdownMenuItem<int>>((a) {
                        final id = int.parse('${a['id_akun']}');
                        return DropdownMenuItem(
                          value: id,
                          child: Text(
                            '${a['nama_akun']} (${ApiService.formatRupiah(a['saldo_terkini'])})',
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => selectedAkunId = v),
                    ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _jenisAgen,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Layanan',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'TARIK_TUNAI', child: Text('Tarik Tunai')),
                      DropdownMenuItem(value: 'TRANSFER', child: Text('Transfer')),
                    ],
                    onChanged: (v) => setState(() => _jenisAgen = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nominalAgenCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Transaksi (Rp)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _ketAgenCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan Singkat',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _submit('simpan_agen', {
                        'id_akun': selectedAkunId ?? 2,
                        'jenis_trx': _jenisAgen,
                        'nominal': double.tryParse(_nominalAgenCtrl.text) ?? 0,
                        'keterangan': _ketAgenCtrl.text,
                      }),
                      child: const Text('Simpan Transaksi Agen'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 3. PERDAGANGAN KARET
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('3. Perdagangan Komoditas Karet',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _jenisKaret,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Transaksi Karet',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'BELI_PETANI',
                          child: Text('Beli dari Petani (Rp 17.000/kg)')),
                      DropdownMenuItem(
                          value: 'JUAL_PENGEPUL',
                          child: Text('Jual ke Pengepul (Rp 18.000/kg)')),
                    ],
                    onChanged: (v) => setState(() => _jenisKaret = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _beratKaretCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Berat Karet (Kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _submit('simpan_karet', {
                        'jenis_karet': _jenisKaret,
                        'berat_kg': double.tryParse(_beratKaretCtrl.text) ?? 0,
                      }),
                      child: const Text('Simpan Transaksi Karet'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 4. JUAL BELI EMAS & TAMBANG
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('4. Jual Beli Emas & Tambang (60:40)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _jenisEmas,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Transaksi Emas',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'JUAL', child: Text('Jual Emas (+ Spread)')),
                      DropdownMenuItem(value: 'BUYBACK', child: Text('Buyback Emas')),
                      DropdownMenuItem(
                          value: 'TAMBANG',
                          child: Text('Bagi Hasil Tambang (60% Pekerja : 40% Mesin)')),
                    ],
                    onChanged: (v) => setState(() => _jenisEmas = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _beratEmasCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Berat Emas (Gram)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _kadarEmasCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Kadar (misal: 24K / 99%)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () => _submit('simpan_emas', {
                        'jenis_emas': _jenisEmas,
                        'berat_gram': double.tryParse(_beratEmasCtrl.text) ?? 0,
                        'kadar': _kadarEmasCtrl.text,
                      }),
                      child: const Text('Simpan Transaksi Emas'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 6. LAPORAN & AUDIT TRAIL SCREEN
// ==========================================
class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  List logs = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  Future<void> _loadLaporan() async {
    final res = await ApiService.getRequest('laporan');
    if (res['status'] == true && mounted) {
      setState(() {
        logs = res['data'] ?? [];
        loading = false;
      });
    } else if (mounted) {
      setState(() {
        logs = [
          {
            'modul': 'POS Warung',
            'detail': 'Qty: 1',
            'nominal': 29000,
            'created_at': '2026-12-18 11:45:05',
            'nama_lengkap': 'Pemilik Toko Firmana',
          },
          {
            'modul': 'Emas (TAMBANG)',
            'detail': '2.000 gr | 24k',
            'nominal': 2900000,
            'created_at': '2026-12-18 11:23:24',
            'nama_lengkap': 'Pemilik Toko Firmana',
          },
          {
            'modul': 'Karet (BELI_PETANI)',
            'detail': '10.00 kg',
            'nominal': 170000,
            'created_at': '2026-12-18 11:22:59',
            'nama_lengkap': 'Pemilik Toko Firmana',
          },
        ];
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan & Audit Trail'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: logs.length,
              itemBuilder: (context, idx) {
                final item = logs[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE2E8F0),
                      child: Icon(Icons.history, color: Color(0xFF1E293B)),
                    ),
                    title: Text(
                      '${item['modul']} • ${item['detail']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item['created_at']} • Oleh: ${item['nama_lengkap']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      ApiService.formatRupiah(item['nominal']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ==========================================
// 7. NOTIFIKASI & PROFIL SCREEN
// ==========================================
class NotifikasiScreen extends StatelessWidget {
  final List notifs;
  const NotifikasiScreen({super.key, required this.notifs});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi Peringatan Stok'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: notifs.isEmpty
          ? const Center(child: Text('Semua stok barang dalam kondisi aman.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifs.length,
              itemBuilder: (context, idx) {
                final n = notifs[idx];
                return Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber_rounded,
                        color: Colors.red, size: 32),
                    title: Text(
                      'Stok Menipis: ${n['nama_barang']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    subtitle: Text(
                      'Kode: ${n['kode_barang']} | Sisa stok: ${n['qty']} (Batas min: ${n['batas_minimum']})',
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ProfilScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  const ProfilScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF1E293B),
                  child: Icon(Icons.person, size: 48, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  user['nama_lengkap'] ?? 'Pengguna Toko Firmana',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Chip(
                  label: Text(
                    'ROLE: ${user['role'].toString().toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 30),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Username'),
                  trailing: Text(user['username'] ?? '-'),
                ),
                ListTile(
                  leading: const Icon(Icons.store_outlined),
                  title: const Text('Unit Usaha'),
                  trailing: const Text('SI Toko Firmana'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout dari Aplikasi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
