import 'package:flutter/material.dart';
import '../models/summary_bahan_baku_model.dart';
import '../services/summary_bahan_baku_service.dart';

class SummaryBahanBakuPage extends StatefulWidget {
  const SummaryBahanBakuPage({super.key});
  
  @override
  State<SummaryBahanBakuPage> createState() => _SummaryBahanBakuPageState();
}

class _SummaryBahanBakuPageState extends State<SummaryBahanBakuPage> {
  DateTime _tanggalAwal = DateTime.now().subtract(const Duration(days: 30));
  DateTime _tanggalAkhir = DateTime.now();
  final TextEditingController _filterController = TextEditingController();
  
  int _currentPage = 1;
  int _itemsPerPage = 50;
  int _totalItems = 0;
  int _totalPages = 1;
  
  List<SummaryBahanBaku> _summaryData = [];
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

    try {
      final response = await SummaryBahanBakuService.getSummaryBahanBaku(
        tanggalAwal: SummaryBahanBakuService.formatDateForAPI(_tanggalAwal),
        tanggalAkhir: SummaryBahanBakuService.formatDateForAPI(_tanggalAkhir),
        filter: _filterController.text.isEmpty ? null : _filterController.text,
        page: _currentPage,
        perPage: _itemsPerPage,
      );

      setState(() {
        _isLoading = false;
        if (response.success) {
          _summaryData = response.data;
          _totalItems = response.totalRecords ?? 0;
          _totalPages = response.totalPages ?? 1;
          _hasData = _summaryData.isNotEmpty;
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
                  _buildHeader(isMobile),
                  SizedBox(height: isMobile ? 12 : 24),
                  _buildFilterSection(isMobile),
                  const SizedBox(height: 16),
                  _buildReportSection(),
                  const SizedBox(height: 16),
                  _buildDataSection(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LAPORAN SUMMARY BAHAN BAKU',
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
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _currentPage = 1;
                });
                _loadData();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                minimumSize: const Size(60, 40),
              ),
              child: const Text('OK', style: TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopFilters() {
    return Row(
      children: [
        Flexible(child: _buildDateField('Tanggal Awal', _tanggalAwal, true)),
        const SizedBox(width: 12),
        Flexible(child: _buildDateField('Tanggal Akhir', _tanggalAkhir, false)),
        const SizedBox(width: 16),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _filterController,
                  decoration: const InputDecoration(
                    labelText: 'Filter Item (kode atau nama)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _currentPage = 1;
                  });
                  _loadData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  minimumSize: const Size(60, 40),
                ),
                child: const Text('OK', style: TextStyle(fontSize: 14)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime date, bool isStartDate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () => _selectDate(isStartDate),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 8),
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade300),
      ),
      child: const Text(
        'Laporan Summary Bahan Baku',
        style: TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDataSection() {
    return Container(
      height: 450,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Expanded(
            child: _buildContent(),
          ),
          _buildBottomSection(),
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

    if (!_hasData) {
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
              'Tidak ada data summary bahan baku',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: _buildResponsiveDataTable(isMobile),
    );
  }

  Widget _buildResponsiveDataTable(bool isMobile) {
    final cellTextStyle = TextStyle(fontSize: isMobile ? 11 : 14);
    final cellPadding = EdgeInsets.symmetric(vertical: isMobile ? 3 : 8, horizontal: isMobile ? 4 : 12);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: isMobile ? 800 : 1000),
        child: Table(
          columnWidths: {
            0: FlexColumnWidth(1),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1),
            3: FlexColumnWidth(1.2),
            4: FlexColumnWidth(1.2),
            5: FlexColumnWidth(1.2),
            6: FlexColumnWidth(1.2),
            7: FlexColumnWidth(1.2),
            8: FlexColumnWidth(2),
          },
          border: TableBorder.all(color: Colors.grey.shade300),
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.blue.shade50),
              children: [
                _tableHeaderCell('KODE BARANG', cellTextStyle, cellPadding),
                _tableHeaderCell('NAMA BARANG', cellTextStyle, cellPadding),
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
        ),
      ),
    );
  }

  Widget _tableHeaderCell(String text, TextStyle style, EdgeInsets padding) {
    return Container(
      constraints: const BoxConstraints(minWidth: 80, maxWidth: 180),
      padding: padding,
      child: Text(
        text,
        style: style.copyWith(fontWeight: FontWeight.bold, color: Colors.blue.shade900),
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    );
  }

  Widget _tableCell(String text, TextStyle style, EdgeInsets padding) {
    return Container(
      constraints: const BoxConstraints(minWidth: 80, maxWidth: 180),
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _hasData ? _exportToExcel : null,
                icon: const Icon(Icons.file_download, size: 16),
                label: const Text('Export ke Excel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Row(
      children: [
        DropdownButton<int>(
          value: _itemsPerPage,
          items: [10, 25, 50, 100].map((value) => DropdownMenuItem(
            value: value,
            child: Text('$value'),
          )).toList(),
          onChanged: (value) {
            setState(() {
              _itemsPerPage = value!;
              _currentPage = 1;
            });
            _loadData();
          },
        ),
        const SizedBox(width: 16),
        
        IconButton(
          onPressed: _currentPage > 1 ? () {
            setState(() => _currentPage = 1);
            _loadData();
          } : null,
          icon: const Icon(Icons.first_page),
        ),
        IconButton(
          onPressed: _currentPage > 1 ? () {
            setState(() => _currentPage--);
            _loadData();
          } : null,
          icon: const Icon(Icons.chevron_left),
        ),
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('Page $_currentPage of $_totalPages'),
        ),
        
        IconButton(
          onPressed: _currentPage < _totalPages ? () {
            setState(() => _currentPage++);
            _loadData();
          } : null,
          icon: const Icon(Icons.chevron_right),
        ),
        IconButton(
          onPressed: _currentPage < _totalPages ? () {
            setState(() => _currentPage = _totalPages);
            _loadData();
          } : null,
          icon: const Icon(Icons.last_page),
        ),
        
        const Spacer(),
        
        Text(
          'Displaying ${(_currentPage - 1) * _itemsPerPage + 1} to ${_currentPage * _itemsPerPage > _totalItems ? _totalItems : _currentPage * _itemsPerPage} of $_totalItems items',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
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

    try {
      final result = await SummaryBahanBakuService.exportToExcel(
        tanggalAwal: SummaryBahanBakuService.formatDateForAPI(_tanggalAwal),
        tanggalAkhir: SummaryBahanBakuService.formatDateForAPI(_tanggalAkhir),
        filter: _filterController.text.isEmpty ? null : _filterController.text,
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
