import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/category_filter.dart';
import '../widgets/transaction_item.dart';
import '../widgets/weekly_chart.dart';
import '../widgets/add_transaction_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengeluaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 22),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          final transactions = provider.filtered;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 4),
                    BalanceCard(
                      totalExpense: provider.totalExpense,
                      totalIncome: provider.totalIncome,
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: WeeklyChart(data: provider.last7DaysExpenses),
                    ),
                    const SizedBox(height: 20),
                    CategoryFilter(
                      selected: provider.filterCategory,
                      onChanged: provider.setFilter,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          const Text(
                            'TRANSAKSI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFAAAAAA),
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Spacer(),
                          if (transactions.isNotEmpty)
                            Text(
                              '${transactions.length} item',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFAAAAAA),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              if (transactions.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '🧾',
                          style: TextStyle(fontSize: 40),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Belum ada transaksi',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFFAAAAAA),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap + untuk menambahkan',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFFCCCCCC),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tx = transactions[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TransactionItem(
                          transaction: tx,
                          onDelete: () =>
                              context.read<TransactionProvider>().delete(tx.id),
                        ),
                      );
                    },
                    childCount: transactions.length,
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AddTransactionSheet.show(context),
        backgroundColor: const Color(0xFF0D0D0D),
        foregroundColor: Colors.white,
        elevation: 0,
        child: const Icon(Icons.add, size: 24),
      ),
    );
  }
}