import 'package:flutter/material.dart';
import '../services/master_data_service.dart';

class MasterDataScreen extends StatelessWidget {
  const MasterDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // 3 Tabs: Jurusan, IKU, Satuan
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text(
            'Master Data',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.teal[700],
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            indicatorColor: Colors.yellowAccent,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Jurusan', icon: Icon(Icons.school)),
              Tab(text: 'IKU', icon: Icon(Icons.show_chart)),
              Tab(text: 'Satuan', icon: Icon(Icons.category)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            MasterDataTab(type: 'jurusan', titleField: 'nama_jurusan'),
            MasterDataTab(type: 'iku', titleField: 'deskripsi_iku'),
            MasterDataTab(type: 'satuan', titleField: 'nama_satuan'),
          ],
        ),
      ),
    );
  }
}

// Widget Tab Dinamis untuk memuat Data Jurusan / IKU / Satuan
class MasterDataTab extends StatefulWidget {
  final String type;
  final String titleField;

  const MasterDataTab({
    super.key,
    required this.type,
    required this.titleField,
  });

  @override
  State<MasterDataTab> createState() => _MasterDataTabState();
}

class _MasterDataTabState extends State<MasterDataTab> {
  final MasterDataService _service = MasterDataService();
  List<dynamic> _dataList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _service.fetchMaster(widget.type);

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          _dataList = result['data'] ?? [];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Error'),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStatus(int id, dynamic currentStatus) async {
    final result = await _service.toggleStatus(widget.type, id, currentStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Berhasil diupdate'),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
        ),
      );
      if (result['status'] == 'success') _loadData();
    }
  }

  void _showForm(Map<String, dynamic>? item) {
    final isEdit = item != null;
    final textCtrl = TextEditingController(
      text: isEdit ? item[widget.titleField] : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Data' : 'Tambah Data'),
        content: TextField(
          controller: textCtrl,
          maxLines: widget.type == 'iku' ? 3 : 1,
          decoration: InputDecoration(
            labelText: 'Nama / Deskripsi',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            onPressed: () async {
              if (textCtrl.text.trim().isEmpty) return;

              Navigator.pop(context); // Tutup dialog
              setState(() => _isLoading = true);

              Map<String, String> payload = {
                widget.titleField: textCtrl.text.trim(),
              };
              if (isEdit) payload['id'] = item['id'].toString();

              final res = await _service.saveMaster(
                widget.type,
                payload,
                isEdit,
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(res['message'] ?? 'Berhasil'),
                    backgroundColor: res['status'] == 'success'
                        ? Colors.green
                        : Colors.red,
                  ),
                );
                _loadData(); // Refresh Data
              }
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal[700],
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _dataList.isEmpty
          ? const Center(child: Text('Data masih kosong'))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _dataList.length,
                itemBuilder: (context, index) {
                  final item = _dataList[index];

                  bool isActive = false;
                  dynamic currentStatusRaw = 0;

                  if (item.containsKey('is_active')) {
                    // Untuk Jurusan dan Satuan
                    isActive =
                        item['is_active'] == 1 || item['is_active'] == '1';
                    currentStatusRaw = item['is_active'] ?? 0;
                  } else if (item.containsKey('status')) {
                    // Untuk IKU
                    isActive = item['status'] == 'active';
                    currentStatusRaw = item['status'] ?? 'inactive';
                  }

                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Text(
                        item[widget.titleField] ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        isActive ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          color: isActive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blueGrey,
                              size: 20,
                            ),
                            onPressed: () => _showForm(item),
                          ),
                          Switch(
                            value: isActive,
                            activeColor: Colors.green,
                            onChanged: (val) =>
                                _toggleStatus(item['id'], item['is_active']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
