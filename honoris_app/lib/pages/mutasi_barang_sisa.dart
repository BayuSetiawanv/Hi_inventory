import 'package:flutter/material.dart';
import '../models/mutasi_barang_sisa_model.dart';
import '../services/mutasi_barang_sisa_service.dart';

class MutasiBarangSisaPage extends StatefulWidget {
  const MutasiBarangSisaPage({super.key});
  
  @override
  State<MutasiBarangSisaPage> createState() => _MutasiBarangSisaPageState();
}

class _MutasiBarangSisaPageState extends State<MutasiBarangSisaPage> {
  String _selectedPeriode = 'JAN-APR'; // ubah dari 'JAN-MAR' ke 'JAN-APR'
  String _selectedTahun = '2024';
  
  List<MutasiBarangSisa> _mutasiData = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _hasData = false;
  int _rowsPerPage = 10;
  int _currentPage = 0;
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    // Jangan load data di awal, tunggu user tekan OK
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await MutasiBarangSisaService.getMutasiBarangSisa(
        periode: _selectedPeriode,
        tahun: _selectedTahun,
      );

      setState(() {
        _isLoading = false;
        if (response.success) {
          _mutasiData = response.data;
          _hasData = true;
          _errorMessage = '';
        } else {
          _errorMessage = response.message;
          _hasData = false;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan: $e';
        _hasData = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 12 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MUTASI BARANG SISA',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  SizedBox(height: isMobile ? 12 : 24),
                  // Filter Section sesuai gambar
                  _buildFilterSection(isMobile),
                  const SizedBox(height: 16),
                  // Data Table
                  _buildDataSection(isMobile),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterSection(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Periode :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedPeriode,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: [
                    'JAN-APR', 'MEI-AGTS', 'SEP-DES', 'Semua Periode'
                  ].map((periode) => DropdownMenuItem(
                        value: periode,
                        child: Text(periode, style: const TextStyle(fontSize: 14)),
                      )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPeriode = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tahun :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedTahun,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: List.generate(11, (index) {
                    int year = DateTime.now().year - 5 + index;
                    return DropdownMenuItem(
                      value: year.toString(),
                      child: Text(year.toString(), style: const TextStyle(fontSize: 14)),
                    );
                  }),
                  onChanged: (value) {
                    setState(() {
                      _selectedTahun = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _filterData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: const Text('OK'),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                const Text(
                  'Periode :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedPeriode,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                    items: [
                      'JAN-APR', 'MEI-AGTS', 'SEP-DES', 'Semua Periode'
                    ].map((periode) => DropdownMenuItem(
                          value: periode,
                          child: Text(periode, style: const TextStyle(fontSize: 14)),
                        )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPeriode = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 24),
                const Text(
                  'Tahun :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedTahun,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                    items: List.generate(11, (index) {
                      int year = DateTime.now().year - 5 + index;
                      return DropdownMenuItem(
                        value: year.toString(),
                        child: Text(year.toString(), style: const TextStyle(fontSize: 14)),
                      );
                    }),
                    onChanged: (value) {
                      setState(() {
                        _selectedTahun = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _filterData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
    );
  }

  Widget _buildDataSection(bool isMobile) {
    return Container(
      height: 450,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              width: isMobile ? 1000 : double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Laporan Mutasi Barang Sisa Periode Tahun',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _hasData ? _exportToExcel : null,
                    icon: const Icon(Icons.download, color: Colors.white, size: 18),
                    label: const Text(
                      'Export ke Excel',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari nama/kode barang...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchText = value.trim().toLowerCase();
                        _currentPage = 0;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Total: ${_filteredData.length}',
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildContent(),
          ),
          if (_filteredData.length > _rowsPerPage)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _currentPage > 0
                        ? () => setState(() => _currentPage--)
                        : null,
                  ),
                  Text(
                    'Halaman ${_currentPage + 1} dari ${(_filteredData.length / _rowsPerPage).ceil()}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: (_currentPage + 1) * _rowsPerPage < _filteredData.length
                        ? () => setState(() => _currentPage++)
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<MutasiBarangSisa> get _filteredData {
    if (_searchText.isEmpty) return _mutasiData;
    return _mutasiData.where((data) =>
      data.namaBarang.toLowerCase().contains(_searchText) ||
      data.kodeBarang.toLowerCase().contains(_searchText)
    ).toList();
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              style: TextStyle(
                color: Colors.red.shade600,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (!_hasData || _mutasiData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Tidak ada data mutasi barang sisa',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _buildDataTable(),
      ),
    );
  }

  Widget _buildDataTable() {
    final pagedData = _filteredData.skip(_currentPage * _rowsPerPage).take(_rowsPerPage).toList();
    return DataTable(
      columnSpacing: 16,
      horizontalMargin: 16,
      headingRowHeight: 44,
      dataRowMinHeight: 38,
      dataRowMaxHeight: 38,
      headingRowColor: WidgetStateProperty.all(Colors.blue.shade100),
      dataRowColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<MaterialState> states) {
          if (states.contains(MaterialState.selected)) {
            return Colors.blue.shade50;
          }
          return null;
        },
      ),
      columns: const [
        DataColumn(label: Text('KODE BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SALDO AWAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('PEMASUKAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('PENGELUARAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('PENYESUAIAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SALDO AKHIR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('STOCK OPNAME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SELISIH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('KETERANGAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
      ],
      rows: pagedData.map((data) => DataRow(
        cells: [
          DataCell(Text(data.kodeBarang, style: const TextStyle(fontSize: 11))),
          DataCell(Container(
            width: 140,
            child: Text(data.namaBarang, style: const TextStyle(fontSize: 11)),
          )),
          DataCell(Text(data.sat, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.saldoAwal, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.pemasukan, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.pengeluaran, style: const TextStyle(fontSize: 11))),
          DataCell(Text(
            data.penyesuaian,
            style: TextStyle(
              fontSize: 11,
              color: data.penyesuaian.startsWith('+') ? Colors.green :
                     data.penyesuaian.startsWith('-') ? Colors.red : Colors.black,
              fontWeight: data.penyesuaian != '0' ? FontWeight.bold : FontWeight.normal,
            ),
          )),
          DataCell(Text(data.saldoAkhir, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.stockOpname, style: const TextStyle(fontSize: 11))),
          DataCell(Text(
            data.selisih,
            style: TextStyle(
              fontSize: 11,
              color: data.selisih.startsWith('+') ? Colors.green :
                     data.selisih.startsWith('-') ? Colors.red : Colors.black,
              fontWeight: data.selisih != '0' ? FontWeight.bold : FontWeight.normal,
            ),
          )),
          DataCell(Container(
            width: 100,
            child: Text(data.keterangan, style: const TextStyle(fontSize: 11)),
          )),
        ],
      )).toList(),
    );
  }

  void _filterData() async {
    await _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Data untuk periode $_selectedPeriode tahun $_selectedTahun berhasil dimuat')),
    );
  }

  void _exportToExcel() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await MutasiBarangSisaService.exportToExcel(
        periode: _selectedPeriode,
        tahun: _selectedTahun,
      );

      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

