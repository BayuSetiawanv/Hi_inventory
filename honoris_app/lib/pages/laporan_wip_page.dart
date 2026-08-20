import 'package:flutter/material.dart';
import 'package:excel/excel.dart' as ex;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:open_filex/open_filex.dart'; 
import '../models/laporanwip_model.dart';
import '../services/laporanwip_service.dart';

class LaporanWIPPage extends StatefulWidget {
  const LaporanWIPPage({super.key});

  @override
  State<LaporanWIPPage> createState() => _LaporanWIPPageState();
}

class _LaporanWIPPageState extends State<LaporanWIPPage> {
  DateTime? _selectedDate;
  final TextEditingController _monthYearController = TextEditingController();

  List<LaporanWip> _data = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Jangan fetch data di awal, tunggu user tekan OK
  }

  Future<void> _fetchData({int? bulan, int? tahun}) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final result = await LaporanWipService.fetchAll(bulan: bulan, tahun: tahun);
      setState(() {
        _data = result;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data WIP: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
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
                    'LAPORAN WIP',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  SizedBox(height: isMobile ? 12 : 24),
                  // Filter Section sederhana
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
                          child: Container(
                            width: isMobile ? 600 : double.infinity,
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
                                  'Laporan WIP Bulan, Tahun',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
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
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bulan & Tahun :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _monthYearController,
                  decoration: const InputDecoration(
                    hintText: 'Pilih Bulan & Tahun',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                  readOnly: true,
                  onTap: _selectMonthYear,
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
                  'Bulan & Tahun :',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _monthYearController,
                    decoration: const InputDecoration(
                      hintText: 'Pilih Bulan & Tahun',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                      suffixIcon: Icon(Icons.calendar_month),
                    ),
                    readOnly: true,
                    onTap: _selectMonthYear,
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

  Future<void> _selectMonthYear() async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return _MonthYearPickerDialog(
          selectedDate: _selectedDate ?? DateTime.now(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _monthYearController.text = _formatMonthYear(picked);
      });
    }
  }

  String _formatMonthYear(DateTime date) {
    const List<String> months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Widget _buildDataTable() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return SizedBox(
      width: 600,
      child: DataTable(
        columnSpacing: 16,
        horizontalMargin: 12,
        headingRowHeight: 40,
        dataRowMinHeight: 35,
        dataRowMaxHeight: 35,
        headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
        columns: const [
          DataColumn(label: Text('KODE BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('SAT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('JUMLAH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('KETERANGAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        ],
        rows: _data.map((data) => DataRow(
          cells: [
            DataCell(Text(data.kodeBarang ?? '', style: const TextStyle(fontSize: 11))),
            DataCell(Text(data.namaBarang ?? '', style: const TextStyle(fontSize: 11))),
            DataCell(Text(data.sat ?? '', style: const TextStyle(fontSize: 11))),
            DataCell(Text(data.jumlah?.toString() ?? '', style: const TextStyle(fontSize: 11))),
            DataCell(Text(data.keterangan ?? '', style: const TextStyle(fontSize: 11))),
          ],
        )).toList(),
      ),
    );
  }

  void _filterData() {
    if (_selectedDate != null) {
      final bulan = _selectedDate!.month;
      final tahun = _selectedDate!.year;
      _fetchData(bulan: bulan, tahun: tahun);
    } else {
      _fetchData();
    }
    String monthYear = _monthYearController.text.isEmpty ? 'Belum dipilih' : _monthYearController.text;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Filter WIP: $monthYear')),
    );
  }

  void _exportToExcel() async {
    try {
      final excel = ex.Excel.createExcel();
      if (excel.sheets.keys.contains('Sheet1')) {
        excel.delete('Sheet1');
      }
      ex.Sheet? sheet;
      if (excel.sheets.containsKey('Laporan WIP')) {
        sheet = excel['Laporan WIP'];
      } else {
        sheet = excel['Laporan WIP'];
      }

      sheet.appendRow([
        ex.TextCellValue('KODE_BARANG'),
        ex.TextCellValue('NAMA_BARANG'),
        ex.TextCellValue('SAT'),
        ex.TextCellValue('JUMLAH'),
        ex.TextCellValue('KETERANGAN'),
      ]);

      for (final data in _data) {
        sheet.appendRow([
          ex.TextCellValue(data.kodeBarang ?? ''),
          ex.TextCellValue(data.namaBarang ?? ''),
          ex.TextCellValue(data.sat ?? ''),
          ex.TextCellValue(data.jumlah?.toString() ?? ''),
          ex.TextCellValue(data.keterangan ?? ''),
        ]);
      }

      final bytes = excel.encode();
      if (bytes == null) throw Exception('Excel encode failed');
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/laporan_wip.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      await OpenFilex.open(filePath);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File Excel berhasil dibuat dan dibuka')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal export Excel: $e')),
      );
    }
  }

  @override
  void dispose() {
    _monthYearController.dispose();
    super.dispose();
  }
}

class _MonthYearPickerDialog extends StatefulWidget {
  final DateTime selectedDate;

  const _MonthYearPickerDialog({required this.selectedDate});

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  late DateTime _tempDate;

  @override
  void initState() {
    super.initState();
    _tempDate = widget.selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pilih Bulan & Tahun'),
      content: SizedBox(
        width: 300,
        height: 300,
        child: Column(
          children: [
            // Year selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _tempDate = DateTime(_tempDate.year - 1, _tempDate.month);
                    });
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '${_tempDate.year}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _tempDate = DateTime(_tempDate.year + 1, _tempDate.month);
                    });
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Month grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  const months = [
                    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                    'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
                  ];
                  final isSelected = _tempDate.month == index + 1;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _tempDate = DateTime(_tempDate.year, index + 1);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          months[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_tempDate),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
