import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart'; 

class PantallaListaGastos extends StatefulWidget {
  final List<Gasto> gastos;
  final Function(String) onEliminar;
  final Function(Gasto) onEditar;

  const PantallaListaGastos({
    super.key,
    required this.gastos,
    required this.onEliminar,
    required this.onEditar,
  });

  @override
  State<PantallaListaGastos> createState() => _PantallaListaGastosState();
}

class _PantallaListaGastosState extends State<PantallaListaGastos> {
  String? _categoriaFiltrada;

  Widget _buildMonthlyTotalCard(double total, String formattedTotal, BuildContext context) {
    return Card(
      elevation: 6, 
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total Gastado en el Mes',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              formattedTotal,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _mostrarConfirmacionEliminar(BuildContext context, Gasto gasto) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirmar Eliminación'),
          content: Text(
              '¿Estás seguro de que quieres eliminar el gasto "${gasto.descripcion}" de ${NumberFormat.simpleCurrency(locale: 'es_ES').format(gasto.monto)}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('ELIMINAR'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gastosOrdenados = List<Gasto>.from(widget.gastos)
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    final gastosFiltrados = _categoriaFiltrada == null
        ? gastosOrdenados
        : gastosOrdenados
            .where((g) => g.categoria == _categoriaFiltrada)
            .toList();

    final mesActual = DateTime.now();
    final totalMes = gastosFiltrados
        .where((g) =>
            g.fecha.month == mesActual.month && g.fecha.year == mesActual.year)
        .fold(0.0, (sum, item) => sum + item.monto);

    final formatCurrency = NumberFormat.simpleCurrency(locale: 'es_ES');
    final formattedTotal = formatCurrency.format(totalMes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus Gastos'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildMonthlyTotalCard(totalMes, formattedTotal, context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: DropdownButtonFormField<String>(
              value: _categoriaFiltrada,
              decoration: InputDecoration(
                labelText: 'Filtrar por Categoría',
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                prefixIcon: const Icon(Icons.filter_list),
                suffixIcon: _categoriaFiltrada != null 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () => setState(() => _categoriaFiltrada = null), // Botón para limpiar filtro
                      )
                    : null,
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Mostrar Todo', style: TextStyle(fontStyle: FontStyle.italic)),
                ),
                ...categoriasPredefinidas
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Row(
                            children: [
                              Icon(getIconForCategory(cat), size: 20),
                              const SizedBox(width: 8),
                              Text(cat),
                            ],
                          ),
                        ))
                    .toList(),
              ],
              onChanged: (value) {
                setState(() {
                  _categoriaFiltrada = value;
                });
              },
            ),
          ),
          
          const SizedBox(height: 8),
          Expanded(
            child: gastosFiltrados.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('No hay gastos registrados. ¡Agrega uno!', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: gastosFiltrados.length,
                    itemBuilder: (context, index) {
                      final gasto = gastosFiltrados[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        child: Dismissible(
                          key: Key(gasto.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            return await _mostrarConfirmacionEliminar(context, gasto);
                          },
                          onDismissed: (direction) => widget.onEliminar(gasto.id),
                          background: Container(
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: const Icon(Icons.delete_sweep, color: Colors.white, size: 30),
                          ),
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(                        
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: Icon(
                                  getIconForCategory(gasto.categoria),
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                gasto.descripcion,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${gasto.categoria} | ${DateFormat.yMMMd().format(gasto.fecha)}',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                              trailing: Text(
                                formatCurrency.format(gasto.monto),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                              onTap: () => widget.onEditar(gasto),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}