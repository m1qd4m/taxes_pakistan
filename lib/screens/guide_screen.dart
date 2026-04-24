import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax Guide'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Tax Terms & Concepts',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _TaxTermCard(
            title: 'NTN (National Tax Number)',
            shortExplanation: 'Tumhara unique tax ID FBR ke saath',
            fullExplanation: 'National Tax Number (NTN) is a unique identification number assigned by the Federal Board of Revenue (FBR) to taxpayers. It\'s mandatory for all individuals and businesses who are required to file tax returns. You need NTN to open bank accounts, register property, conduct business transactions, and file tax returns. You can apply for NTN online through the FBR IRIS portal or visit a tax facilitation center.',
          ),
          _TaxTermCard(
            title: 'FBR',
            shortExplanation: 'Federal Board of Revenue — Pakistan ka tax authority',
            fullExplanation: 'The Federal Board of Revenue (FBR) is Pakistan\'s supreme tax authority responsible for collecting taxes, administering tax laws, and formulating fiscal policy. FBR operates under the Ministry of Finance and manages various taxes including income tax, sales tax, federal excise duty, and customs duties. The FBR headquarters is in Islamabad, with regional tax offices across Pakistan.',
          ),
          _TaxTermCard(
            title: 'Tax Return',
            shortExplanation: 'Har saal file karna hota hai apni income declare karne ke liye',
            fullExplanation: 'A tax return is an annual document filed with FBR that declares your income, expenses, and tax liability for a tax year (July 1 to June 30). Every registered taxpayer must file their tax return by September 30 each year. The tax return includes details of all income sources, deductible expenses, tax payments made, and calculates the final tax payable or refundable. Filing tax returns on time makes you an "Active Tax Filers" with lower withholding tax rates.',
          ),
          _TaxTermCard(
            title: 'Withholding Tax',
            shortExplanation: 'Jab employer ya bank pehle se tax kaat le',
            fullExplanation: 'Withholding Tax (WHT) is tax deducted at source when making certain payments. For salaried individuals, employers deduct monthly tax from salary before payment. Banks deduct WHT on cash withdrawals, profit on savings, and remittances. Contractors, suppliers, and service providers also face WHT on their payments. The rates differ for tax filers (usually lower) and non-filers (higher). You can claim credit for WHT when filing your annual tax return.',
          ),
          _TaxTermCard(
            title: 'Tax Filer vs Non-Filer',
            shortExplanation: 'Filer banna zaroori hai — non-filers pe zyada tax lagta hai',
            fullExplanation: 'Tax Filers are individuals who regularly file their tax returns, while Non-Filers don\'t file returns. Being a filer offers significant benefits:\n\n• Lower withholding tax rates (0-15% vs 15-30% for non-filers)\n• No additional property purchase tax\n• Lower vehicle registration taxes\n• Easier bank transactions and international transfers\n• Better access to government contracts and loans\n\nNon-filers face higher tax deductions and may face penalties for non-compliance.',
          ),
          _TaxTermCard(
            title: 'Deductible Expense',
            shortExplanation: 'Woh kharchay jo taxable income kam karte hain',
            fullExplanation: 'Deductible expenses are business-related costs that can be subtracted from your gross income to calculate taxable income. For business owners and freelancers, common deductible expenses include:\n\n• Office rent and utilities\n• Business equipment and software\n• Internet and telephone bills\n• Business travel and accommodation\n• Marketing and advertising costs\n• Professional fees and subscriptions\n• Salaries and wages paid to employees\n\nThese expenses must be properly documented with receipts and invoices.',
          ),
          _TaxTermCard(
            title: 'Presumptive Tax',
            shortExplanation: 'Freelancers ke liye fixed rate tax scheme',
            fullExplanation: 'Presumptive Tax is a simplified tax regime where tax is calculated on a fixed percentage of gross receipts, rather than actual profit. For IT exporters and freelancers receiving foreign exchange, FBR offers a 1% presumptive tax rate on gross receipts. This scheme is optional and beneficial for those with low profit margins. To qualify, you must:\n\n• Be registered with FBR\n• Receive payments in foreign exchange\n• Export IT services or software\n• Maintain proper bank records\n\nThis scheme simplifies tax compliance and reduces tax burden for freelancers.',
          ),
          _TaxTermCard(
            title: 'IRIS Portal',
            shortExplanation: 'FBR ka online portal jahan return file hoti hai',
            fullExplanation: 'IRIS is FBR\'s online web portal for tax registration, return filing, and tax management. Through IRIS, you can:\n\n• Apply for NTN registration\n• File annual tax returns\n• Submit monthly/quarterly statements\n• Pay taxes online\n• View tax history and certificates\n• Update personal information\n• Track tax refund status\n\nThe portal is accessible 24/7 and provides a secure way to manage your tax obligations. You need your CNIC and mobile number to register for IRIS. The system generates automatic calculations and provides real-time validation of your tax data.',
          ),
          const SizedBox(height: 20),
          Card(
            color: Colors.blue.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Need Help?',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'For detailed tax assistance, consult a qualified tax consultant or contact FBR helpline at 0800-00-22-57.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Visit www.fbr.gov.pk for official tax forms and guidelines.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxTermCard extends StatelessWidget {
  final String title;
  final String shortExplanation;
  final String fullExplanation;

  const _TaxTermCard({
    required this.title,
    required this.shortExplanation,
    required this.fullExplanation,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Icon(
                Icons.book,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shortExplanation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              fullExplanation,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
