import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../themes/app_theme.dart';
import '../models/crypto.dart';
import '../services/api_service.dart';
import '../widgets/chart_widget.dart';

class CryptoDetailScreen extends StatefulWidget {
  final Crypto crypto;

  const CryptoDetailScreen({super.key, required this.crypto});

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  Crypto? detailedCrypto;
  List<List<double>> chartData = [];
  String selectedPeriod = '7';
  bool isLoading = true;
  bool isChartLoading = false;
  bool isFavorite = false;
  String? error;

  final Map<String, String> periods = {
    '1': '1D',
    '7': '7D',
    '30': '1M',
    '365': '1Y',
  };

  @override
  void initState() {
    super.initState();
    _loadDetailedData();
    _loadChartData();
    _checkFavoriteStatus();
  }

  Future<void> _loadDetailedData() async {
    try {
      final detailed = await ApiService.getCryptocurrency(widget.crypto.id);
      if (mounted) {
        setState(() {
          detailedCrypto = detailed ?? widget.crypto;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          detailedCrypto = widget.crypto;
          isLoading = false;
          error = 'Failed to load detailed data';
        });
      }
    }
  }

  Future<void> _loadChartData() async {
    setState(() {
      isChartLoading = true;
    });

    try {
      final data =
          await ApiService.getMarketChart(widget.crypto.id, selectedPeriod);
      if (mounted) {
        setState(() {
          chartData = data;
          isChartLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          chartData = [];
          isChartLoading = false;
        });
      }
    }
  }

  Future<void> _checkFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];
    setState(() {
      isFavorite = favorites.contains(widget.crypto.id);
    });
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];

    if (isFavorite) {
      favorites.remove(widget.crypto.id);
    } else {
      favorites.add(widget.crypto.id);
    }

    await prefs.setStringList('favorites', favorites);
    setState(() {
      isFavorite = !isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        backgroundColor: AppTheme.accentCyan,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crypto = detailedCrypto ?? widget.crypto;

    return Scaffold(
      appBar: AppBar(
        title: Text(crypto.name),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppTheme.accentRed : AppTheme.primaryText,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentCyan),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with price and change
                  _buildHeader(crypto),
                  const SizedBox(height: 24),

                  // Chart section
                  _buildChartSection(),
                  const SizedBox(height: 24),

                  // Stats section
                  _buildStatsSection(crypto),
                  const SizedBox(height: 24),

                  // Description section (if available)
                  if (crypto.description != null &&
                      crypto.description!.isNotEmpty)
                    _buildDescriptionSection(crypto),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader(Crypto crypto) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryBackground,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.currency_bitcoin,
                    color: AppTheme.accentOrange,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        crypto.name,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      Text(
                        crypto.symbol.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Price',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      crypto.formattedPrice,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: crypto.isPositiveChange
                        ? AppTheme.accentGreen.withOpacity(0.1)
                        : AppTheme.accentRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: crypto.isPositiveChange
                          ? AppTheme.accentGreen.withOpacity(0.3)
                          : AppTheme.accentRed.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        crypto.isPositiveChange
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        color: crypto.isPositiveChange
                            ? AppTheme.accentGreen
                            : AppTheme.accentRed,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        crypto.formattedChange,
                        style: TextStyle(
                          color: crypto.isPositiveChange
                              ? AppTheme.accentGreen
                              : AppTheme.accentRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Price Chart',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                DropdownButton<String>(
                  value: selectedPeriod,
                  dropdownColor: AppTheme.cardBackground,
                  items: periods.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(
                        entry.value,
                        style: const TextStyle(color: AppTheme.primaryText),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPeriod = value;
                      });
                      _loadChartData();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: isChartLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppTheme.accentCyan),
                    )
                  : chartData.isEmpty
                      ? const Center(
                          child: Text(
                            'No chart data available',
                            style: TextStyle(color: AppTheme.secondaryText),
                          ),
                        )
                      : ChartWidget(
                          data: chartData,
                          isPositive: widget.crypto.isPositiveChange,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(Crypto crypto) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            _buildStatRow('Market Cap', crypto.formattedMarketCap),
            _buildStatRow('24h Volume', crypto.formattedVolume),
            if (crypto.high24h != null)
              _buildStatRow(
                  '24h High', '\$${crypto.high24h!.toStringAsFixed(2)}'),
            if (crypto.low24h != null)
              _buildStatRow(
                  '24h Low', '\$${crypto.low24h!.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(Crypto crypto) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About ${crypto.name}',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 12),
            Text(
              crypto.description!.length > 500
                  ? '${crypto.description!.substring(0, 500)}...'
                  : crypto.description!,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
