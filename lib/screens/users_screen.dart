import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final AdminService _adminService = AdminService();

  List<dynamic> _users = [];
  List<dynamic> _jurusanList = [];
  bool _isLoading = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _filterJurusan = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _adminService.fetchUsers(
      search: _searchCtrl.text,
      jurusan: _filterJurusan,
    );

    if (mounted) {
      setState(() {
        if (result['status'] == 'success') {
          _users = result['data']['users'] ?? [];
          _jurusanList = result['data']['jurusan'] ?? [];
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStatus(int id, int currentStatus) async {
    final result = await _adminService.toggleStatus(id, currentStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Berhasil'),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
        ),
      );
      if (result['status'] == 'success') _loadData();
    }
  }

  // 👇 FORM POPUP PINTAR UNTUK TAMBAH/EDIT USER 👇
  void _showFormDialog({Map<String, dynamic>? user}) {
    final bool isEdit = user != null;

    // Controllers
    final TextEditingController namaCtrl = TextEditingController(
      text: isEdit ? user['nama'] : '',
    );
    final TextEditingController usernameCtrl = TextEditingController(
      text: isEdit ? user['username'] : '',
    );
    final TextEditingController emailCtrl = TextEditingController(
      text: isEdit ? user['email'] : '',
    );
    final TextEditingController passwordCtrl = TextEditingController();

    // Dropdown States
    String? selectedRole = isEdit ? user['role'] : null;
    String? selectedJurusan = isEdit && user['jurusan_id'] != null
        ? user['jurusan_id'].toString()
        : null;

    final List<String> roles = [
      'Pengusul',
      'Verifikator',
      'WD2',
      'PPK',
      'Bendahara',
      'Admin',
      'Direktur',
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool isSubmitting = false;

            return AlertDialog(
              title: Text(
                isEdit ? 'Edit User' : 'Tambah User',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Username & Email hanya bisa diisi saat Tambah User (Berdasarkan API Laravel)
                    if (!isEdit) ...[
                      TextField(
                        controller: usernameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Username (Tanpa Spasi)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // 1. Dropdown Role
                    DropdownButtonFormField<String>(
                      isExpanded: true, // 👇 TAMBAHKAN INI
                      value: selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Role Akses',
                        border: OutlineInputBorder(),
                      ),
                      items: roles
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(
                                r,
                                overflow: TextOverflow.ellipsis,
                              ), // Tambahkan ellipsis agar teks panjang dipotong rapi
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          selectedRole = val;
                          if (val != 'Pengusul') selectedJurusan = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // 2. Dropdown Jurusan (Hanya muncul jika Pengusul)
                    if (selectedRole == 'Pengusul') ...[
                      DropdownButtonFormField<String>(
                        isExpanded: true, // 👇 DAN TAMBAHKAN INI
                        value: selectedJurusan,
                        decoration: const InputDecoration(
                          labelText: 'Jurusan',
                          border: OutlineInputBorder(),
                        ),
                        items: _jurusanList
                            .map(
                              (j) => DropdownMenuItem(
                                value: j['id'].toString(),
                                child: Text(
                                  j['nama_jurusan'],
                                  overflow: TextOverflow.ellipsis,
                                ), // Tambahkan ellipsis
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedJurusan = val),
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: isEdit
                            ? 'Password Baru (Kosongkan jika tidak diubah)'
                            : 'Password',
                        border: const OutlineInputBorder(),
                        helperText: 'Minimal 8 karakter',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (namaCtrl.text.isEmpty || selectedRole == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nama dan Role wajib diisi!'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setDialogState(() => isSubmitting = true);

                          Map<String, dynamic> payload = {
                            'nama': namaCtrl.text,
                            'role': selectedRole,
                          };

                          if (selectedJurusan != null)
                            payload['jurusan_id'] = selectedJurusan;
                          if (passwordCtrl.text.isNotEmpty)
                            payload['password'] = passwordCtrl.text;

                          Map<String, dynamic> response;
                          if (isEdit) {
                            payload['id'] = user['id'].toString();
                            response = await _adminService.updateUser(payload);
                          } else {
                            payload['username'] = usernameCtrl.text;
                            payload['email'] = emailCtrl.text;
                            response = await _adminService.createUser(payload);
                          }

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  response['message'] ??
                                      (isEdit
                                          ? 'Berhasil update user'
                                          : 'Berhasil tambah user'),
                                ),
                                backgroundColor: response['status'] == 'success'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                            if (response['status'] == 'success') {
                              Navigator.pop(context);
                              _loadData(); // Refresh list data
                            } else {
                              setDialogState(() => isSubmitting = false);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  // 👆 ========================================== 👆

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.black87;
      case 'direktur':
        return Colors.red;
      case 'ppk':
        return Colors.purple;
      case 'wd2':
        return Colors.indigo;
      case 'bendahara':
        return Colors.orange;
      case 'verifikator':
        return Colors.teal;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Manajemen Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        backgroundColor: Colors.blue[700],
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, username, email...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _loadData(),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _filterJurusan.isEmpty ? null : _filterJurusan,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  hint: const Text('-- Semua Jurusan --'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('-- Semua Jurusan --'),
                    ),
                    ..._jurusanList.map(
                      (j) => DropdownMenuItem(
                        value: j['id'].toString(),
                        child: Text(j['nama_jurusan']),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _filterJurusan = val ?? '');
                    _loadData();
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                ? const Center(child: Text('Tidak ada pengguna ditemukan'))
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        final isActive = user['is_active'] == 1;
                        final roleColor = _getRoleColor(user['role'] ?? '');

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        user['nama'] ?? '-',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: roleColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        user['role'] ?? '-',
                                        style: TextStyle(
                                          color: roleColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${user['username']} • ${user['email']}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  user['nama_jurusan'] ?? 'Pusat/General',
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const Divider(height: 24),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? Colors.green[50]
                                            : Colors.red[50],
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isActive
                                              ? Colors.green[200]!
                                              : Colors.red[200]!,
                                        ),
                                      ),
                                      child: Text(
                                        isActive
                                            ? 'Status: Aktif'
                                            : 'Status: Nonaktif',
                                        style: TextStyle(
                                          color: isActive
                                              ? Colors.green[700]
                                              : Colors.red[700],
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.blueGrey,
                                            size: 20,
                                          ),
                                          onPressed: () => _showFormDialog(
                                            user: user,
                                          ), // Panggil form mode Edit
                                          tooltip: 'Edit',
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            isActive
                                                ? Icons.block
                                                : Icons.check_circle,
                                            color: isActive
                                                ? Colors.red
                                                : Colors.green,
                                            size: 20,
                                          ),
                                          onPressed: () => _toggleStatus(
                                            user['id'],
                                            user['is_active'],
                                          ),
                                          tooltip: isActive
                                              ? 'Nonaktifkan'
                                              : 'Aktifkan',
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                      ],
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
          ),
        ],
      ),
    );
  }
}
