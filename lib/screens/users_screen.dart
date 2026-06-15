import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    HapticFeedback.mediumImpact();
    final result = await _adminService.toggleStatus(id, currentStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Berhasil'),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (result['status'] == 'success') _loadData();
    }
  }

  void _showFormDialog({Map<String, dynamic>? user}) {
    HapticFeedback.selectionClick();
    final bool isEdit = user != null;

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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool isSubmitting = false;

            return Padding(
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
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isEdit
                                ? Icons.manage_accounts_rounded
                                : Icons.person_add_rounded,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isEdit ? 'Edit Pengguna' : 'Pengguna Baru',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildFormInput(
                      'Nama Lengkap *',
                      Icons.badge_rounded,
                      namaCtrl,
                    ),
                    const SizedBox(height: 12),

                    if (!isEdit) ...[
                      _buildFormInput(
                        'Username (Tanpa Spasi) *',
                        Icons.alternate_email_rounded,
                        usernameCtrl,
                      ),
                      const SizedBox(height: 12),
                      _buildFormInput(
                        'Alamat Email *',
                        Icons.email_rounded,
                        emailCtrl,
                        isEmail: true,
                      ),
                      const SizedBox(height: 12),
                    ],

                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: selectedRole,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Role Akses *',
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: roles
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(
                                r,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setDialogState(() {
                        selectedRole = val;
                        if (val != 'Pengusul') selectedJurusan = null;
                      }),
                    ),
                    const SizedBox(height: 12),

                    if (selectedRole == 'Pengusul') ...[
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: selectedJurusan,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.grey,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Pilih Jurusan',
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('-- Pusat/Umum --'),
                          ),
                          ..._jurusanList.map(
                            (j) => DropdownMenuItem(
                              value: j['id'].toString(),
                              child: Text(
                                j['nama_jurusan'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setDialogState(() => selectedJurusan = val),
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: isEdit
                            ? 'Password Baru (Opsional)'
                            : 'Password *',
                        helperText: 'Minimal 8 karakter',
                        prefixIcon: const Icon(
                          Icons.lock_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (namaCtrl.text.isEmpty ||
                                    selectedRole == null ||
                                    (!isEdit &&
                                        (usernameCtrl.text.isEmpty ||
                                            emailCtrl.text.isEmpty ||
                                            passwordCtrl.text.isEmpty))) {
                                  HapticFeedback.heavyImpact();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Pastikan form bertanda * telah diisi!',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                HapticFeedback.lightImpact();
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
                                  response = await _adminService.updateUser(
                                    payload,
                                  );
                                } else {
                                  payload['username'] = usernameCtrl.text
                                      .replaceAll(' ', '');
                                  payload['email'] = emailCtrl.text;
                                  response = await _adminService.createUser(
                                    payload,
                                  );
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
                                      backgroundColor:
                                          response['status'] == 'success'
                                          ? Colors.green
                                          : Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  if (response['status'] == 'success') {
                                    Navigator.pop(context);
                                    _loadData();
                                  } else {
                                    setDialogState(() => isSubmitting = false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isEdit
                                    ? 'Simpan Perubahan'
                                    : 'Buat Pengguna Baru',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFormInput(
    String label,
    IconData icon,
    TextEditingController ctrl, {
    bool isEmail = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return const Color(0xFF0F172A); // Slate 900
      case 'direktur':
        return Colors.red.shade700;
      case 'ppk':
        return Colors.purple.shade700;
      case 'wd2':
        return Colors.indigo.shade700;
      case 'bendahara':
        return Colors.orange.shade800;
      case 'verifikator':
        return Colors.teal.shade700;
      default:
        return Colors.blue.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Manajemen Pengguna',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        backgroundColor: const Color(0xFF0F172A), // Slate 900
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _loadData();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        backgroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text(
          'Tambah User',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9)),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, username, email...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF0F172A),
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) {
                    HapticFeedback.selectionClick();
                    _loadData();
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: _filterJurusan.isEmpty ? null : _filterJurusan,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  hint: const Text(
                    '-- Filter Berdasarkan Jurusan --',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text(
                        '-- Semua Jurusan --',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ..._jurusanList.map(
                      (j) => DropdownMenuItem(
                        value: j['id'].toString(),
                        child: Text(
                          j['nama_jurusan'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _filterJurusan = val ?? '');
                    _loadData();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0F172A)),
                  )
                : _users.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.group_off_rounded,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Pengguna Tidak Ditemukan',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: const Color(0xFF0F172A),
                    onRefresh: _loadData,
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        80,
                      ), // Padding bawah lega untuk FAB
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        final isActive = user['is_active'] == 1;
                        final roleColor = _getRoleColor(user['role'] ?? '');

                        return Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isActive
                                  ? Colors.grey.shade200
                                  : Colors.red.shade200,
                              width: isActive ? 1.5 : 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: isActive
                                      ? roleColor.withOpacity(0.1)
                                      : Colors.red.shade50,
                                  child: Text(
                                    (user['nama'] ?? 'U')
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                      color: isActive ? roleColor : Colors.red,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              user['nama'] ?? '-',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                                color: isActive
                                                    ? const Color(0xFF0F172A)
                                                    : Colors.grey.shade600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: roleColor.withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              user['role'] ?? '-',
                                              style: TextStyle(
                                                color: roleColor,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 10,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '@${user['username']} • ${user['email']}',
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        user['nama_jurusan'] ?? 'Pusat/General',
                                        style: const TextStyle(
                                          color: Color(0xFF475569),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        color: Colors.blueGrey,
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          _showFormDialog(user: user),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(height: 8),
                                    Switch.adaptive(
                                      value: isActive,
                                      activeColor: Colors.green,
                                      inactiveThumbColor: Colors.red.shade300,
                                      inactiveTrackColor: Colors.red.shade50,
                                      onChanged: (_) => _toggleStatus(
                                        user['id'],
                                        user['is_active'],
                                      ),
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
