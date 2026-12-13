import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../models/receipt_model.dart';
import '../providers/receipt_provider.dart';

class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() =>
      _ScanReceiptScreenState();
}

class _ScanReceiptScreenState
    extends State<ScanReceiptScreen> {
  Future<void> _pickFromGallery() async {
    await context
        .read<ReceiptProvider>()
        .pickAndScanReceipt();
  }

  Future<void> _takePhoto() async {
    await context
        .read<ReceiptProvider>()
        .captureAndScanReceipt();
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<ReceiptProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Struk'),
        actions: [
          IconButton(
            onPressed: provider.isProcessing
                ? null
                : () {
                    provider.clearReceipt();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: provider.isProcessing
            ? _buildProcessing()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    _buildImagePreview(
                      provider.lastImage,
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _takePhoto,
                            icon: const Icon(
                              Icons.camera_alt,
                            ),
                            label:
                                const Text('Kamera'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _pickFromGallery,
                            icon: const Icon(
                              Icons.photo_library,
                            ),
                            label:
                                const Text('Galeri'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    if (provider.error != null)
                      _buildError(
                        provider.error!,
                      ),

                    if (provider.currentReceipt !=
                        null)
                      _buildReceiptResult(
                        provider.currentReceipt!,
                      ),

                    if (provider.currentReceipt ==
                            null &&
                        provider.error == null)
                      _buildInstruction(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildProcessing() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            const Text(
              'Sedang membaca struk...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Google ML Kit sedang mengekstraksi '
              'teks dari gambar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(File? image) {
    if (image == null) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(16),
          color: Colors.grey.shade100,
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: const Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada gambar struk',
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(16),
      child: Image.file(
        image,
        height: 300,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildInstruction() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.document_scanner_outlined,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Cara menggunakan scan struk',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ambil foto struk menggunakan kamera '
              'atau pilih gambar dari galeri. '
              'Aplikasi akan membaca teks secara otomatis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptResult(
    RecognizedReceipt receipt,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Hasil Pembacaan Struk',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            _buildInfoRow(
              'Nama Toko',
              receipt.storeName,
            ),

            const Divider(),

            _buildInfoRow(
              'Total',
              CurrencyFormatter.format(
                receipt.total,
              ),
            ),

            const Divider(),

            _buildInfoRow(
              'Tanggal',
              receipt.purchaseDate == null
                  ? 'Tidak ditemukan'
                  : DateFormatter.format(
                      receipt.purchaseDate!,
                    ),
            ),

            if (receipt.items.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Item',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              ...receipt.items.map(
                (item) =>
                    _buildItem(item),
              ),
            ],

            const SizedBox(height: 20),

            const Text(
              'Teks OCR',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(8),
              ),
              child: Text(
                receipt.rawText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(ReceiptItem item) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(item.name),
      subtitle:
          Text('Jumlah: ${item.quantity}'),
      trailing: Text(
        CurrencyFormatter.format(
          item.price,
        ),
      ),
    );
  }
}