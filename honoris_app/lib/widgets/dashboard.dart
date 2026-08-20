import 'package:flutter/material.dart';

class InventoryDashboard extends StatefulWidget {
  const InventoryDashboard({super.key});

  @override
  _InventoryDashboardState createState() => _InventoryDashboardState();
}

class _InventoryDashboardState extends State<InventoryDashboard> {
  String selectedPage = 'Home';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[800]!, Colors.blue[600]!],
          ),
        ),
        child: Column(
          children: [
            // Top Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.blue[900],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hi Inventory',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      _buildHeaderButton('Akses', Icons.login),
                      SizedBox(width: 8),
                      _buildHeaderButton('Laporan', Icons.assessment),
                    ],
                  ),
                ],
              ),
            ),
            // Main Content with Sidebar
            Expanded(
              child: Row(
                children: [
                  // Sidebar
                  Container(
                    width: 250,
                    decoration: BoxDecoration(
                      color: Colors.blue[900],
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          offset: Offset(2, 0),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Sidebar Header
                        Container(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(
                                Icons.inventory,
                                color: Colors.white,
                                size: 40,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'HONORIS INVENTORY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        Divider(color: Colors.white24),
                        // Menu Items
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                _buildSidebarButton('Home', Icons.home),
                                _buildSidebarButton('Pemasukan Barang', Icons.input),
                                _buildSidebarButton('Pengeluaran Barang', Icons.output),
                                _buildSidebarButton('Laporan WIP', Icons.list_alt),
                                _buildSidebarButton('Stock Opname', Icons.storage),
                                _buildSidebarButton('Mutasi Bahan Baku', Icons.sync_alt),
                                _buildSidebarButton('Mutasi Barang Jadi', Icons.sync_alt),
                                _buildSidebarButton('Mutasi Barang Sisa', Icons.sync_alt),
                                _buildSidebarButton('Mutasi Mesin', Icons.sync_alt),
                                _buildSidebarButton('Upload Barang Masuk', Icons.cloud_upload),
                                _buildSidebarButton('Upload Barang Keluar', Icons.cloud_upload),
                                _buildSidebarButton('Summary Bahan Baku', Icons.description),
                                _buildSidebarButton('Summary Barang Jadi', Icons.description),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Main Content Area
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(24),
                      child: _buildMainContent(),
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

  Widget _buildHeaderButton(String text, IconData icon) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue[900],
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildSidebarButton(String title, IconData icon) {
    bool isSelected = selectedPage == title;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: isSelected ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            setState(() {
              selectedPage = title;
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    // Import all the page widgets at the top of this file
    switch (selectedPage) {
      case 'Pemasukan Barang':
        // This will be imported from pages/pemasukan_barang_page.dart
        return _buildPlaceholderPage('Pemasukan Barang', Icons.input, Colors.green);
      case 'Pengeluaran Barang':
        // This will be imported from pages/pengeluaran_barang_page.dart  
        return _buildPlaceholderPage('Pengeluaran Barang', Icons.output, Colors.orange);
      case 'Laporan WIP':
        // This will be imported from pages/laporan_wip_page.dart
        return _buildPlaceholderPage('Laporan WIP', Icons.list_alt, Colors.teal);
      case 'Stock Opname':
        // This will be imported from pages/stock_opname_page.dart
        return _buildPlaceholderPage('Stock Opname', Icons.storage, Colors.purple);
      default:
        // This will be imported from pages/home_page.dart
        return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.factory,
              size: 120,
              color: Colors.blue[600],
            ),
            SizedBox(height: 24),
            Text(
              'PT. HONORIS INDUSTRY',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              'SEMUA YANG TIDAK MUNGKIN, AKAN MENJADI MUNGKIN...',
              style: TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard('Total Produk', '1,234', Icons.inventory, Colors.green),
                _buildStatCard('Stok Rendah', '23', Icons.warning, Colors.orange),
                _buildStatCard('Transaksi Hari Ini', '56', Icons.today, Colors.blue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Container(
        padding: EdgeInsets.all(16),
        width: 150,
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderPage(String title, IconData icon, Color color) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 100, color: color),
              SizedBox(height: 24),
              Text(
                title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Halaman $title akan diimport dari\nfile terpisah setelah semua file dibuat',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
