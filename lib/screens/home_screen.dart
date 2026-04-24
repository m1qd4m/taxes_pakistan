import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../providers/transaction_provider.dart';
import '../screens/calculator_screen.dart';
import '../screens/tracker_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/profile_screen.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const _DashboardTab(),
      const CalculatorScreen(),
      const TrackerScreen(),
      const GuideScreen(),
      const ProfileScreen(),
    ];
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false).loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Tracker',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'Guide',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  int _daysUntilDeadline() {
    DateTime now = DateTime.now();
    DateTime deadline = DateTime(now.year, 9, 30);
    if (now.isAfter(deadline)) {
      deadline = DateTime(now.year + 1, 9, 30);
    }
    return deadline.difference(now).inDays;
  }

  double _calculateEstimatedTax(double income, String userType) {
    if (userType == 'freelancer') {
      return income * 0.01; // 1% for freelancers
    }
    
    // FBR slabs for salaried individuals
    if (income <= 600000) return 0;
    if (income <= 1200000) return (income - 600000) * 0.05;
    if (income <= 2200000) return 30000 + (income - 1200000) * 0.15;
    if (income <= 3200000) return 180000 + (income - 2200000) * 0.25;
    if (income <= 4100000) return 430000 + (income - 3200000) * 0.30;
    return 700000 + (income - 4100000) * 0.35;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        return Consumer<TransactionProvider>(
          builder: (context, transactionProvider, child) {
            final userModel = authService.userModel;
            final totalIncome = transactionProvider.totalIncome;
            final totalExpenses = transactionProvider.totalExpenses;
            final estimatedTax = _calculateEstimatedTax(
              totalIncome - totalExpenses,
              userModel?.userType ?? 'salaried',
            );

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Salam, ${userModel?.name ?? 'User'}!',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Welcome to TaxEase Pakistan',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.waving_hand,
                            color: Theme.of(context).primaryColor,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SummaryCard(
                      title: 'Total Income This Year',
                      value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(totalIncome)}',
                      icon: Icons.trending_up,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    SummaryCard(
                      title: 'Estimated Tax Owed',
                      value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(estimatedTax)}',
                      icon: Icons.account_balance,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    SummaryCard(
                      title: 'Expenses Logged',
                      value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(totalExpenses)}',
                      icon: Icons.receipt_long,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    SummaryCard(
                      title: 'Days Until Next FBR Deadline',
                      value: '${_daysUntilDeadline()} days',
                      icon: Icons.event,
                      color: Colors.purple,
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Actions',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      DefaultTabController.of(context)?.animateTo(1);
                                    },
                                    icon: const Icon(Icons.calculate),
                                    label: const Text('Calculate Tax'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      DefaultTabController.of(context)?.animateTo(2);
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add Income'),
                                  ),
                                ),
                              ],
                            ),
                          ],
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
}
