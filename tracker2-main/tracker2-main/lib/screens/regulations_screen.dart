// lib/screens/regulations_screen.dart
import 'package:crypto_wallet_tracker/themes/app_theme.dart';
import 'package:flutter/material.dart';

class RegulationsScreen extends StatefulWidget {
  const RegulationsScreen({super.key});

  @override
  State<RegulationsScreen> createState() => _RegulationsScreenState();
}

class _RegulationsScreenState extends State<RegulationsScreen> {
  final List<RegulationCategory> categories = [
    RegulationCategory(
      title: 'India (RBI Guidelines)',
      icon: Icons.account_balance,
      regulations: [
        RegulationItem(
          title: 'Virtual Digital Assets (VDA)',
          description:
              'RBI has issued guidelines on Virtual Digital Assets. All VDA transfers above ₹50,000 must be reported.',
          details:
              'The Reserve Bank of India (RBI) has categorized cryptocurrencies as Virtual Digital Assets (VDAs). Key points:\n\n• Banks can provide services to VDA exchanges\n• All transactions above ₹50,000 require reporting\n• Anti-Money Laundering (AML) compliance is mandatory\n• Know Your Customer (KYC) procedures must be followed\n• Regular audits and risk assessments are required',
          lastUpdated: 'March 2024',
        ),
        RegulationItem(
          title: 'Taxation on Crypto',
          description:
              '30% tax rate on crypto gains as per Income Tax Act. TDS applicable on transactions above ₹10,000.',
          details:
              'Cryptocurrency taxation in India:\n\n• 30% tax on profits from crypto transactions\n• 1% TDS on crypto transactions above ₹10,000\n• No set-off against other income sources\n• Losses cannot be carried forward\n• Gift of crypto above ₹50,000 taxable in recipient\'s hands\n• Detailed record-keeping is mandatory',
          lastUpdated: 'April 2024',
        ),
      ],
    ),
    RegulationCategory(
      title: 'United States (SEC & CFTC)',
      icon: Icons.gavel,
      regulations: [
        RegulationItem(
          title: 'SEC Securities Classification',
          description:
              'SEC determines which cryptocurrencies qualify as securities. Bitcoin and Ethereum are not securities.',
          details:
              'Securities and Exchange Commission (SEC) guidelines:\n\n• Bitcoin and Ethereum are not classified as securities\n• Most altcoins may be considered securities\n• Exchanges must register to trade securities\n• Initial Coin Offerings (ICOs) typically qualify as securities\n• Staking rewards may be subject to securities laws\n• Compliance with federal securities laws is mandatory',
          lastUpdated: 'February 2024',
        ),
        RegulationItem(
          title: 'Anti-Money Laundering (AML)',
          description:
              'Crypto businesses must comply with Bank Secrecy Act and implement AML/KYC procedures.',
          details:
              'AML requirements for crypto businesses:\n\n• Registration with FinCEN as Money Service Business\n• Suspicious Activity Reports (SAR) filing\n• Currency Transaction Reports (CTR) for \$10,000+\n• Customer Identification Program (CIP)\n• Record keeping requirements\n• Regular compliance training and audits',
          lastUpdated: 'January 2024',
        ),
      ],
    ),
    RegulationCategory(
      title: 'European Union (MiCA)',
      icon: Icons.euro,
      regulations: [
        RegulationItem(
          title: 'Markets in Crypto-Assets (MiCA)',
          description:
              'Comprehensive regulatory framework for crypto assets across EU member states.',
          details:
              'MiCA Regulation key provisions:\n\n• Authorization required for crypto service providers\n• Stablecoin issuers must maintain full reserves\n• Market manipulation and insider trading prohibited\n• Consumer protection measures implemented\n• Environmental sustainability requirements\n• Harmonized rules across all EU member states',
          lastUpdated: 'May 2024',
        ),
      ],
    ),
    RegulationCategory(
      title: 'General Compliance',
      icon: Icons.security,
      regulations: [
        RegulationItem(
          title: 'KYC (Know Your Customer)',
          description:
              'Identity verification requirements for cryptocurrency transactions and account creation.',
          details:
              'KYC Requirements:\n\n• Government-issued photo ID verification\n• Proof of address documentation\n• Source of funds verification for large transactions\n• Enhanced due diligence for high-risk customers\n• Ongoing monitoring of customer transactions\n• Regular updates to customer information',
          lastUpdated: 'Ongoing',
        ),
        RegulationItem(
          title: 'FATF Travel Rule',
          description:
              'Financial institutions must share sender and recipient information for crypto transfers above \$1,000/€1,000.',
          details:
              'FATF Travel Rule compliance:\n\n• Applies to transfers above \$1,000 USD/€1,000 EUR\n• Originator and beneficiary information required\n• Information must be transmitted to receiving institution\n• Record keeping for 5 years minimum\n• Risk-based approach for compliance\n• International cooperation and information sharing',
          lastUpdated: 'March 2024',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Regulations'),
        backgroundColor: AppTheme.secondaryBackground,
      ),
      body: Column(
        children: [
          // Header Warning
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentOrange.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber,
                  color: AppTheme.accentOrange,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Important Notice',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: AppTheme.accentOrange,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This information is for educational purposes only. Always consult with legal and tax professionals for compliance advice.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryText,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Regulations List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return _buildCategoryCard(context, category);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, RegulationCategory category) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              category.icon,
              color: AppTheme.accentCyan,
              size: 20,
            ),
          ),
          title: Text(
            category.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          subtitle: Text(
            '${category.regulations.length} regulation${category.regulations.length > 1 ? 's' : ''}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          children: category.regulations.map((regulation) {
            return _buildRegulationItem(context, regulation);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRegulationItem(BuildContext context, RegulationItem regulation) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _showRegulationDetails(context, regulation),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.secondaryBackground.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.secondaryText.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      regulation.title,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.primaryText,
                              ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: AppTheme.secondaryText,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                regulation.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                'Last updated: ${regulation.lastUpdated}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.accentCyan,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRegulationDetails(BuildContext context, RegulationItem regulation) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryText,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                regulation.title,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppTheme.primaryText,
                    ),
              ),
              const SizedBox(height: 8),

              // Last updated
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Updated: ${regulation.lastUpdated}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.accentCyan,
                      ),
                ),
              ),
              const SizedBox(height: 24),

              // Details
              Text(
                regulation.details,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      color: AppTheme.primaryText,
                    ),
              ),
              const SizedBox(height: 24),

              // Disclaimer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.accentRed.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppTheme.accentRed,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This information is subject to change. Always verify with official sources and consult legal professionals.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.primaryText,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegulationCategory {
  final String title;
  final IconData icon;
  final List<RegulationItem> regulations;

  RegulationCategory({
    required this.title,
    required this.icon,
    required this.regulations,
  });
}

class RegulationItem {
  final String title;
  final String description;
  final String details;
  final String lastUpdated;

  RegulationItem({
    required this.title,
    required this.description,
    required this.details,
    required this.lastUpdated,
  });
}
