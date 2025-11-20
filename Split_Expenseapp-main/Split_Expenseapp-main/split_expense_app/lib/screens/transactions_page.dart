import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class TransactionsPage extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;
  final NumberFormat currencyFormat;
  final Function(Map<String, dynamic>) onEditExpense;
  final Function(Map<String, dynamic>) onDeleteExpense;
  final Function(Map<String, dynamic>, String) onMarkAsPaid;
  final Function(Map<String, dynamic>, String) onMarkAsUnpaid;

  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.currencyFormat,
    required this.onEditExpense,
    required this.onDeleteExpense,
    required this.onMarkAsPaid,
    required this.onMarkAsUnpaid,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late List<Map<String, dynamic>> _transactions;

  @override
  void initState() {
    super.initState();
    _transactions = List.from(widget.transactions);
  }

  @override
  void didUpdateWidget(TransactionsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transactions != widget.transactions) {
      setState(() {
        _transactions = List.from(widget.transactions);
      });
    }
  }

  void _refreshTransactions() {
    setState(() {
      _transactions = List.from(widget.transactions);
    });
  }

  double _calculateTotalOwed() {
    double total = 0.0;
    for (var tx in _transactions) {
      final split = tx['splitAmounts'] as Map<String, double>?;
      final paidFriends = (tx['paidFriends'] as Set<String>?) ?? <String>{};
      if (split != null) {
        for (var entry in split.entries) {
          if (!paidFriends.contains(entry.key)) {
            total += entry.value;
          }
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final totalOwed = _calculateTotalOwed();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "All Transactions",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF7E57C2),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshTransactions,
            tooltip: 'Refresh',
          ),
        ],
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [Colors.grey.shade900, Colors.grey.shade800]
                : [const Color(0xFFf5f7fa), const Color(0xFFc3cfe2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _transactions.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 80,
                      color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "No transactions yet",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      "Your transactions will appear here",
                      style: GoogleFonts.poppins(
                        color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  if (totalOwed > 0)
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Amount to Receive",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.currencyFormat.format(totalOwed),
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.currency_rupee,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: _transactions.length,
                      itemBuilder: (context, index) {
                        final tx = _transactions[index];
                        final date =
                            DateFormat('dd MMM yyyy').format(tx['date'] as DateTime);
                        final splitWith = tx['splitBetween'] as List<String>;
                        final splitAmounts =
                            tx['splitAmounts'] as Map<String, double>? ?? {};
                        final paidFriends =
                            (tx['paidFriends'] as Set<String>?) ?? <String>{};

                        return Container(
                          margin:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isDarkMode
                                        ? [Colors.grey.shade800, Colors.grey.shade700]
                                        : [Colors.white, Colors.grey.shade50],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 50,
                                            height: 50,
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFF7E57C2),
                                                  Color(0xFF26A69A)
                                                ],
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: Text(
                                                "₹",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              tx['name'] as String,
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16,
                                                color: isDarkMode ? Colors.white : Colors.grey.shade800,
                                              ),
                                              softWrap: true,
                                            ),
                                          ),
                                          PopupMenuButton(
                                            icon: Icon(
                                              Icons.more_vert,
                                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500,
                                            ),
                                            itemBuilder: (context) => [
                                              PopupMenuItem(
                                                value: 'edit',
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.edit,
                                                        color:
                                                            Colors.blue.shade400,
                                                        size: 20),
                                                    const SizedBox(width: 8),
                                                    Text('Edit',
                                                        style: GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.w500)),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.delete,
                                                        color:
                                                            Colors.red.shade400,
                                                        size: 20),
                                                    const SizedBox(width: 8),
                                                    Text('Delete',
                                                        style: GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.w500)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                            onSelected: (value) {
                                              if (value == 'edit') {
                                                widget.onEditExpense(tx);
                                              } else if (value == 'delete') {
                                                widget.onDeleteExpense(tx);
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today,
                                              size: 14,
                                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500),
                                          const SizedBox(width: 4),
                                          Text(
                                            date,
                                            style: GoogleFonts.poppins(
                                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (splitWith.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          "Split Details:",
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            color: isDarkMode ? Colors.white : Colors.grey.shade700,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        ...splitWith.map((friend) {
                                          final amt = splitAmounts[friend];
                                          final isPaid =
                                              paidFriends.contains(friend);
                                          return Container(
                                            margin:
                                                const EdgeInsets.only(top: 6),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    "• $friend owes ${widget.currencyFormat.format(amt ?? 0)}",
                                                    style: GoogleFonts.poppins(
                                                      color: isPaid
                                                          ? Colors
                                                              .green.shade600
                                                          : const Color(
                                                              0xFF7E57C2),
                                                      fontWeight: isPaid
                                                          ? FontWeight.normal
                                                          : FontWeight.w600,
                                                      decoration: isPaid
                                                          ? TextDecoration
                                                              .lineThrough
                                                          : TextDecoration.none,
                                                      fontSize: 13,
                                                    ),
                                                    softWrap: true,
                                                    overflow:
                                                        TextOverflow.visible,
                                                  ),
                                                ),
                                                GestureDetector(
                                                  onTap: () {
                                                    if (isPaid) {
                                                      widget.onMarkAsUnpaid(
                                                          tx, friend);
                                                    } else {
                                                      widget.onMarkAsPaid(
                                                          tx, friend);
                                                    }
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(6),
                                                    decoration: BoxDecoration(
                                                      color: isPaid
                                                          ? Colors
                                                              .green.shade100
                                                          : Colors
                                                              .grey.shade200,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      isPaid
                                                          ? Icons.check
                                                          : Icons.pending,
                                                      size: 16,
                                                      color: isPaid
                                                          ? Colors.green
                                                          : Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              widget.currencyFormat
                                                  .format(tx['amount']),
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                                color:
                                                    const Color(0xFF7E57C2),
                                              ),
                                            ),
                                            if (splitAmounts.isNotEmpty)
                                              Container(
                                                margin:
                                                    const EdgeInsets.only(top: 4),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF7E57C2)
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  "${splitAmounts.length} split${splitAmounts.length > 1 ? 's' : ''}",
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        const Color(0xFF7E57C2),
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
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}