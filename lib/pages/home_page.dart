import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart' as qr_flutter;
import '../models/qrcode_model.dart';
import '../services/api_service.dart';
import 'qr_scanner_page.dart';
import 'generate_qr_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<QrCode>> _data;

  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  String? generatedData;

  @override
  void initState() {
    super.initState();
    _data = ApiService.fetchQrcodes();
  }

  void _refreshData() {
    setState(() {
      _data = ApiService.fetchQrcodes();
    });
  }

  void _showGenerateQRDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Generate QR Code'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _namaController,
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
                TextField(
                  controller: _nimController,
                  decoration: const InputDecoration(labelText: 'NIM'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  final nama = _namaController.text.trim();
                  final nim = _nimController.text.trim();

                  if (nama.isEmpty || nim.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nama dan NIM tidak boleh kosong'),
                      ),
                    );
                    return;
                  }

                  _namaController.clear();
                  _nimController.clear();
                  Navigator.pop(context); // Tutup dialog input

                  final data = '$nama|$nim';

                  showDialog(
                    context: context,
                    builder:
                        (_) => AlertDialog(
                          title: const Text('QR Code'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(data),
                              const SizedBox(height: 10),
                              qr_flutter.QrImageView(
                                data: '$nama|$nim',
                                version: qr_flutter.QrVersions.auto,
                                size: 200.0,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // Tutup dialog QR
                              },
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                  );
                },
                child: const Text('Generate'),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Mahasiswa'),
        centerTitle: true,
        leading: const Icon(Icons.qr_code),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const QrScannerPage(),
                        ),
                      ).then((_) => _refreshData());
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan QR'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GenerateQrPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Generate QR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Daftar QR Code:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<QrCode>>(
                future: _data,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Tidak ada data QR Code'));
                  }

                  return ListView.separated(
                    separatorBuilder:
                        (context, index) => const SizedBox(height: 10),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final qr = snapshot.data![index];
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(qr.nama),
                          subtitle: Text('NIM: ${qr.nim}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await ApiService.deleteQrcode(qr.id);
                              _refreshData();
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
