import 'package:flutter/material.dart';
import '../models/pemasukan_barang_model.dart';
import '../services/pemasukan_barang_service.dart';

class PemasukanBarangPage extends StatefulWidget {
  const PemasukanBarangPage({super.key});

  @override
  State<PemasukanBarangPage> createState() => _PemasukanBarangPageState();
}

class _PemasukanBarangPageState extends State<PemasukanBarangPage> {
  final TextEditingController _tanggalAwalController = TextEditingController();
  final TextEditingController _tanggalAkhirController = TextEditingController();
  final TextEditingController _noBCController = TextEditingController();
  final TextEditingController _filterController = TextEditingController();
  String? _selectedJenisDoc;
  String? _selectedPilihFilter;

  final List<String> _jenisDocOptions = [
    'Jenis Doc',
    'No BC',
    'Tanggal BC',
    'No DO',
    'Tanggal Proses',
    'Pemasok',
    'Kode Barang',
    'Nama Barang'
  ];

  List<PemasukanBarang> _data = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Jangan fetch data di awal, tunggu user tekan OK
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
                    'LAPORAN PEMASUKAN BARANG PER DOK PABEAN',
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
                  // Data Table
                  Container(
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
                                      'Pemasukan Barang',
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
                                    child: const Text(
                                      'Kolom Tidak Dikenal dengan nilai:',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: _exportToExcel,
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
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: _buildDataTable(),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                    _buildDropdown('Jenis Doc.', ['Semua', 'BC 2.3', 'BC 2.7', 'BC 4.0'], _selectedJenisDoc, (value) {
                      setState(() {
                        _selectedJenisDoc = value;
                      });
                    }),
                    const SizedBox(height: 8),
                    _buildTextField('No BC.', _noBCController),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _buildDateField('Tanggal Awal', _tanggalAwalController)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDateField('Tanggal Akhir', _tanggalAkhirController)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown('Jenis Doc.', ['Semua', 'BC 2.3', 'BC 2.7', 'BC 4.0'], _selectedJenisDoc, (value) {
                        setState(() {
                          _selectedJenisDoc = value;
                        });
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('No BC.', _noBCController)),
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
            if (date != null && mounted) {
              // Format langsung YYYY-MM-DD
              controller.text = "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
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

  Widget _buildDataTable() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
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
        DataColumn(label: Text('TANGGAL PROSES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('KODE BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('SAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('JUMLAH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('NILAI BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('CURR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        DataColumn(label: Text('PEMASOK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
      ],
      rows: _data.map((data) => DataRow(
        cells: [
          DataCell(Text(data.hiJnsBcDoc ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.hiBcNum ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.packingslipid ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.hidate ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.itemid ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.itemname ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.unitid ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.qty?.toString() ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.amount?.toString() ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.currencycode ?? '', style: const TextStyle(fontSize: 11))),
          DataCell(Text(data.vendname ?? '', style: const TextStyle(fontSize: 11))),
        ],
      )).toList(),
    );
  }

  void _filterData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // Ambil langsung dari controller, sudah format YYYY-MM-DD
      String? tanggalAwal = _tanggalAwalController.text.isNotEmpty ? _tanggalAwalController.text : null;
      String? tanggalAkhir = _tanggalAkhirController.text.isNotEmpty ? _tanggalAkhirController.text : null;
      final result = await PemasukanBarangService.fetchAll(
        tanggalAwal: tanggalAwal,
        tanggalAkhir: tanggalAkhir,
      );
      setState(() {
        _data = result;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filter data berhasil diterapkan')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal filter data: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _exportToExcel() {
    // TODO: Implement Excel export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export Excel akan diimplementasikan')),
    );
  }

  @override
  void dispose() {
    _tanggalAwalController.dispose();
    _tanggalAkhirController.dispose();
    _noBCController.dispose();
    _filterController.dispose();
    super.dispose();
  }
}

