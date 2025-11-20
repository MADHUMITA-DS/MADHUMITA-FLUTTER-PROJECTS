import 'package:flutter/material.dart';
import '../widgets/crypto_card.dart';
import '../services/api_service.dart';
import '../models/crypto.dart';
import '../themes/app_theme.dart';
import '../widgets/search_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Crypto> cryptos = [];
  List<Crypto> filteredCryptos = [];
  bool isLoading = true;
  String? error;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCryptos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCryptos() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final loadedCryptos = await ApiService.getCryptocurrencies();
      if (mounted) {
        setState(() {
          cryptos = loadedCryptos;
          filteredCryptos = loadedCryptos;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadCryptos();
  }

  void _filterCryptos(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredCryptos = cryptos;
      } else {
        filteredCryptos = cryptos.where((crypto) {
          return crypto.name.toLowerCase().contains(query.toLowerCase()) ||
              crypto.symbol.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchWidget()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick filter search bar
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentCyan.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppTheme.primaryText),
              decoration: InputDecoration(
                hintText: 'Quick filter (e.g., Bitcoin, ETH)...',
                hintStyle: const TextStyle(color: AppTheme.secondaryText),
                prefixIcon: const Icon(
                  Icons.filter_list,
                  color: AppTheme.accentCyan,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: AppTheme.secondaryText),
                        onPressed: () {
                          _searchController.clear();
                          _filterCryptos('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {}); // To update clear button visibility
                _filterCryptos(value);
              },
            ),
          ),

          // Status indicator
          if (isLoading || error != null || filteredCryptos.isEmpty)
            Expanded(child: _buildStatusWidget())
          else
            // Crypto list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                color: AppTheme.accentCyan,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: filteredCryptos.length,
                  itemBuilder: (context, index) {
                    final crypto = filteredCryptos[index];
                    return CryptoCard(
                      name: crypto.name,
                      symbol: crypto.symbol,
                      price: crypto.price,
                      changePercentage24h: crypto.changePercentage24h,
                      iconUrl: crypto.iconUrl,
                      crypto: crypto, // Pass full crypto object for navigation
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusWidget() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.accentCyan),
            SizedBox(height: 16),
            Text(
              'Loading cryptocurrencies...',
              style: TextStyle(color: AppTheme.secondaryText),
            ),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.accentRed,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppTheme.accentRed,
                  ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                error!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: AppTheme.primaryBackground,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (filteredCryptos.isEmpty && cryptos.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off,
              size: 64,
              color: AppTheme.secondaryText,
            ),
            const SizedBox(height: 16),
            Text(
              'No matches found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _filterCryptos('');
              },
              child: const Text(
                'Clear filter',
                style: TextStyle(color: AppTheme.accentCyan),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.hourglass_empty,
            size: 64,
            color: AppTheme.secondaryText,
          ),
          const SizedBox(height: 16),
          Text(
            'No data available',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Pull down to refresh',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
