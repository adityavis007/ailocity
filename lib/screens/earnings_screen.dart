import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/dotted_divider.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/transaction_model.dart';
import '../models/user_profile.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  final dateFormat = DateFormat('dd.MMM.yyyy - hh:mm a');

  @override
  Widget build(BuildContext context) {
    final db = Provider.of<DatabaseService>(context);
    final auth = Provider.of<AuthService>(context);
    final userId = auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Text(
          "Earning Overview",
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: "Manrope",
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<UserProfile?>(
            stream: db.streamUserProfile(userId),
            builder: (context, userSnapshot) {
              final user = userSnapshot.data;
              
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                children: [

                  // 1. Balance & Stats
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: Column(
                      children: [
                        _buildBalanceCard(user?.walletBalance ?? 0.0, userId),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildStatBox("₹ ${(user?.totalEarned ?? 0).toInt()}", "Total Earned", const Color(0xFFE8F8F0), const Color(0xFF22C55E)),
                            const SizedBox(width: 12),
                            _buildStatBox("₹ 0", "Total Withdraw", const Color(0xFFEEF2FF), const Color(0xFF6366F1)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const DottedDivider(),
                  const SizedBox(height: 16),
                  
                  // 2. Transactions Section
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade100),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(22, 22, 22, 16),
                          child: Text("Recent Transaction", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
                        ),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 22), child: DottedDivider()),
                        
                        StreamBuilder<List<TransactionModel>>(
                          stream: db.streamUserTransactions(userId),
                          builder: (context, txSnapshot) {
                            if (txSnapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
                            final txs = txSnapshot.data ?? [];
                            if (txs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text("No transactions yet", style: TextStyle(color: Colors.black26))));

                            return Column(
                              children: txs.map((tx) => _buildTransactionItem(tx)).toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              );
            }
          ),
        ),
    );
  }

  Widget _buildBalanceCard(double balance, String userId) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF5ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Available Balance", style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600, decoration: TextDecoration.none)),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text("₹ ${balance.toInt()}", style: const TextStyle(color: Color(0xFF0F172A), fontSize: 32, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () => _showWithdrawDialog(balance, userId),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6A00),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: const Color(0xFFFF6A00).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: const Text("Withdraw", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.none, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String val, String label, Color bg, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(val, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 18, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.black45, fontSize: 11, fontWeight: FontWeight.w600, decoration: TextDecoration.none)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(TransactionModel tx) {
    final isCredit = tx.type == TransactionType.credit;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCredit ? const Color(0xFFF5F3FF) : const Color(0xFFFFF7ED), 
                  shape: BoxShape.circle
                ),
                child: Icon(isCredit ? Icons.campaign_outlined : Icons.account_balance_outlined, 
                  color: isCredit ? const Color(0xFF8B5CF6) : const Color(0xFFF97316), size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.title, 
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14, decoration: TextDecoration.none)
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(tx.status == TransactionStatus.completed ? "Completed" : "Processed", 
                          style: TextStyle(color: isCredit ? const Color(0xFF22C55E) : const Color(0xFFF97316), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.none)),
                        const SizedBox(width: 8),
                        Container(width: 1, height: 10, color: Colors.grey.shade200),
                        const SizedBox(width: 8),
                        Text(DateFormat('dd.MMM.yyyy - h:mm a').format(tx.timestamp), style: const TextStyle(color: Colors.black38, fontSize: 11, decoration: TextDecoration.none)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text("${isCredit ? '+' : '-'} ₹${tx.amount.toInt()}", 
                style: TextStyle(
                  color: isCredit ? const Color(0xFF22C55E) : const Color(0xFFEF4444), 
                  fontWeight: FontWeight.bold, fontSize: 15, decoration: TextDecoration.none
                )
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
        ],
      ),
    );
  }

  void _showWithdrawDialog(double balance, String userId) {
    final TextEditingController amountController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Withdraw Funds", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Enter Amount",
                prefixText: "₹ ",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                double amt = double.tryParse(amountController.text) ?? 0;
                if (amt > 0 && amt <= balance) {
                  await Provider.of<DatabaseService>(context, listen: false).requestWithdrawal(userId, amt);
                  if (context.mounted) Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid amount or insufficient balance")));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6A00),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Confirm Withdrawal", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
