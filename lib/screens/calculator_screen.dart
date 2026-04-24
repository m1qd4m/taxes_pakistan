import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _incomeController = TextEditingController();
  String _incomeType = 'salaried';
  TaxCalculationResult? _result;

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  TaxCalculationResult _calculateTax(double income, String incomeType) {
    double taxAmount = 0;
    String method = '';

    if (incomeType == 'freelancer') {
      // 1% presumptive tax for freelancers
      taxAmount = income * 0.01;
      method = 'Presumptive Tax (1% for freelancers)';
    } else {
      // FBR slabs for salaried individuals and business
      if (income <= 600000) {
        taxAmount = 0;
        method = 'No tax (Up to Rs. 600,000)';
      } else if (income <= 1200000) {
        taxAmount = (income - 600000) * 0.05;
        method = '5% on amount exceeding Rs. 600,000';
      } else if (income <= 2200000) {
        taxAmount = 30000 + (income - 1200000) * 0.15;
        method = 'Rs. 30,000 + 15% on amount exceeding Rs. 1,200,000';
      } else if (income <= 3200000) {
        taxAmount = 180000 + (income - 2200000) * 0.25;
        method = 'Rs. 180,000 + 25% on amount exceeding Rs. 2,200,000';
      } else if (income <= 4100000) {
        taxAmount = 430000 + (income - 3200000) * 0.30;
        method = 'Rs. 430,000 + 30% on amount exceeding Rs. 3,200,000';
      } else {
        taxAmount = 700000 + (income - 4100000) * 0.35;
        method = 'Rs. 700,000 + 35% on amount exceeding Rs. 4,100,000';
      }
    }

    double effectiveRate = income > 0 ? (taxAmount / income) * 100 : 0;
    double monthlyTax = taxAmount / 12;
    double netAnnual = income - taxAmount;
    double netMonthly = netAnnual / 12;

    return TaxCalculationResult(
      grossIncome: income,
      taxAmount: taxAmount,
      effectiveRate: effectiveRate,
      monthlyTax: monthlyTax,
      netAnnual: netAnnual,
      netMonthly: netMonthly,
      method: method,
    );
  }

  void _calculate() {
    if (_incomeController.text.isEmpty) return;

    double income = double.tryParse(_incomeController.text) ?? 0;
    if (income <= 0) return;

    setState(() {
      _result = _calculateTax(income, _incomeType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calculate Your Tax',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _incomeController,
                      label: 'Annual Income (PKR)',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.money,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your income';
                        }
                        double? income = double.tryParse(value);
                        if (income == null || income <= 0) {
                          return 'Please enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _incomeType,
                      decoration: const InputDecoration(
                        labelText: 'Income Type',
                        prefixIcon: Icon(Icons.work),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'salaried', child: Text('Salaried')),
                        DropdownMenuItem(value: 'freelancer', child: Text('Freelancer')),
                        DropdownMenuItem(value: 'business', child: Text('Business')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _incomeType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _calculate,
                      child: const Text('Calculate Tax'),
                    ),
                  ],
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tax Calculation Results',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _ResultRow(
                        label: 'Gross Income',
                        value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(_result!.grossIncome)}',
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Tax Amount',
                        value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(_result!.taxAmount)}',
                        valueColor: Colors.red,
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Effective Tax Rate',
                        value: '${_result!.effectiveRate.toStringAsFixed(2)}%',
                        valueColor: Colors.orange,
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Monthly Tax Deduction',
                        value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(_result!.monthlyTax)}',
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Net Take-Home (Annual)',
                        value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(_result!.netAnnual)}',
                        valueColor: Colors.green,
                      ),
                      const Divider(),
                      _ResultRow(
                        label: 'Net Take-Home (Monthly)',
                        value: 'PKR ${NumberFormat.currency(symbol: '', decimalDigits: 0).format(_result!.netMonthly)}',
                        valueColor: Colors.green,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Calculation Method:',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _result!.method,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FBR Tax Slabs (FY 2024-25)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Up to Rs. 600,000 → 0%\n'
                      '• Rs. 600,001 – 1,200,000 → 5% on amount exceeding 600,000\n'
                      '• Rs. 1,200,001 – 2,200,000 → Rs. 30,000 + 15% on amount exceeding 1,200,000\n'
                      '• Rs. 2,200,001 – 3,200,000 → Rs. 180,000 + 25% on amount exceeding 2,200,000\n'
                      '• Rs. 3,200,001 – 4,100,000 → Rs. 430,000 + 30% on amount exceeding 3,200,000\n'
                      '• Above Rs. 4,100,000 → Rs. 700,000 + 35% on amount exceeding 4,100,000\n'
                      '\nFreelancers: 1% presumptive tax on gross receipts (if registered)',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ResultRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }
}

class TaxCalculationResult {
  final double grossIncome;
  final double taxAmount;
  final double effectiveRate;
  final double monthlyTax;
  final double netAnnual;
  final double netMonthly;
  final String method;

  TaxCalculationResult({
    required this.grossIncome,
    required this.taxAmount,
    required this.effectiveRate,
    required this.monthlyTax,
    required this.netAnnual,
    required this.netMonthly,
    required this.method,
  });
}
