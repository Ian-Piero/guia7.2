import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ejercicio 2 - Inventario',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.teal, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: const PantallaInventario(),
    );
  }
}

// ---------------------------------------------------------------------------
// Modelo de datos
// ---------------------------------------------------------------------------
class Producto {
  final String id;
  final String nombre;
  final int cantidad;
  final double precio;
  final String categoria;

  Producto({
    required this.id,
    required this.nombre,
    required this.cantidad,
    required this.precio,
    required this.categoria,
  });

  double get subtotal => cantidad * precio;
}

// ---------------------------------------------------------------------------
// Pantalla principal
// ---------------------------------------------------------------------------
class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});

  @override
  State<PantallaInventario> createState() => _PantallaInventarioState();
}

class _PantallaInventarioState extends State<PantallaInventario> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl    = TextEditingController();
  final _cantidadCtrl  = TextEditingController();
  final _precioCtrl    = TextEditingController();
  final _categoriaCtrl = TextEditingController(); // para el campo combinado

  String? _categoriaSeleccionada;

  // Lista mutable: inicia con las 4 base y crece con categorías nuevas
  final List<String> _categorias = [
    'Electrónica',
    'Hogar',
    'Alimentos',
    'Ropa',
  ];

  final List<Producto> _productos = [
    Producto(id: '1',  nombre: 'Laptop Lenovo IdeaPad',       cantidad: 5,  precio: 2899.99, categoria: 'Electrónica'),
    Producto(id: '2',  nombre: 'Smartphone Samsung A55',       cantidad: 12, precio: 1199.00, categoria: 'Electrónica'),
    Producto(id: '3',  nombre: 'Audífonos Bluetooth',          cantidad: 20, precio: 149.50,  categoria: 'Electrónica'),
    Producto(id: '4',  nombre: 'Silla de oficina',             cantidad: 8,  precio: 450.00,  categoria: 'Hogar'),
    Producto(id: '5',  nombre: 'Lámpara LED escritorio',       cantidad: 15, precio: 89.90,   categoria: 'Hogar'),
    Producto(id: '6',  nombre: 'Set de ollas antiadherentes',  cantidad: 6,  precio: 320.00,  categoria: 'Hogar'),
    Producto(id: '7',  nombre: 'Arroz Costeño 5kg',            cantidad: 50, precio: 28.50,   categoria: 'Alimentos'),
    Producto(id: '8',  nombre: 'Aceite de oliva 1L',           cantidad: 30, precio: 42.00,   categoria: 'Alimentos'),
    Producto(id: '9',  nombre: 'Quinua orgánica 1kg',          cantidad: 40, precio: 18.90,   categoria: 'Alimentos'),
    Producto(id: '10', nombre: 'Casaca impermeable',           cantidad: 10, precio: 220.00,  categoria: 'Ropa'),
    Producto(id: '11', nombre: 'Zapatillas deportivas',        cantidad: 18, precio: 185.00,  categoria: 'Ropa'),
    Producto(id: '12', nombre: 'Polo algodón premium',         cantidad: 35, precio: 65.00,   categoria: 'Ropa'),
  ];

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _cantidadCtrl.dispose();
    _precioCtrl.dispose();
    _categoriaCtrl.dispose();
    super.dispose();
  }

  // Agrega la categoría a la lista si es nueva (normalizada)
  void _registrarCategorianueva(String cat) {
    final normalizada = cat.trim();
    if (normalizada.isNotEmpty &&
        !_categorias.any(
                (c) => c.toLowerCase() == normalizada.toLowerCase())) {
      setState(() => _categorias.add(normalizada));
    }
  }

  void _agregarProducto() {
    if (!_formKey.currentState!.validate()) return;

    final categoria = _categoriaCtrl.text.trim();

    // Si es categoría nueva, la registra en la lista
    _registrarCategorianueva(categoria);

    final nuevo = Producto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreCtrl.text.trim(),
      cantidad: int.parse(_cantidadCtrl.text),
      precio: double.parse(_precioCtrl.text),
      categoria: categoria,
    );

    setState(() {
      _productos.add(nuevo);
      _nombreCtrl.clear();
      _cantidadCtrl.clear();
      _precioCtrl.clear();
      _categoriaCtrl.clear();
      _categoriaSeleccionada = null;
    });

    _formKey.currentState!.reset();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Producto "${nuevo.nombre}" agregado en "$categoria"'),
        backgroundColor: Colors.teal,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _eliminarProducto(String id) {
    setState(() => _productos.removeWhere((p) => p.id == id));
  }

  // -----------------------------------------------------------------------
  // Campo combinado: Autocomplete + escritura libre
  // -----------------------------------------------------------------------
  Widget _campoCategorias() {
    return FormField<String>(
      validator: (_) {
        final v = _categoriaCtrl.text.trim();
        if (v.isEmpty) return 'La categoría es obligatoria';
        if (v.length < 3) return 'Mínimo 3 caracteres';
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                // Muestra sugerencias que coincidan con lo escrito
                if (textEditingValue.text.isEmpty) return _categorias;
                return _categorias.where((c) => c
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase()));
              },
              displayStringForOption: (c) => c,
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                // Sincroniza el controller interno con nuestro _categoriaCtrl
                controller.addListener(() {
                  if (_categoriaCtrl.text != controller.text) {
                    _categoriaCtrl.text = controller.text;
                    field.didChange(controller.text.trim());
                  }
                });
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Categoría',
                    hintText: 'Elige una o escribe una nueva…',
                    prefixIcon: const Icon(Icons.category_outlined),
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        controller.clear();
                        _categoriaCtrl.clear();
                        field.didChange(null);
                      },
                    )
                        : null,
                    errorText: field.errorText,
                  ),
                  onChanged: (_) => field.didChange(controller.text.trim()),
                );
              },
              onSelected: (selection) {
                _categoriaCtrl.text = selection;
                field.didChange(selection);
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final opt = options.elementAt(index);
                          return ListTile(
                            leading: const Icon(Icons.label_outline,
                                color: Colors.teal, size: 18),
                            title: Text(opt),
                            onTap: () => onSelected(opt),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            // Chips de categorías disponibles (acceso rápido)
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _categorias.map((cat) {
                final seleccionado =
                    _categoriaCtrl.text.trim().toLowerCase() ==
                        cat.toLowerCase();
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _categoriaCtrl.text = cat;
                      field.didChange(cat);
                    });
                  },
                  child: Chip(
                    label: Text(cat,
                        style: TextStyle(
                          fontSize: 12,
                          color: seleccionado ? Colors.white : Colors.teal.shade800,
                        )),
                    backgroundColor: seleccionado
                        ? Colors.teal
                        : Colors.teal.shade50,
                    side: BorderSide(color: Colors.teal.shade200),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Productos'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_productos.length} items',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ---- Formulario ----
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Registrar producto',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Nombre
                  TextFormField(
                    controller: _nombreCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del producto',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty)
                        return 'El nombre es obligatorio';
                      if (v.trim().length <= 3)
                        return 'Debe tener más de 3 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Cantidad y Precio
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cantidadCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Cantidad',
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Obligatorio';
                            final n = int.tryParse(v);
                            if (n == null || n <= 0) return 'Debe ser > 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _precioCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio (S/.)',
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Obligatorio';
                            final n = double.tryParse(v);
                            if (n == null || n <= 0) return 'Debe ser > 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Campo combinado de categoría
                  _campoCategorias(),
                  const SizedBox(height: 16),

                  // Botón agregar
                  ElevatedButton.icon(
                    onPressed: _agregarProducto,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Agregar Producto'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Divisor con contador y total
          Container(
            color: Colors.teal.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.list_alt, size: 18, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(
                      '${_productos.length} productos',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ],
                ),
                Text(
                  'Total: S/. ${_productos.fold(0.0, (sum, p) => sum + p.subtotal).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // ---- Lista dinámica ----
          Expanded(
            child: _productos.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text('Aún no hay productos',
                      style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: _productos.length,
              itemBuilder: (context, index) {
                final p = _productos[index];
                return _TarjetaProducto(
                  producto: p,
                  onEliminar: () => _eliminarProducto(p.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget tarjeta de producto
// ---------------------------------------------------------------------------
class _TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEliminar;

  const _TarjetaProducto({
    required this.producto,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: Text(
            producto.nombre[0].toUpperCase(),
            style: const TextStyle(
                color: Colors.teal, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(producto.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.category_outlined,
                    size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(producto.categoria,
                    style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 12),
                const Icon(Icons.numbers, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('Cant: ${producto.cantidad}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Subtotal: S/. ${producto.subtotal.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.teal.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          tooltip: 'Eliminar producto',
          onPressed: onEliminar,
        ),
      ),
    );
  }
}