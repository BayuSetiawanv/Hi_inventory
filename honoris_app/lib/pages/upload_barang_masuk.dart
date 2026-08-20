import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/upload_barang_masuk_model.dart';
import '../services/upload_barang_masuk_service.dart';

class UploadBarangMasukPage extends StatefulWidget {
  const UploadBarangMasukPage({super.key});
  
  @override
  State<UploadBarangMasukPage> createState() => _UploadBarangMasukPageState();
}

class _UploadBarangMasukPageState extends State<UploadBarangMasukPage> {
  int _currentPage = 1;
  int _itemsPerPage = 10;
  int _totalItems = 0;
  int _totalPages = 1;
  
  List<UploadBarangMasuk> _uploadData = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _hasData = false;

  @override
  void initState() {
    super.initState();
    // Jangan load data di awal, tunggu user upload/import/remove
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await UploadBarangMasukService.getUploadedData(
        page: _currentPage,
        perPage: _itemsPerPage,
      );

      setState(() {
        _isLoading = false;
        if (response.success) {
          _uploadData = response.data;
          _totalItems = response.totalRecords ?? 0;
          _totalPages = response.totalPages ?? 1;
          _hasData = _uploadData.isNotEmpty;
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
                  _buildPreviewSection(),
                  const SizedBox(height: 16),
                  _buildActionButtons(isMobile),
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
          'UPLOAD BARANG MASUK',
          style: TextStyle(
            fontSize: isMobile ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'UPLOAD DATA, User: epte Group: epte',
          style: TextStyle(
            fontSize: isMobile ? 12 : 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade300),
      ),
      child: const Text(
        'Preview Upload By Userid',
        style: TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _importUpload,
                  icon: const Icon(Icons.file_upload, size: 16),
                  label: const Text('Import/Upload'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _removeData,
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Remove'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _exportStrukturFile,
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Export Struktur File'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        ElevatedButton.icon(
          onPressed: _importUpload,
          icon: const Icon(Icons.file_upload, size: 16),
          label: const Text('Import/Upload'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: _removeData,
          icon: const Icon(Icons.delete, size: 16),
          label: const Text('Remove'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: _exportStrukturFile,
          icon: const Icon(Icons.download, size: 16),
          label: const Text('Export Struktur File'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSection() {
    return Container(
      height: 400,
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
          _buildPagination(),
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
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: _buildDataTable(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_upload_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada data yang diupload',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Klik "Import/Upload" untuk mengupload file Excel\natau "Export Struktur File" untuk download template',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable() {
    return SizedBox(
      width: 1300,
      child: DataTable(
        columnSpacing: 8,
        horizontalMargin: 12,
        headingRowHeight: 40,
        dataRowMinHeight: 35,
        dataRowMaxHeight: 35,
        headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
        columns: const [
          DataColumn(label: Text('NoFile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('JENIS DOC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NO BC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('TGL BC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NO PO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('TGL IN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NO SJ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('VENDOR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NAMA VENDOR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('KODE BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NAMA BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('SATUAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('JUMLAH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('NILAI BARANG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('CURR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          DataColumn(label: Text('REMARK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
        ],
        rows: _uploadData.map((data) => DataRow(
          cells: [
            DataCell(Text(data.noFile, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.jenisDoc, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.noBC, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.tglBC, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.noPO, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.tglIn, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.noSJ, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.vendor, style: const TextStyle(fontSize: 9))),
            DataCell(Container(
              width: 100,
              child: Text(data.namaVendor, style: const TextStyle(fontSize: 9)),
            )),
            DataCell(Text(data.kodeBarang, style: const TextStyle(fontSize: 9))),
            DataCell(Container(
              width: 120,
              child: Text(data.namaBarang, style: const TextStyle(fontSize: 9)),
            )),
            DataCell(Text(data.satuan, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.jumlah, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.nilaiBarang, style: const TextStyle(fontSize: 9))),
            DataCell(Text(data.curr, style: const TextStyle(fontSize: 9))),
            DataCell(Container(
              width: 100,
              child: Text(data.remark, style: const TextStyle(fontSize: 9)),
            )),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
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
      ),
    );
  }

  void _importUpload() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        allowMultiple: false,
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        
        setState(() {
          _isLoading = true;
        });

        final uploadResult = await UploadBarangMasukService.uploadExcelFile(file);

        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;

        if (uploadResult.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadResult.message),
              backgroundColor: Colors.green,
            ),
          );
          // Reload data after successful upload
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(uploadResult.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeData() async {
    if (!_hasData) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk dihapus')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin menghapus semua data upload?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              setState(() {
                _isLoading = true;
              });

              final result = await UploadBarangMasukService.removeAllData();

              setState(() {
                _isLoading = false;
              });

              if (!mounted) return;

              if (result['success']) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message']),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadData(); // Reload data
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message']),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _exportStrukturFile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await UploadBarangMasukService.downloadTemplate();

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
