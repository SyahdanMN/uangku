import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // REGISTER
  Future<String?> signUp(String email, String password, String name) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Tambahkan nama ke tabel profile
        try {
          await supabase.from('profile').insert({
            'id': response.user!.id,
            'name': name,
          });
        } catch (e) {
          // Jika insert profile gagal, tapi user berhasil dibuat, lanjutkan
          print('Profile insert failed: $e');
        }
        return null; // berhasil
      }

      // Jika gagal
      return response.session == null ? "Gagal register" : null;
    } catch (e) {
      return e.toString(); // tangkap error
    }
  }

  // LOGIN
  Future<String?> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session != null) {
        return null; // login berhasil
      } else {
        return "Email atau password salah";
      }
    } catch (e) {
      return e.toString();
    }
  }

  // LOGOUT
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // GET CURRENT USER ID
  String? get currentUserId => supabase.auth.currentUser?.id;

  // TRANSAKSI
  Future<List<TransactionModel>> getTransactions(String userId) async {
    if (userId.isEmpty) return [];

    final data = await supabase
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false)
        .limit(10000);

    final transactions = (data as List<dynamic>)
        .map((e) => TransactionModel.fromMap(e))
        .toList();
    return transactions;
  }

  Future<void> addTransaction(TransactionModel tx) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not logged in');

    await supabase.from('transactions').insert({
      'user_id': userId,
      'type': tx.type,
      'amount': tx.amount,
      'category': tx.category,
      'date': tx.date.toIso8601String(),
    });
  }

  Future<void> deleteTransaction(String id) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not logged in');

    await supabase
        .from('transactions')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not logged in');

    print(
      'Updating transaction id: ${tx.id}, userId: $userId, amount: ${tx.amount}',
    );
    await supabase
        .from('transactions')
        .update({
          'type': tx.type,
          'amount': tx.amount,
          'category': tx.category,
          'date': tx.date.toIso8601String(),
        })
        .eq('id', tx.id)
        .eq('user_id', userId);
    print('Update query executed');
  }
}
