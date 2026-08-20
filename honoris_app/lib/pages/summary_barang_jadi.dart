import 'package:flutter/material.dart';
import '../models/summary_barang_jadi_model.dart';
import '../services/summary_barang_jadi_service.dart';

class SummaryBarangJadiPage extends StatefulWidget {
  const SummaryBarangJadiPage({super.key});

  @override
  State<SummaryBarangJadiPage> createState() => _SummaryBarangJadiPageState();
}

class _SummaryBarangJadiPageState extends State<SummaryBarangJadiPage> {
  DateTime _tanggalAwal = DateTime.now().subtract(const Duration(days: 30));
  DateTime _tanggalAkhir = DateTime.now();
  final TextEditingController _filterController = TextEditingController();

  int _currentPage = 1;
  int _itemsPerPage = 50;
  int _totalItems = 0;
  int _totalPages = 1;

  List<SummaryBarangJadi> _summaryData = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _hasData = false;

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

    final response = await SummaryBarangJadiService.getSummaryBarangJadi(
      tanggalAwal: _formatDate(_tanggalAwal),
      tanggalAkhir: _formatDate(_tanggalAkhir),
      filter: _filterController.text,
      page: _currentPage,
      perPage: _itemsPerPage,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.success) {
          _summaryData = response.data;
          _hasData = _summaryData.isNotEmpty;
          _totalItems = response.totalItems ?? _summaryData.length;
          _totalPages = response.totalPages ?? (_totalItems / _itemsPerPage).ceil();
        } else {
          _errorMessage = response.message;
        }
      });
    }
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  void _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _tanggalAwal : _tanggalAkhir,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _tanggalAwal = picked;
        } else {
          _tanggalAkhir = picked;
        }
      });
    }
  }

  void _exportToExcel() async {
    setState(() {
      _isLoading = true;
    });

    final response = await SummaryBarangJadiService.exportToExcel(
      tanggalAwal: _formatDate(_tanggalAwal),
      tanggalAkhir: _formatDate(_tanggalAkhir),
      filter: _filterController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Summary Barang Jadi"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildHeader(isMobile),
            const SizedBox(height: 12),
            _buildFilterSection(isMobile),
            const SizedBox(height: 12),
            _buildReportSection(),
            const SizedBox(height: 12),
            Expanded(
              child: _buildDataSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LAPORAN SUMMARY BARANG JADI',
          style: TextStyle(
            fontSize: isMobile ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
      ],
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
      child: isMobile ? _buildMobileFilters() : _buildDesktopFilters(),
    );
  }

  Widget _buildMobileFilters() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildDateField('Tanggal Awal', _tanggalAwal, true)),
            const SizedBox(width: 8),
            Expanded(child: _buildDateField('Tanggal Akhir', _tanggalAkhir, false)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _filterController,
                decoration: const InputDecoration(
                  labelText: 'Filter Item (kode atau nama)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                _currentPage = 1;
                _loadData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopFilters() {
    return Row(
      children: [
        _buildDateField('Tanggal Awal', _tanggalAwal, true),
        const SizedBox(width: 12),
        _buildDateField('Tanggal Akhir', _tanggalAkhir, false),
        const SizedBox(width: 16),
        Expanded(
          child: TextField(
            controller: _filterController,
            decoration: const InputDecoration(
              labelText: 'Filter Item (kode atau nama)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () {
            _currentPage = 1;
            _loadData();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
          ),
          child: const Text('OK'),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime date, bool isStartDate) {
    return InkWell(
      onTap: () => _selectDate(isStartDate),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Text(
              '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
            ),
            const SizedBox(width: 8),
            const Icon(Icons.calendar_today, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildReportSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Laporan Summary Barang Jadi',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildDataSection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage));
    }

    if (!_hasData) {
      return const Center(child: Text("Tidak ada data"));
    }

    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: _buildResponsiveDataTable(isMobile),
            ),
          ),
        ),
        _buildBottomSection(),
      ],
    );
  }

  Widget _buildResponsiveDataTable(bool isMobile) {
    // Gunakan ukuran font lebih kecil dan padding lebih rapat untuk mobile
    final cellTextStyle = TextStyle(fontSize: isMobile ? 12 : 14);
    final cellPadding = EdgeInsets.symmetric(vertical: isMobile ? 4 : 8, horizontal: isMobile ? 6 : 12);

    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: IntrinsicColumnWidth(),
        2: IntrinsicColumnWidth(),
        3: IntrinsicColumnWidth(),
        4: IntrinsicColumnWidth(),
        5: IntrinsicColumnWidth(),
        6: IntrinsicColumnWidth(),
        7: IntrinsicColumnWidth(),
        8: IntrinsicColumnWidth(),
      },
      border: TableBorder.all(color: Colors.grey.shade300),
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.blue.shade50),
          children: [
            _tableHeaderCell('KODE', cellTextStyle, cellPadding),
            _tableHeaderCell('NAMA', cellTextStyle, cellPadding),
            _tableHeaderCell('SAT', cellTextStyle, cellPadding),
            _tableHeaderCell('SALDO AWAL', cellTextStyle, cellPadding),
            _tableHeaderCell('PEMASUKAN', cellTextStyle, cellPadding),
            _tableHeaderCell('PENGELUARAN', cellTextStyle, cellPadding),
            _tableHeaderCell('PENYESUAIAN', cellTextStyle, cellPadding),
            _tableHeaderCell('SALDO AKHIR', cellTextStyle, cellPadding),
            _tableHeaderCell('KETERANGAN', cellTextStyle, cellPadding),
          ],
        ),
        ..._summaryData.map((data) {
          return TableRow(
            children: [
              _tableCell(data.kodeBarang, cellTextStyle, cellPadding),
              _tableCell(data.namaBarang, cellTextStyle, cellPadding),
              _tableCell(data.sat, cellTextStyle, cellPadding),
              _tableCell(data.saldoAwal, cellTextStyle, cellPadding),
              _tableCell(data.pemasukan, cellTextStyle, cellPadding),
              _tableCell(data.pengeluaran, cellTextStyle, cellPadding),
              _tableCell(data.penyesuaian, cellTextStyle, cellPadding),
              _tableCell(data.saldoAkhir, cellTextStyle, cellPadding),
              _tableCell(data.keterangan, cellTextStyle, cellPadding),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _tableHeaderCell(String text, TextStyle style, EdgeInsets padding) {
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: style.copyWith(fontWeight: FontWeight.bold, color: Colors.blue.shade900),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _tableCell(String text, TextStyle style, EdgeInsets padding) {
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: style,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    );
  }

  Widget _buildBottomSection() {
    return Row(
      children: [
        ElevatedButton.icon(
          onPressed: _hasData ? _exportToExcel : null,
          icon: const Icon(Icons.file_download),
          label: const Text('Export ke Excel'),
        ),
        const Spacer(),
        Text('Total Pages: $_totalPages'),
        const SizedBox(width: 16),
        DropdownButton<int>(
          value: _itemsPerPage,
          items: [10, 25, 50, 100]
              .map((e) => DropdownMenuItem(value: e, child: Text("$e")))
              .toList(),
          onChanged: (value) {
            setState(() {
              _itemsPerPage = value!;
              _currentPage = 1;
            });
            _loadData();
          },
        ),
      ],
    );
  }
}