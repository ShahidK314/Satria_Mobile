import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/master_data_service.dart';

class MasterDataScreen extends StatelessWidget {
  const MasterDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text(
            'Master Data',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
          backgroundColor: const Color(0xFF0F766E), // Emerald 700 / Teal
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            onTap: (_) => HapticFeedback.lightImpact(),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.yellowAccent,
            indicatorWeight: 4,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Jurusan', icon: Icon(Icons.school_rounded)),
              Tab(text: 'IKU', icon: Icon(Icons.show_chart_rounded)),
              Tab(text: 'Satuan', icon: Icon(Icons.category_rounded)),
            ],
          ),
        ),
        body: const TabBarView(
          physics: BouncingScrollPhysics(),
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
        if (result['status'] == 'success')
          _dataList = result['data'] ?? [];
        else
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Error'),
              backgroundColor: Colors.red,
            ),
          );
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStatus(int id, dynamic currentStatus) async {
    HapticFeedback.mediumImpact();
    final result = await _service.toggleStatus(widget.type, id, currentStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Berhasil diupdate'),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (result['status'] == 'success') _loadData();
    }
  }

  void _showForm(Map<String, dynamic>? item) {
    HapticFeedback.selectionClick();
    final isEdit = item != null;
    final textCtrl = TextEditingController(
      text: isEdit ? item[widget.titleField] : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit_document, color: Colors.teal),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEdit ? 'Edit Data' : 'Tambah Data',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: textCtrl,
                maxLines: widget.type == 'iku' ? 3 : 1,
                decoration: InputDecoration(
                  labelText: 'Nama / Deskripsi',
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (textCtrl.text.trim().isEmpty) return;
                    Navigator.pop(context);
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
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      _loadData();
                    }
                  },
                  child: const Text(
                    'Simpan Data',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F766E),
        elevation: 4,
        onPressed: () => _showForm(null),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F766E)),
            )
          : _dataList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_off_rounded,
                    size: 64,
                    color: Colors.teal.shade200,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Data Kosong',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                  const Text(
                    'Belum ada master data yang tersimpan.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: const Color(0xFF0F766E),
              onRefresh: _loadData,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
                itemCount: _dataList.length,
                itemBuilder: (context, index) {
                  final item = _dataList[index];
                  bool isActive = false;
                  dynamic currentStatusRaw = 0;
                  if (item.containsKey('is_active')) {
                    isActive =
                        item['is_active'] == 1 || item['is_active'] == '1';
                    currentStatusRaw = item['is_active'] ?? 0;
                  } else if (item.containsKey('status')) {
                    isActive = item['status'] == 'active';
                    currentStatusRaw = item['status'] ?? 'inactive';
                  }

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isActive
                            ? Colors.teal.shade200
                            : Colors.grey.shade300,
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item[widget.titleField] ?? '-',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: isActive
                                        ? const Color(0xFF0F172A)
                                        : Colors.grey.shade600,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isActive ? 'AKTIF' : 'NONAKTIF',
                                    style: TextStyle(
                                      color: isActive
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: Colors.blueGrey,
                                  size: 22,
                                ),
                                onPressed: () => _showForm(item),
                              ),
                              Switch.adaptive(
                                value: isActive,
                                activeColor: Colors.green,
                                inactiveThumbColor: Colors.red.shade300,
                                inactiveTrackColor: Colors.red.shade50,
                                onChanged: (val) =>
                                    _toggleStatus(item['id'], currentStatusRaw),
                              ),
                            ],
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
