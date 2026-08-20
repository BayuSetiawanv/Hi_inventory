import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/home_service.dart';
import '../models/home_model.dart';
import 'pemasukan_barang_page.dart';
import 'pengeluaran_barang_page.dart';
import 'laporan_wip_page.dart';
import 'stock_opname_page.dart';
import 'mutasi_bahan_baku.dart';
import 'mutasi_barang_jadi.dart';
import 'mutasi_barang_sisa.dart';
import 'mutasi_mesin.dart';
import 'upload_barang_masuk.dart';
import 'upload_barang_keluar.dart';
import 'sumary_bahan_baku.dart';
import 'summary_barang_jadi.dart';
import 'profile_page.dart';
// import 'login_page.dart'; // tambahkan import ini
// import 'dart:convert';
// import 'package:http/http.dart' as http;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _selectedIndex = 0;
  bool _isLoading = false;
  bool _isDashboardLoading = false;
  Dashboard? _dashboardData;

  bool get isAdmin {
    final auth = ref.watch(authProvider);
    return auth.role == 'admin';
  }

  List<_MenuItem> get menuItems {
    final items = [
      // --- Menu untuk semua user ---
      _MenuItem('Home', Icons.home),
      _MenuItem('Pemasukan Barang', Icons.input),
      _MenuItem('Pengeluaran Barang', Icons.output),
      _MenuItem('Laporan WIP', Icons.work),
      _MenuItem('Stock Opname', Icons.storage),
      _MenuItem('Mutasi Bahan Baku', Icons.swap_horiz),
      _MenuItem('Mutasi Barang Jadi', Icons.swap_vert),
      _MenuItem('Mutasi Barang Sisa', Icons.move_to_inbox),
      _MenuItem('Mutasi Mesin', Icons.precision_manufacturing),
      // --- Menu khusus ADMIN ---
      if (isAdmin) _MenuItem('Upload Barang Masuk', Icons.cloud_upload), // ADMIN ONLY
      if (isAdmin) _MenuItem('Upload Barang Keluar', Icons.cloud_download), // ADMIN ONLY
      // --- Menu untuk semua user ---
      _MenuItem('Summary Bahan Baku', Icons.summarize),
      _MenuItem('Summary Bahan Jadi', Icons.assignment),
    ];
    return items;
  }

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isDashboardLoading = true;
    });
    try {
      final data = await HomeService.fetchHomeSummary();
      setState(() {
        // If HomeService.fetchHomeSummary returns Map<String, dynamic>, convert to Dashboard
        if (data is Dashboard) {
          _dashboardData = Dashboard.fromJson(data);
        } else if (data is Map<String, dynamic>) {
          _dashboardData = Dashboard.fromJson(data);
        } else {
          _dashboardData = null;
        }
        _isDashboardLoading = false;
      });
    } catch (e) {
      setState(() {
        _isDashboardLoading = false;
      });
      String errorMessage = _getErrorMessage(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: _fetchDashboardData,
          ),
        ),
      );
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('Failed host lookup') || error.contains('SocketException')) {
      return 'Tidak dapat terhubung ke server Laravel.\nPastikan server berjalan di http://127.0.0.1:8000';
    } else if (error.contains('TimeoutException')) {
      return 'Koneksi timeout. Server Laravel tidak merespons.';
    } else if (error.contains('HTTP 404')) {
      return 'Endpoint API tidak ditemukan.\nPastikan route /api/dashboard/home sudah terdaftar.';
    } else if (error.contains('HTTP 500')) {
      return 'Server error. Periksa log Laravel untuk detail.';
    } else {
      return 'Error: $error';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(menuItems[_selectedIndex].title),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: _selectedIndex == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _isDashboardLoading ? null : _fetchDashboardData,
                  tooltip: 'Refresh Data',
                ),
              ]
            : null,
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildMainContent(),
      bottomNavigationBar:
        MediaQuery.of(context).size.width < 600
          ? Builder(
              builder: (navContext) => _buildBottomNavigationBar(navContext),
            )
          : null,
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue.shade800,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2, size: 48, color: Colors.white),
                  const SizedBox(height: 8),
                  const Text(
                    'HONORIS INVENTORY',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            ...List.generate(menuItems.length, (i) {
              return ListTile(
                leading: Icon(
                  menuItems[i].icon,
                  color: i == _selectedIndex ? Colors.blue : null,
                ),
                title: Text(menuItems[i].title),
                selected: i == _selectedIndex,
                onTap: () async {
                  Navigator.pop(context);
                  if (menuItems[i].title == 'Profile') {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    );
                  } else if (_selectedIndex != i) {
                    setState(() {
                      _isLoading = true;
                    });
                    await Future.delayed(const Duration(milliseconds: 100));
                    setState(() {
                      _selectedIndex = i;
                      _isLoading = false;
                    });
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext navContext) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex > 2 ? 0 : _selectedIndex,
      onTap: (idx) async {
        setState(() {
          _isLoading = true;
        });
        await Future.delayed(const Duration(milliseconds: 100));
        setState(() {
          _isLoading = false;
        });
        if (idx == 2) {
          Navigator.of(navContext).push(
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
        } else if (idx == 1) {
          setState(() {
            _selectedIndex = 0;
          });
        } else if (idx == 0) {
          // Buka drawer menu di pojok kiri atas
          Scaffold.of(navContext).openDrawer();
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.arrow_back), label: 'Kembali'),
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }

  Widget _buildMainContent() {
    // Jika bukan admin, menu upload tidak akan pernah dipilih
    switch (menuItems[_selectedIndex].title) {
      case 'Home':
        return _buildDashboard();
      case 'Pemasukan Barang':
        return const PemasukanBarangPage();
      case 'Pengeluaran Barang':
        return const PengeluaranBarangPage();
      case 'Laporan WIP':
        return const LaporanWIPPage();
      case 'Stock Opname':
        return const StockOpnamePage();
      case 'Mutasi Bahan Baku':
        return const MutasiBahanBakuPage();
      case 'Mutasi Barang Jadi':
        return const MutasiBarangJadiPage();
      case 'Mutasi Barang Sisa':
        return const MutasiBarangSisaPage();
      case 'Mutasi Mesin':
        return const MutasiMesinPage();
      case 'Upload Barang Masuk':
        return const UploadBarangMasukPage();
      case 'Upload Barang Keluar':
        return const UploadBarangKeluarPage();
      case 'Summary Bahan Baku':
        return const SummaryBahanBakuPage();
      case 'Summary Bahan Jadi':
        return const SummaryBarangJadiPage();
      default:
        return _buildPagePlaceholder(menuItems[_selectedIndex].title);
    }
  }

  Widget _buildDashboard() {
    return RefreshIndicator(
      onRefresh: _fetchDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCompanyHeader(),
              const SizedBox(height: 20),
              if (_dashboardData != null)
                Card(
                  color: Colors.blue.shade50,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _dashboardData.toString(),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // Ganti statistik dengan galeri foto/video
              _buildGallerySection(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget galeri foto/video dengan UI profesional
  Widget _buildGallerySection() {
    final List<Map<String, String>> galleryImages = [
      {'asset': 'assets/images/hori.jpg', 'caption': 'TERANGI INDONESIA'},
      {'asset': 'assets/images/hori.jpg', 'caption': 'LIGHT UP THE WORLD'},
      {'asset': 'assets/images/hori.jpg', 'caption': 'WITH HORI'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.photo_library, color: Colors.blue.shade800, size: 24),
            const SizedBox(width: 8),
            Text(
              'HI Inventory',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.blue.shade800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: galleryImages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 18),
            itemBuilder: (context, idx) {
              final img = galleryImages[idx];
              return Stack(
                children: [
                  Container(
                    width: 320,
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        img['asset']!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade200,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image, size: 48, color: Colors.red.shade400),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Gambar tidak ditemukan',
                                    style: TextStyle(color: Colors.red.shade400, fontSize: 14),
                                  ),
                                  Text(
                                    img['asset']!,
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      child: Text(
                        img['caption'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Icon(Icons.verified, color: Colors.blue.shade700, size: 26),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Divider(
                color: Colors.blue.shade100,
                thickness: 1.2,
                endIndent: 8,
                indent: 8,
              ),
            ),
            Text(
              'Selalu Berkarya & Berinovasi',
              style: TextStyle(
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                fontSize: 15,
              ),
            ),
            Expanded(
              child: Divider(
                color: Colors.blue.shade100,
                thickness: 1.2,
                indent: 8,
                endIndent: 8,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompanyHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.factory, size: 64, color: Colors.blue.shade600),
          const SizedBox(height: 12),
          Text(
            'PT. HONORIS INDUSTRY',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'SEMUA YANG TIDAK MUNGKIN, AKAN MENJADI MUNGKIN...',
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPagePlaceholder(String pageName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            pageName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Halaman ini sedang dalam pengembangan',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  _MenuItem(this.title, this.icon);
}




