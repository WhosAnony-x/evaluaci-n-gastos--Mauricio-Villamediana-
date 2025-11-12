import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart'; 

class PantallaResumenMensual extends StatelessWidget {
  final List<Gasto> gastos;

  const PantallaResumenMensual({super.key, required this.gastos});

  Widget _buildCategoryChart(
      BuildContext context, double totalMes, Map<String, double> desglose) {
    if (totalMes == 0 || desglose.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text('Aún no hay gastos registrados este mes.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
        ),
      );
    }
    final sortedDesglose = desglose.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribución por Categoría',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),
            ...sortedDesglose.map((entry) {
              final percentage = entry.value / totalMes;
              final formatCurrency = NumberFormat.simpleCurrency(locale: 'es_ES');

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Icono y Categoría
                        Row(
                          children: [
                            Icon(getIconForCategory(entry.key), size: 18, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        // Monto y Porcentaje
                        Text(
                          '${formatCurrency.format(entry.value)} (${(percentage * 100).toStringAsFixed(1)}%)',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percentage, 
                        minHeight: 12,
                        backgroundColor: Colors.grey.shade200,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mesActual = DateTime.now();

    final gastosMes = gastos
        .where((g) =>
            g.fecha.month == mesActual.month && g.fecha.year == mesActual.year)
        .toList();

    final totalMes = gastosMes.fold(0.0, (sum, item) => sum + item.monto);

    final Map<String, double> desglose = {};
    for (var cat in categoriasPredefinidas) {
      final totalCat = gastosMes
          .where((g) => g.categoria == cat)
          .fold(0.0, (sum, item) => sum + item.monto);
      if (totalCat > 0) {
        desglose[cat] = totalCat;
      }
    }

    final formatCurrency = NumberFormat.simpleCurrency(locale: 'es_ES');

    return Scaffold(
      appBar: AppBar(
        title: Text('Resumen de ${DateFormat.yMMMM().format(mesActual)}'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Theme.of(context).colorScheme.secondaryContainer, 
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(Icons.wallet, size: 40, color: Colors.black54),
                      const SizedBox(height: 12),
                      Text(
                        'Total Gastado este Mes',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatCurrency.format(totalMes),
                        style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.error, 
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              _buildCategoryChart(context, totalMes, desglose),
              
              const SizedBox(height: 24),
              
              Text(
                'Detalle de Transacciones (del mes)',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              gastosMes.isEmpty
                  ? const Center(
                      child: Text('Sin transacciones en la lista del mes.'),
                    )
                  : Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: gastosMes.map((gasto) {
                          return ListTile(
                            leading: Icon(getIconForCategory(gasto.categoria), color: Theme.of(context).colorScheme.primary),
                            title: Text(gasto.descripcion),
                            subtitle: Text('${gasto.categoria} | ${DateFormat.yMd().format(gasto.fecha)}'),
                            trailing: Text(
                              formatCurrency.format(gasto.monto),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}