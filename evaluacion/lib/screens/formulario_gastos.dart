import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart'; 

class FormularioGastos extends StatefulWidget {
  final Function(Gasto) onGuardar;
  final Function(String)? onEliminar; 
  final Gasto? gastoExistente;

  const FormularioGastos({
    super.key,
    required this.onGuardar,
    this.gastoExistente,
    this.onEliminar, 
  });

  @override
  State<FormularioGastos> createState() => _FormularioGastosState();
}

class _FormularioGastosState extends State<FormularioGastos> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descController;
  late TextEditingController _montoController;
  String? _categoriaSeleccionada;
  DateTime? _fechaSeleccionada;
  bool get isEditing => widget.gastoExistente != null;

  @override
  void initState() {
    super.initState();
    final gasto = widget.gastoExistente;
    _descController = TextEditingController(text: gasto?.descripcion);
    _montoController = TextEditingController(
        text: gasto?.monto != null
            ? (gasto!.monto % 1 == 0 ? gasto.monto.toStringAsFixed(0) : gasto.monto.toStringAsFixed(2))
            : '');
    
    _categoriaSeleccionada = (gasto?.categoria != null && categoriasPredefinidas.contains(gasto!.categoria))
        ? gasto.categoria
        : categoriasPredefinidas.first;
        
    _fechaSeleccionada = gasto?.fecha ?? DateTime.now();
  }

  @override
  void dispose() {
    _descController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  Future<void> _presentarDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null) {
      setState(() {
        _fechaSeleccionada = pickedDate;
      });
    }
  }

  void _guardarFormulario() {
    if (_formKey.currentState!.validate() &&
        _categoriaSeleccionada != null &&
        _fechaSeleccionada != null) {
      final monto = double.tryParse(_montoController.text.replaceAll(',', '.')); 

      if (monto == null || monto <= 0) {
        _mostrarSnackBar('Por favor, ingrese un monto válido.', Colors.red);
        return;
      }

      final gasto = Gasto(
        id: widget.gastoExistente?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        descripcion: _descController.text,
        monto: monto,
        categoria: _categoriaSeleccionada!,
        fecha: _fechaSeleccionada!,
      );

      widget.onGuardar(gasto); 
      _mostrarSnackBar(
        isEditing ? 'Gasto actualizado.' : '¡Gasto registrado con éxito!', 
        Theme.of(context).colorScheme.primary
      );
      Navigator.pop(context); 
    } else {
       _mostrarSnackBar('Por favor, complete todos los campos.', Colors.red);
    }
  }

  void _confirmarEliminar() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que quieres eliminar el gasto "${widget.gastoExistente!.descripcion}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldDelete == true && widget.gastoExistente != null && widget.onEliminar != null) {
      widget.onEliminar!(widget.gastoExistente!.id);
      _mostrarSnackBar('Gasto eliminado.', Colors.orange);
      Navigator.pop(context);
    }
  }

  void _mostrarSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(color == Colors.red ? Icons.error : Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).colorScheme.surface;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Gasto' : 'Nuevo Registro'),
        centerTitle: true,
        backgroundColor: cardColor,
        elevation: 1, 
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _confirmarEliminar,
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              tooltip: 'Eliminar Gasto',
            ),
        ],
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh, 
      
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0, bottom: 100), 
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: cardColor, 
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: SizedBox(
                          width: 200, 
                          child: TextFormField(
                            controller: _montoController,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: '0.00',
                              border: InputBorder.none, 
                              prefixText: '€', 
                              prefixStyle: TextStyle(
                                fontSize: 36, 
                                fontWeight: FontWeight.w300, 
                                color: primaryColor,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            style: TextStyle(
                              fontSize: 48, 
                              fontWeight: FontWeight.w800, 
                              color: primaryColor
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingrese un monto';
                              }
                              if (double.tryParse(value.replaceAll(',', '.')) == null ||
                                  double.parse(value.replaceAll(',', '.')) <= 0) {
                                return 'Monto inválido';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      Divider(height: 1, thickness: 1, color: Colors.grey.shade300),
                      const SizedBox(height: 24),

                      Text('Selecciona la Categoría', style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 16),
                      
                      SizedBox(
                        height: 100, 
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: categoriasPredefinidas.length,
                          itemBuilder: (context, index) {
                            final cat = categoriasPredefinidas[index];
                            final isSelected = _categoriaSeleccionada == cat;
                            final icon = getIconForCategory(cat);
                            
                            return GestureDetector(
                              onTap: () => setState(() => _categoriaSeleccionada = cat),
                              child: AnimatedContainer( 
                                duration: const Duration(milliseconds: 300),
                                width: 90, // Ancho fijo para cada tarjeta
                                margin: EdgeInsets.only(right: index == categoriasPredefinidas.length - 1 ? 0 : 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isSelected ? primaryColor : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  boxShadow: isSelected ? [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ] : [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      icon,
                                      size: 32,
                                      color: isSelected ? Colors.white : primaryColor,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      cat,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? Colors.white : Colors.black87,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 30),

                      TextFormField(
                        controller: _descController,
                        decoration: InputDecoration(
                          labelText: 'Descripción del Gasto',
                          hintText: 'Ej. Pago de la luz',
                          prefixIcon: const Icon(Icons.edit_note, size: 24),
                          border: const UnderlineInputBorder(), 
                          contentPadding: const EdgeInsets.only(top: 15),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingrese una descripción';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.calendar_month, color: primaryColor),
                        title: Text(
                           _fechaSeleccionada == null
                              ? 'Seleccionar Fecha'
                              : 'Fecha: ${DateFormat('dd MMMM yyyy').format(_fechaSeleccionada!)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        trailing: ElevatedButton(
                          onPressed: _presentarDatePicker,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            foregroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            elevation: 0,
                          ),
                          child: const Text('Elegir'),
                        ),
                      ),
                      
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                boxShadow: [
                   BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity, 
                  child: ElevatedButton.icon(
                    onPressed: _guardarFormulario,
                    icon: const Icon(Icons.check_circle, color: Colors.white),
                    label: Text(
                      isEditing ? 'ACTUALIZAR GASTO' : 'GUARDAR GASTO',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}