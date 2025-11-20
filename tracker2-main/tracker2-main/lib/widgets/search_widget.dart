import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../models/crypto.dart';
import '../services/api_service.dart';
import '../widgets/crypto_card.dart';

class SearchWidget extends StatefulWidget {
  const SearchWidget({super.key});

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  List<Crypto> searchResults = [];
  bool isSearching = false;
  String? error;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        searchResults = [];
        isSearching = false;
        error = null;
      });
      return;
    }

    setState(() {
      isSearching = true;
      error = null;
    });

    try {
      final results = await ApiService.searchCryptocurrencies(query);
      if (mounted) {
        setState(() {
          searchResults = results;
          isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          searchResults = [];
          isSearching = false;
          error = 'Search failed. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: AppTheme.primaryText),
          decoration: InputDecoration(
            hintText: 'Search cryptocurrencies...',
            hintStyle: const TextStyle(color: AppTheme.secondaryText),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon:
                        const Icon(Icons.clear, color: AppTheme.secondaryText),
                    onPressed: () {
                      _searchController.clear();
                      _performSearch('');
                    },
                  )
                : const Icon(Icons.search, color: AppTheme.secondaryText),
          ),
          onChanged: (value) {
            setState(() {}); // To update the clear button visibility
            // Debounce the search to avoid too many API calls
            Future.delayed(const Duration(milliseconds: 500), () {
              if (_searchController.text == value) {
                _performSearch(value);
              }
            });
          },
          onSubmitted: _performSearch,
        ),
        backgroundColor: AppTheme.secondaryBackground,
      ),
      body: Column(
        children: [
          // Search suggestions or recent searches could go here
          if (_searchController.text.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.accentCyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: AppTheme.accentCyan.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.search,
                        size: 40,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Search Cryptocurrencies',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppTheme.primaryText,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Type to search for any cryptocurrency',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 30),
                    _buildPopularSuggestions(),
                  ],
                ),
              ),
            )
          else if (isSearching)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppTheme.accentCyan),
                    SizedBox(height: 16),
                    Text(
                      'Searching...',
                      style: TextStyle(color: AppTheme.secondaryText),
                    ),
                  ],
                ),
              ),
            )
          else if (error != null)
            Expanded(
              child: Center(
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
                      error!,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.accentRed,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _performSearch(_searchController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentCyan,
                        foregroundColor: AppTheme.primaryBackground,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (searchResults.isEmpty)
            Expanded(
              child: Center(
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
                      'No results found',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try searching with different keywords',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final crypto = searchResults[index];
                  return CryptoCard(
                    name: crypto.name,
                    symbol: crypto.symbol,
                    price: crypto.price,
                    changePercentage24h: crypto.changePercentage24h,
                    iconUrl: crypto.iconUrl,
                    crypto:
                        crypto, // Pass the full crypto object for navigation
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPopularSuggestions() {
    final popularCryptos = ['Bitcoin', 'Ethereum', 'BNB', 'Cardano', 'Solana'];

    return Column(
      children: [
        Text(
          'Popular searches',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.secondaryText,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popularCryptos.map((crypto) {
            return GestureDetector(
              onTap: () {
                _searchController.text = crypto;
                _performSearch(crypto);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.accentCyan.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  crypto,
                  style: const TextStyle(
                    color: AppTheme.accentCyan,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
