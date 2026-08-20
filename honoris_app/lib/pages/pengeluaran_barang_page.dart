import 'package:flutter/material.dart';
import '../models/pengeluaran_barang_model.dart';
import '../services/pengeluaran_barang_service.dart';

class PengeluaranBarangPage extends StatefulWidget {
  const PengeluaranBarangPage({super.key});

  @override
  State<PengeluaranBarangPage> createState() => _PengeluaranBarangPageState();
}

class _PengeluaranBarangPageState extends State<PengeluaranBarangPage> {
  final TextEditingController _tanggalAwalController = TextEditingController();
  final TextEditingController _tanggalAkhirController = TextEditingController();
  final TextEditingController _noDokumenController = TextEditingController();
  final TextEditingController _filterController = TextEditingController();
  String? _selectedJenisDoc;
  String? _selectedPilihFilter;
  
  final List<String> _jenisDocOptions = [
    'Jenis Doc',
    'No BC', 
    'Tanggal BC',
    'No DO',
    'Tanggal Proses',
    'Pembeli',
    'Kode Barang',
    'Nama Barang'
  ];

  List<PengeluaranBarang> _pengeluaranData = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _hasData = false;
  int _totalRecords = 0;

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
      final response = await PengeluaranBarangService.getPengeluaranBarang(
        tanggalAwal: _tanggalAwalController.text.isEmpty ? null : _tanggalAwalController.text,
        tanggalAkhir: _tanggalAkhirController.text.isEmpty ? null : _tanggalAkhirController.text,
        jenisDoc: _selectedJenisDoc == 'Semua' ? null : _selectedJenisDoc,
        noBC: _noDokumenController.text.isEmpty ? null : _noDokumenController.text,
        pilihFilter: _selectedPilihFilter,
        isiFilter: _filterController.text.isEmpty ? null : _filterController.text,
      );

      setState(() {
        _isLoading = false;
        if (response.success) {
          _pengeluaranData = response.data;
          _totalRecords = response.totalRecords ?? 0;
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
                    'LAPORAN PENGELUARAN BARANG PER DOK PABEAN',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  SizedBox(height: isMobile ? 12 : 24),
                  // Filter Section yang menyerupai gambar
                  _buildFilterSection(isMobile),
                  const SizedBox(height: 16),
                  // Data Section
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
      child: Column(
        children: [
          // Row pertama: Tanggal Awal, Tanggal Akhir, Jenis Doc., No BC
          isMobile
              ? Column(
                  children: [
                    _buildDateField('Tanggal Awal', _tanggalAwalController),
                    const SizedBox(height: 8),
                    _buildDateField('Tanggal Akhir', _tanggalAkhirController),
                    const SizedBox(height: 8),
                    _buildDropdown('Jenis Doc.', ['Semua', 'BC 2.5', 'BC 3.0', 'BC 4.1'], _selectedJenisDoc, (value) {
                      setState(() {
                        _selectedJenisDoc = value;
                      });
                    }),
                    const SizedBox(height: 8),
                    _buildTextField('No BC.', _noDokumenController),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _buildDateField('Tanggal Awal', _tanggalAwalController)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDateField('Tanggal Akhir', _tanggalAkhirController)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown('Jenis Doc.', ['Semua', 'BC 2.5', 'BC 3.0', 'BC 4.1'], _selectedJenisDoc, (value) {
                        setState(() {
                          _selectedJenisDoc = value;
                        });
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('No BC.', _noDokumenController)),
                  ],
                ),
          const SizedBox(height: 12),
          // Row kedua: Pilih Filter, Isi Filter
          isMobile
              ? Column(
                  children: [
                    _buildDropdown('Pilih Filter', _jenisDocOptions, _selectedPilihFilter, (value) {
                      setState(() {
                        _selectedPilihFilter = value;
                      });
                    }),
                    const SizedBox(height: 8),
                    _buildTextField('Isi Filter', _filterController),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton(
                        onPressed: _filterData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        child: const Text('OK'),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: _buildDropdown('Pilih Filter', _jenisDocOptions, _selectedPilihFilter, (value) {
                        setState(() {
                          _selectedPilihFilter = value;
                        });
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField('Isi Filter', _filterController),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _filterData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: const Text('OK'),
                    ),
                  ],
                ),
          const SizedBox(height: 8),
          // Filter berdasarkan hasil
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Filter berdasarkan kolom Jenis Doc dengan nilai: Jenis Doc',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            suffixIcon: const Icon(Icons.calendar_today, size: 18),
            isDense: true,
          ),
          readOnly: true,
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              controller.text = "${date.day}/${date.month}/${date.year}";
            }
          },
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
        ],
        TextFormField(
          controller: controller,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
        ],
        DropdownButtonFormField<String>(
          value: value,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            isDense: true,
          ),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Text(item, style: const TextStyle(fontSize: 14)),
          )).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDataSection(bool isMobile) {
    return Container(
      height: 350,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          // Blue Header scrollable horizontally
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 1100,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade900,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Pengeluaran Barang',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade800,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Total Records: $_totalRecords',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _hasData ? _exportToExcel : null,
                      child: const Text(
                        'Excel',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Table Content
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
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

    if (!_hasData || _pengeluaranData.isEmpty) {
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
              'Tidak ada data pengeluaran barang',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: _buildDataTable(),
    );
  }

  Widget _buildDataTable() {
    return DataTable(
      columnSpacing: 16,
      horizontalMargin: 12,
      headingRowHeight: 40,
      dataRowMinHeight: 35,
      dataRowMaxHeight: 35,
      headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
      columns: const [
        DataColumn(label: Text('JENIS BC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NO BC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NO DO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('TANGGAL PROSES PEMBELI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('KODE BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('JUMLAH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NILAI BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('CURR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('REMARK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
      ],
      rows: _pengeluaranData.map((data) => DataRow(
        cells: [
          DataCell(Text(data.jenisBC, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.noBC, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.noDO, style: const TextStyle(fontSize: 11))),
          DataCell(Text('${data.tanggalProses} ${data.pembeli}', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.kodeBarang, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.namaBarang, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.sat, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.jumlah, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.nilaiBarang, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.curr, style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.remark, style: const TextStyle(fontSize: 11))),
        ],
      )).toList(),
    );
  }

  void _filterData() async {
    await _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Filter data pengeluaran berhasil diterapkan')),
    );
  }

  void _exportToExcel() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await PengeluaranBarangService.exportToExcel(
        tanggalAwal: _tanggalAwalController.text.isEmpty ? null : _tanggalAwalController.text,
        tanggalAkhir: _tanggalAkhirController.text.isEmpty ? null : _tanggalAkhirController.text,
        jenisDoc: _selectedJenisDoc == 'Semua' ? null : _selectedJenisDoc,
        noBC: _noDokumenController.text.isEmpty ? null : _noDokumenController.text,
        pilihFilter: _selectedPilihFilter,
        isiFilter: _filterController.text.isEmpty ? null : _filterController.text,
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

  @override
  void dispose() {
    _tanggalAwalController.dispose();
    _tanggalAkhirController.dispose();
    _noDokumenController.dispose();
    _filterController.dispose();
    super.dispose();
  }
}

