import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/gasto.dart';
import 'screens/pantalla_lista_gastos.dart';
import 'screens/formulario_gastos.dart';
import 'screens/pantalla_resumen_mensual.dart';
import 'models/gasto.dart' show categoriasPredefinidas; 

void main() {

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestor de Gastos',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.indigo)
            .copyWith(secondary: Colors.amber),
      ),
      home: const PantallaPrincipal(), 
      debugShowCheckedModeBanner: false,
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _selectedIndex = 0;

  final List<Gasto> _gastos = [
    Gasto(id: 'p1', descripcion: 'Comida de la semana', monto: 85.50, categoria: 'Comida', fecha: DateTime.now()),
    Gasto(id: 'p2', descripcion: 'Gasolina', monto: 40.00, categoria: 'Transporte', fecha: DateTime.now()),
    Gasto(id: 'p3', descripcion: 'Cine', monto: 15.00, categoria: 'Entretenimiento', fecha: DateTime.now().subtract(const Duration(days: 2))),
  ]; 
  void _agregarGasto(String desc, double monto, String cat, DateTime fecha) {
    final nuevoGasto = Gasto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      descripcion: desc,
      monto: monto,
      categoria: cat,
      fecha: fecha,
    );
    setState(() {
      _gastos.add(nuevoGasto);
    });
  }

  void _editarGasto(Gasto gastoEditado) {
    setState(() {
      final index = _gastos.indexWhere((g) => g.id == gastoEditado.id);
      if (index != -1) {
        _gastos[index] = gastoEditado;
      }
    });
  }

  void _eliminarGasto(String id) {
    setState(() {
      _gastos.removeWhere((g) => g.id == id);
    });
  }

  void _navegarAFormulario({Gasto? gasto}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioGastos(
          onGuardar: (gastoEditado) {
            if (gasto == null) {
              _agregarGasto(
                gastoEditado.descripcion,
                gastoEditado.monto,
                gastoEditado.categoria,
                gastoEditado.fecha,
              );
            } else {
              _editarGasto(gastoEditado);
            }
          },
          gastoExistente: gasto,
        ),
      ),
    );
  }

  late final List<Widget> _pantallas;

  @override
  void initState() {
    super.initState();

    _pantallas = [

      PantallaListaGastos(
        gastos: _gastos,
        onEliminar: _eliminarGasto,
        onEditar: (gasto) => _navegarAFormulario(gasto: gasto),
      ),

      PantallaResumenMensual(gastos: _gastos),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          PantallaListaGastos(
            gastos: _gastos,
            onEliminar: _eliminarGasto,
            onEditar: (gasto) => _navegarAFormulario(gasto: gasto),
          ),
          PantallaResumenMensual(gastos: _gastos),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () => _navegarAFormulario(),
              tooltip: 'Agregar Gasto',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Gastos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Resumen',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}