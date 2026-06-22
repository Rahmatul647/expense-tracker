import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  String _fmt(double v) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(v);

  static const _catColors = {
    TransactionCategory.food: Color(0xFFEF9F27),
    TransactionCategory.transport: Color(0xFF378ADD),
    TransactionCategory.shopping: Color(0xFFD4537E),
    TransactionCategory.entertainment: Color(0xFF7F77DD),
    TransactionCategory.other: Color(0xFF888780),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          final byCategory = provider.expenseByCategory;
          final total = provider.totalExpense;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (total == 0)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Text(
                      'Belum ada data pengeluaran',
                      style: TextStyle(color: Color(0xFFAAAAAA)),
                    ),
                  ),
                )
              else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black.withOpacity(0.07)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Pengeluaran per kategori',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0D0D0D),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 180,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 48,
                            sections: byCategory.entries.map((e) {
                              final pct = (e.value / total * 100);
                              return PieChartSectionData(
                                color: _catColors[e.key],
                                value: e.value,
                                title: '${pct.toStringAsFixed(0)}%',
                                radius: 44,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...byCategory.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: _catColors[e.key],
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${e.key.emoji} ${e.key.label}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF3A3A3A),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _fmt(e.value),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF0D0D0D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black.withOpacity(0.07)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ringkasan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0D0D0D),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _SummaryRow(
                          label: 'Total masuk',
                          value: _fmt(provider.totalIncome),
                          color: const Color(0xFF1D9E75)),
                      const Divider(height: 20, color: Color(0xFFF1EFE8)),
                      _SummaryRow(
                          label: 'Total keluar',
                          value: _fmt(provider.totalExpense),
                          color: const Color(0xFFE24B4A)),
                      const Divider(height: 20, color: Color(0xFFF1EFE8)),
                      _SummaryRow(
                          label: 'Saldo bersih',
                          value: _fmt(provider.balance),
                          color: provider.balance >= 0
                              ? const Color(0xFF1D9E75)
                              : const Color(0xFFE24B4A)),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF888888))),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }
}