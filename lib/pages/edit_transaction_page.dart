import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/transaction_model.dart';

class EditTransactionPage extends StatefulWidget {
  final TransactionModel transaction;
  const EditTransactionPage({super.key, required this.transaction});

  @override
  State<EditTransactionPage> createState() => _EditTransactionPageState();
}

class _EditTransactionPageState extends State<EditTransactionPage> {
  final SupabaseService service = SupabaseService();

  late TextEditingController categoryController;
  late TextEditingController amountController;
  late String type;

  String formatAmount(double amount) {
    String str = amount.toStringAsFixed(0);
    return str.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }

  @override
  void initState() {
    super.initState();

    // 🔒 CEK SESSION
    if (service.currentUserId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi login telah berakhir, silakan login ulang'),
          ),
        );
        Navigator.of(context).pop(false);
      });
      return;
    }

    // 🔹 INIT CONTROLLER
    categoryController = TextEditingController(
      text: widget.transaction.category,
    );

    amountController = TextEditingController(
      text: formatAmount(widget.transaction.amount),
    );

    type = widget.transaction.type;
  }

  @override
  void dispose() {
    categoryController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaksi'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// TIPE TRANSAKSI
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text('Pemasukan')),
                DropdownMenuItem(value: 'expense', child: Text('Pengeluaran')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => type = val);
                }
              },
              decoration: InputDecoration(
                labelText: 'Tipe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// KATEGORI
            TextField(
              controller: categoryController,
              decoration: InputDecoration(
                labelText: 'Kategori',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// NOMINAL
            TextField(
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Jumlah (Rp)',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// SIMPAN
            ElevatedButton(
              onPressed: () async {
                if (categoryController.text.trim().isEmpty ||
                    amountController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Harap isi semua field')),
                  );
                  return;
                }

                double amount;
                try {
                  final cleaned = amountController.text
                      .replaceAll('.', '')
                      .replaceAll(',', '.');

                  amount = double.parse(cleaned);
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Format nominal tidak valid'),
                    ),
                  );
                  return;
                }

                if (amount <= 0 || amount > 100000000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Nominal harus 1 – 100.000.000'),
                    ),
                  );
                  return;
                }

                final updatedTx = TransactionModel(
                  id: widget.transaction.id,
                  userId: widget.transaction.userId,
                  type: type,
                  amount: amount,
                  category: categoryController.text.trim(),
                  date: widget.transaction.date,
                );

                try {
                  await service.updateTransaction(updatedTx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Transaksi berhasil diperbarui'),
                    ),
                  );

                  // 🔥 KIRIM STATUS BERHASIL KE HOMEPAGE
                  Navigator.pop(context, true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Simpan Perubahan',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
