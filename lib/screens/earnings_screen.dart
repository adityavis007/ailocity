import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showWithdrawBottomSheet(BuildContext context, double balance) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WithdrawBottomSheet(balance: balance),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("My Earnings", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Column(
          children: [
            // 1. Available Balance Card
            _buildBalanceCard(user?.walletBalance ?? 0.0),
            const SizedBox(height: 24),

            // 2. Grid Stats
            _buildStatsGrid(user),
            const SizedBox(height: 24),

            // 3. KYC Status Card
            _buildKYCBanner(),
            const SizedBox(height: 32),

            // 4. Segmented Tabs Header
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFFF97316),
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.black38,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                tabs: const [Tab(text: "Transactions"), Tab(text: "Withdrawals")],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 5. Dynamic Content Area
            SizedBox(
              height: 400,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTransactionsList(),
                  _buildEmptyState("No withdrawals found", Icons.outbox_outlined),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFFB923C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: const Color(0xFFF97316).withOpacity(0.25), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          const Text("Available Balance", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text("₹${balance.toStringAsFixed(0)}", 
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showWithdrawBottomSheet(context, balance),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFF97316),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text("Withdraw to Bank", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildStatsGrid(dynamic user) {
    return Column(
      children: [
        Row(
          children: [
            _buildStatCard("Total Earned", "₹${user?.totalEarned.toStringAsFixed(0)}", const Color(0xFF22C55E), Icons.payments_outlined),
            const SizedBox(width: 16),
            _buildStatCard("Pending", "₹${user?.pendingCredits.toStringAsFixed(0)}", const Color(0xFFF5B041), Icons.timer_outlined),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildStatCard("Withdrawn", "₹0", const Color(0xFF6366F1), Icons.account_balance_outlined),
            const SizedBox(width: 16),
            _buildStatCard("Failed", "₹0", const Color(0xFFEF4444), Icons.error_outline),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.black38, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildKYCBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user, color: Color(0xFF166534)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Verification Complete", style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                Text("Your earnings are safe and withdrawable.", style: TextStyle(color: const Color(0xFF166534).withOpacity(0.7), fontSize: 12,)),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 24),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    final List<Map<String, String>> transactions = [
      {"title": "Audit Lucknow Market", "amount": "+₹200", "status": "Approved", "date": "24 Aug 2026"},
      {"title": "Solar Lead Generation", "amount": "+₹500", "status": "Pending", "date": "22 Aug 2026"},
    ];

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final isApproved = tx["status"] == "Approved";
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isApproved ? Colors.green : Colors.amber).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isApproved ? Icons.add_chart : Icons.history,
                  color: isApproved ? Colors.green : Colors.amber,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx["title"]!, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(tx["date"]!, style: const TextStyle(color: Colors.black38, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(tx["amount"]!, style: const TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(tx["status"]!, style: TextStyle(color: isApproved ? Colors.green : Colors.amber, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.black12, size: 64),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: Colors.black26, fontSize: 16)),
        ],
      ),
    );
  }
}

class WithdrawBottomSheet extends StatefulWidget {
  final double balance;
  const WithdrawBottomSheet({super.key, required this.balance});

  @override
  State<WithdrawBottomSheet> createState() => _WithdrawBottomSheetState();
}

class _WithdrawBottomSheetState extends State<WithdrawBottomSheet> {
  int _selectedMethod = 0; // 0: UPI, 1: Bank
  final TextEditingController _amountController = TextEditingController();
  String? _errorText;

  void _updateAmount(String amount) {
    _amountController.text = amount;
    _validate(amount);
  }

  void _validate(String val) {
    final amt = double.tryParse(val) ?? 0;
    setState(() {
      if (amt < 100) {
        _errorText = "Minimum withdrawal is ₹100";
      } else if (amt > widget.balance) {
        _errorText = "Insufficient balance";
      } else {
        _errorText = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 32),
            const Text("Withdraw Funds", style: TextStyle(color: Color(0xFF0F172A), fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            
            // Available Balance Mini Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  const Text("You can withdraw up to", style: TextStyle(color: Colors.black54, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text("₹${widget.balance.toStringAsFixed(0)}", style: const TextStyle(color: Color(0xFF0F172A), fontSize: 36, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const Text("Withdrawal Method", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildMethod(0, "UPI Transfer", "Instantly to your linked VPA", Icons.qr_code_2),
            const SizedBox(height: 12),
            _buildMethod(1, "Bank Account", "IMPS/NEFT in 24 hours", Icons.account_balance),
            
            const SizedBox(height: 32),
            const Text("Enter Amount", style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              onChanged: _validate,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: "₹ ",
                hintText: "0.00",
                hintStyle: const TextStyle(color: Colors.black12),
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
                errorText: _errorText,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children:
                  ["100", "500", "1000", "5000"].map((amt) => _buildQuickBtn(amt)).toList()
                ,
              ),
            ),
            
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: (_errorText == null && _amountController.text.isNotEmpty) ? () => Navigator.pop(context) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: const Text("Confirm Withdrawal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMethod(int index, String title, String sub, IconData icon) {
    bool isSelected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFFF97316) : Colors.grey.shade200, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
              child: Icon(icon, color: isSelected ? const Color(0xFFF97316) : Colors.black54),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(sub, style: const TextStyle(color: Colors.black38, fontSize: 12)),
                ],
              ),
            ),
            Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, color: isSelected ? const Color(0xFFF97316) : Colors.black12),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickBtn(String amt) {
    bool isSel = _amountController.text == amt;
    return GestureDetector(
      onTap: () => _updateAmount(amt),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.only(left: 6),
        decoration: BoxDecoration(
          color: isSel ? const Color(0xFFF97316) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSel ? const Color(0xFFF97316) : Colors.grey.shade200),
        ),
        child: Text("₹$amt", style: TextStyle(color: isSel ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
