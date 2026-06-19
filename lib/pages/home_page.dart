import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];
  bool isLoading = true;

  // ← TAMBAHAN: menyimpan ID yang sedang diedit (null = mode tambah)
  int? selectedId;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiService.getMahasiswa();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> tambahData() async {
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return;
    }

    bool success = await ApiService.tambahMahasiswa(
      nim: nimController.text,
      nama: namaController.text,
    );

    if (success) {
      nimController.clear();
      namaController.clear();

      getData();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
    }
  }

  // ← TAMBAHAN: isi form dengan data yang dipilih untuk diedit
  void pilihUntukEdit(Mahasiswa mahasiswa) {
    setState(() {
      selectedId = mahasiswa.id;
      nimController.text = mahasiswa.nim;
      namaController.text = mahasiswa.nama;
    });
  }

  // ← TAMBAHAN: batalkan mode edit, kembali ke mode tambah
  void batalEdit() {
    setState(() {
      selectedId = null;
      nimController.clear();
      namaController.clear();
    });
  }

  // ← TAMBAHAN: fungsi ubah data (PUT)
  Future<void> ubahData() async {
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return;
    }

    bool success = await ApiService.ubahMahasiswa(
      id: selectedId!,
      nim: nimController.text,
      nama: namaController.text,
    );

    if (success) {
      setState(() {
        selectedId = null;
      });
      nimController.clear();
      namaController.clear();

      getData();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil diubah')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal mengubah data')));
    }
  }

  // ← TAMBAHAN: fungsi hapus data (DELETE) dengan konfirmasi dialog
  Future<void> hapusData(Mahasiswa mahasiswa) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus data ${mahasiswa.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    bool success = await ApiService.hapusMahasiswa(id: mahasiswa.id);

    if (success) {
      getData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menghapus data')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("REST API FLUTTER")),

      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              // ← TAMBAHAN: tampilkan tombol berbeda tergantung mode
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: selectedId == null ? tambahData : ubahData,
                      child: Text(selectedId == null ? 'Simpan' : 'Update'),
                    ),
                  ),

                  // ← Tombol Batal hanya muncul saat mode edit
                  if (selectedId != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: batalEdit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')),
                              title: Text(data.nama),
                              subtitle: Text(data.nim),

                              // ← TAMBAHAN: tombol edit dan hapus di trailing
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => pilihUntukEdit(data),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => hapusData(data),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
