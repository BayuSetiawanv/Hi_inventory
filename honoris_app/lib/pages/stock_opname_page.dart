import 'package:flutter/material.dart';
import '../models/stockopnm_model.dart';
import '../services/stock_opname_service.dart';

class StockOpnamePage extends StatefulWidget {
  const StockOpnamePage({super.key});
  
  @override
  State<StockOpnamePage> createState() => _StockOpnamePageState();
}

class _StockOpnamePageState extends State<StockOpnamePage> {
  DateTime? _selectedDate;
  final TextEditingController _monthYearController = TextEditingController();
  final TextEditingController _noBeritaAcaraController = TextEditingController();

  List<StockOpname> _data = [];
  bool _isLoading = false;
  String? _selectedNoBA;

  int _rowsPerPage = 10;
  final List<int> _rowsPerPageOptions = [10, 25, 50, 100];
  int _currentPage = 0;
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    // Jangan fetch data di awal, tunggu user tekan OK
  }

  Future<void> _fetchData({int? bulan, int? tahun, String? noBeritaAcara}) async {
    // Cek apakah widget masih mounted
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final result = await StockOpnameService.fetchAll(
        bulan: bulan,
        tahun: tahun,
        noBeritaAcara: noBeritaAcara,
      );
      
      // Cek lagi sebelum setState
      if (!mounted) return;
      
      setState(() {
        _data = result ?? []; // Pastikan tidak null
      });
    } catch (e) {
      print('Error fetching Stock Opname data: $e'); // Debug log
      
      if (!mounted) return;
      
      // Handle error dengan lebih graceful
      setState(() {
        _data = []; // Set ke empty list jika error
      });
      
      // Tampilkan error message yang lebih informatif
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_getErrorMessage(e.toString())),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('Failed host lookup') || error.contains('SocketException')) {
      return 'Tidak dapat terhubung ke server.\nPastikan server Laravel berjalan.';
    } else if (error.contains('TimeoutException')) {
      return 'Koneksi timeout. Server tidak merespons.';
    } else if (error.contains('HTTP 404')) {
      return 'API endpoint tidak ditemukan.';
    } else if (error.contains('HTTP 500')) {
      return 'Server error. Periksa log server.';
    } else {
      return 'Gagal mengambil data: $error';
    }
  }

  // Tambahkan method yang hilang
  Future<void> _selectMonthYear() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2016), // <-- ubah dari 2020 ke 2016
      lastDate: DateTime(2030),
      helpText: 'Pilih Bulan dan Tahun',
      fieldLabelText: 'Bulan/Tahun',
    );
    
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _monthYearController.text = 
            '${_getMonthName(picked.month)} ${picked.year}';
      });
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month - 1];
  }

  void _exportToExcel() {
    // Implementasi export ke Excel
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur export Excel akan segera tersedia'),
        backgroundColor: Colors.blue,
      ),
    );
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
                    'STOCK OPNAME',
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
    // Tambahkan null check dan default value
    final List<String> noBAOptions = _data.isEmpty 
        ? ['Pilih No BA'] 
        : ['Pilih No BA', ..._data
            .where((e) => e.noBeritaAcara != null && e.noBeritaAcara!.isNotEmpty)
            .map((e) => e.noBeritaAcara!)
            .toSet()];
    
    // Pastikan _selectedNoBA valid
    if (_selectedNoBA != null && !noBAOptions.contains(_selectedNoBA)) {
      _selectedNoBA = null;
    }
    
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
                  'Bulan :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _monthYearController,
                  decoration: const InputDecoration(
                    hintText: '--pilih bulan dan tahun--',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                  readOnly: true,
                  onTap: _selectMonthYear,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No Berita Acara :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  value: _selectedNoBA ?? noBAOptions.first,
                  items: noBAOptions
                      .map((item) => DropdownMenuItem(
                            value: item,
                            child: Text(item, style: const TextStyle(fontSize: 14)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (mounted) {
                      setState(() {
                        _selectedNoBA = value == 'Pilih No BA' ? null : value;
                      });
                    }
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
                  'Bulan :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _monthYearController,
                    decoration: const InputDecoration(
                      hintText: '--pilih bulan dan tahun--',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                      suffixIcon: Icon(Icons.calendar_month),
                    ),
                    readOnly: true,
                    onTap: _selectMonthYear,
                  ),
                ),
                const SizedBox(width: 24),
                const Text(
                  'No Berita Acara :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                    value: _selectedNoBA ?? noBAOptions.first,
                    items: noBAOptions
                        .map((item) => DropdownMenuItem(
                              value: item,
                              child: Text(item, style: const TextStyle(fontSize: 14)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (mounted) {
                        setState(() {
                          _selectedNoBA = value == 'Pilih No BA' ? null : value;
                        });
                      }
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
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
                DropdownButton<int>(
                  value: _rowsPerPage,
                  items: _rowsPerPageOptions.map((value) => DropdownMenuItem(
                    value: value,
                    child: Text('$value baris'),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _rowsPerPage = value!;
                      _currentPage = 0;
                    });
                  },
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
          SizedBox(
            height: 400, // Atur tinggi agar scroll vertikal bisa bekerja
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildDataTable(),
                ),
              ),
            ),
          ),
          if (_filteredData.length > _rowsPerPage)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.first_page),
                    onPressed: _currentPage > 0
                        ? () => setState(() => _currentPage = 0)
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _currentPage > 0
                        ? () => setState(() => _currentPage--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Halaman ${_currentPage + 1} dari ${(_filteredData.length / _rowsPerPage).ceil()}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: (_currentPage + 1) * _rowsPerPage < _filteredData.length
                        ? () => setState(() => _currentPage++)
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.last_page),
                    onPressed: (_currentPage + 1) * _rowsPerPage < _filteredData.length
                        ? () => setState(() => _currentPage = (_filteredData.length / _rowsPerPage).ceil() - 1)
                        : null,
                  ),
                  const Spacer(),
                  Text(
                    'Menampilkan ${_filteredData.isEmpty ? 0 : (_currentPage * _rowsPerPage + 1)} - ${((_currentPage + 1) * _rowsPerPage > _filteredData.length) ? _filteredData.length : ((_currentPage + 1) * _rowsPerPage)} dari ${_filteredData.length} data',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<StockOpname> get _filteredData {
    if (_searchText.isEmpty) return _data;
    return _data.where((data) =>
      (data.namaBarang?.toLowerCase() ?? '').contains(_searchText) ||
      (data.kodeBarang?.toLowerCase() ?? '').contains(_searchText)
    ).toList();
  }

  Widget _buildDataTable() {
    final pagedData = _filteredData.skip(_currentPage * _rowsPerPage).take(_rowsPerPage).toList();

    return DataTable(
      columnSpacing: 8,
      horizontalMargin: 8,
      headingRowHeight: 40,
      dataRowMinHeight: 30,
      dataRowMaxHeight: 35,
      headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
      columns: const [
        DataColumn(label: SizedBox(width: 120, child: Text('NO BA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 100, child: Text('KODE BRG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 200, child: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 50, child: Text('SAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 70, child: Text('JUMLAH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 70, child: Text('ACTUAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 70, child: Text('DEVIASI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
        DataColumn(label: SizedBox(width: 100, child: Text('KET', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))),
      ],
      rows: pagedData.map((data) => DataRow(
        cells: [
          DataCell(SizedBox(width: 120, child: Text(data.noBeritaAcara ?? '', style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis))),
          DataCell(SizedBox(width: 100, child: Text(data.kodeBarang ?? '', style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis))),
          DataCell(SizedBox(width: 200, child: Text(data.namaBarang ?? '', style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis))),
          DataCell(SizedBox(width: 50, child: Text(data.sat ?? '', style: const TextStyle(fontSize: 10)))),
          DataCell(SizedBox(width: 70, child: Text(data.jumlah?.toString() ?? '0', style: const TextStyle(fontSize: 10)))),
          DataCell(SizedBox(width: 70, child: Text(data.actual?.toString() ?? '0', style: const TextStyle(fontSize: 10)))),
          DataCell(SizedBox(width: 70, child: Text(
            _formatDeviasi(data.deviasi),
            style: TextStyle(
              fontSize: 10,
              color: _getDeviasiColor(data.deviasi),
              fontWeight: FontWeight.bold,
            ),
          ))),
          DataCell(SizedBox(width: 100, child: Text(data.keterangan ?? '', style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis))),
        ],
      )).toList(),
    );
  }

  String _formatDeviasi(dynamic deviasi) {
    if (deviasi == null) return '0';
    
    final double? value = deviasi is String ? double.tryParse(deviasi) : deviasi.toDouble();
    if (value == null) return '0';
    
    if (value > 0) return '+${value.toStringAsFixed(0)}';
    if (value < 0) return value.toStringAsFixed(0);
    return '0';
  }

  Color _getDeviasiColor(dynamic deviasi) {
    if (deviasi == null) return Colors.black;
    
    final double? value = deviasi is String ? double.tryParse(deviasi) : deviasi.toDouble();
    if (value == null) return Colors.black;
    
    if (value > 0) return Colors.green;
    if (value < 0) return Colors.red;
    return Colors.black;
  }

  void _filterData() {
    int? bulan;
    int? tahun;
    if (_selectedDate != null) {
      bulan = _selectedDate!.month;
      tahun = _selectedDate!.year;
    }
    _fetchData(
      bulan: bulan,
      tahun: tahun,
      noBeritaAcara: _selectedNoBA,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filter Stock Opname berhasil diterapkan')),
      );
    }
  }

  @override
  void dispose() {
    _monthYearController.dispose();
    _noBeritaAcaraController.dispose();
    super.dispose();
  }
}