import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_exit.dart';

void main() {
  runApp(const MyApp());
}

// Model OOP untuk menyimpan data mahasiswa.
class Mahasiswa {
  final String nim;
  final String nama;
  final String jurusan;

  Mahasiswa({required this.nim, required this.nama, required this.jurusan});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF005C53);
    const Color secondaryColor = Color(0xFFF28B30);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manajemen Mahasiswa',
      theme: ThemeData(
        textTheme: GoogleFonts.dmSansTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: secondaryColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F4EE),
        useMaterial3: true,
      ),
      home: const MahasiswaPage(),
    );
  }
}

// Halaman utama menggunakan StatefulWidget agar UI bisa diperbarui dengan setState.
class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  // Controller untuk menangkap input dari form.
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jurusanController = TextEditingController();

  // Penyimpanan data in-memory menggunakan List.
  final List<Mahasiswa> _dataMahasiswa = [];

  // Penanda untuk menampilkan/menyembunyikan daftar data.
  bool _showList = false;

  @override
  void dispose() {
    // Membersihkan controller agar tidak terjadi memory leak.
    _nimController.dispose();
    _namaController.dispose();
    _jurusanController.dispose();
    super.dispose();
  }

  // Helper untuk menampilkan notifikasi singkat.
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // Menyimpan data mahasiswa baru setelah validasi.
  void _simpanMahasiswa() {
    final String nim = _nimController.text.trim();
    final String nama = _namaController.text.trim();
    final String jurusan = _jurusanController.text.trim();

    if (nim.isEmpty || nama.isEmpty || jurusan.isEmpty) {
      _showSnackBar('Semua field wajib diisi.', isError: true);
      return;
    }

    final bool nimSudahAda = _dataMahasiswa.any((m) => m.nim == nim);
    if (nimSudahAda) {
      _showSnackBar('NIM sudah terdaftar. Gunakan NIM lain.', isError: true);
      return;
    }

    setState(() {
      _dataMahasiswa.add(Mahasiswa(nim: nim, nama: nama, jurusan: jurusan));
    });

    _showSnackBar('Data mahasiswa berhasil disimpan.');
    _namaController.clear();
    _jurusanController.clear();
  }

  // Menghapus data mahasiswa berdasarkan NIM yang diinput.
  void _hapusMahasiswa() {
    final String nim = _nimController.text.trim();

    if (nim.isEmpty) {
      _showSnackBar('Masukkan NIM untuk menghapus data.', isError: true);
      return;
    }

    final int index = _dataMahasiswa.indexWhere((m) => m.nim == nim);
    if (index == -1) {
      _showSnackBar('Data dengan NIM tersebut tidak ditemukan.', isError: true);
      return;
    }

    setState(() {
      _dataMahasiswa.removeAt(index);
    });

    _showSnackBar('Data mahasiswa berhasil dihapus.');
    _nimController.clear();
  }

  // Menghapus data mahasiswa berdasarkan index pada daftar.
  void _hapusMahasiswaByIndex(int index) {
    final String nim = _dataMahasiswa[index].nim;
    setState(() {
      _dataMahasiswa.removeAt(index);
    });
    _showSnackBar('Data mahasiswa dengan NIM $nim berhasil dihapus.');
  }

  // Menampilkan dialog edit data mahasiswa (nama dan jurusan).
  Future<void> _editMahasiswa(int index) async {
    final Mahasiswa mahasiswa = _dataMahasiswa[index];
    final TextEditingController namaEditController =
        TextEditingController(text: mahasiswa.nama);
    final TextEditingController jurusanEditController =
        TextEditingController(text: mahasiswa.jurusan);

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Data Mahasiswa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                enabled: false,
                decoration: InputDecoration(
                  labelText: 'NIM',
                  border: const OutlineInputBorder(),
                  hintText: mahasiswa.nim,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaEditController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jurusanEditController,
                decoration: const InputDecoration(
                  labelText: 'Jurusan',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final String namaBaru = namaEditController.text.trim();
                final String jurusanBaru = jurusanEditController.text.trim();

                if (namaBaru.isEmpty || jurusanBaru.isEmpty) {
                  _showSnackBar('Nama dan jurusan tidak boleh kosong.', isError: true);
                  return;
                }

                setState(() {
                  _dataMahasiswa[index] = Mahasiswa(
                    nim: mahasiswa.nim,
                    nama: namaBaru,
                    jurusan: jurusanBaru,
                  );
                });

                Navigator.pop(context);
                _showSnackBar('Data mahasiswa berhasil diperbarui.');
              },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        );
      },
    );

    namaEditController.dispose();
    jurusanEditController.dispose();
  }

  // Menampilkan seluruh data mahasiswa dalam ListView.builder.
  void _tampilData() {
    setState(() {
      _showList = true;
    });

    _showSnackBar('Seluruh data mahasiswa ditampilkan.');
  }

  Future<void> _keluarAplikasi() async {
    await closeApp();
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF28B30), width: 1.6),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
    bool isPrimary = false,
  }) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: isPrimary ? const Color(0xFFF28B30) : const Color(0xFF005C53),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF6EFE4), Color(0xFFD9EBE7)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF005C53),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard Mahasiswa',
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Kelola data dengan cepat, rapi, dan aman.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text('${_dataMahasiswa.length} Data'),
                            avatar: const Icon(Icons.groups_2_outlined, size: 18),
                          ),
                          Chip(
                            label: Text(_showList ? 'Daftar Aktif' : 'Daftar Tersembunyi'),
                            avatar: Icon(
                              _showList ? Icons.visibility : Icons.visibility_off,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInputField(
                          controller: _nimController,
                          label: 'NIM',
                          icon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildInputField(
                          controller: _namaController,
                          label: 'Nama Lengkap',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 12),
                        _buildInputField(
                          controller: _jurusanController,
                          label: 'Jurusan',
                          icon: Icons.school_outlined,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildActionButton(
                              onPressed: _simpanMahasiswa,
                              label: 'Simpan',
                              icon: Icons.save_outlined,
                              isPrimary: true,
                            ),
                            _buildActionButton(
                              onPressed: _hapusMahasiswa,
                              label: 'Hapus',
                              icon: Icons.delete_outline,
                            ),
                            _buildActionButton(
                              onPressed: _tampilData,
                              label: 'Tampil',
                              icon: Icons.visibility_outlined,
                            ),
                            _buildActionButton(
                              onPressed: _keluarAplikasi,
                              label: 'Keluar',
                              icon: Icons.logout,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: !_showList
                        ? Center(
                            child: Text(
                              'Klik tombol Tampil untuk melihat data mahasiswa.',
                              style: textTheme.bodyMedium,
                            ),
                          )
                        : _dataMahasiswa.isEmpty
                        ? Center(
                            child: Text(
                              'Belum ada data mahasiswa.',
                              style: textTheme.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            itemCount: _dataMahasiswa.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final Mahasiswa mahasiswa = _dataMahasiswa[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x15000000),
                                      blurRadius: 10,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFF005C53),
                                    foregroundColor: Colors.white,
                                    child: Text('${index + 1}'),
                                  ),
                                  title: Text(
                                    mahasiswa.nama,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'NIM: ${mahasiswa.nim}\nJurusan: ${mahasiswa.jurusan}',
                                    ),
                                  ),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton.filledTonal(
                                        onPressed: () => _editMahasiswa(index),
                                        icon: const Icon(Icons.edit_outlined),
                                        tooltip: 'Edit',
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton.filledTonal(
                                        onPressed: () => _hapusMahasiswaByIndex(index),
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFFFFE8E4),
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Color(0xFFB62323),
                                        ),
                                        tooltip: 'Hapus',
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
          ),
        ),
      ),
    );
  }
}
