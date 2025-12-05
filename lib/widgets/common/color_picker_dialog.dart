import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class ColorPickerDialog extends StatefulWidget {
  final String? currentColor;

  const ColorPickerDialog({super.key, this.currentColor});

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late String _selectedColor;

  // Paleta extendida de colores
  final List<Map<String, String>> _colorPalette = [
    // Rojos
    {'hex': '#F44336', 'name': 'Rojo'},
    {'hex': '#E91E63', 'name': 'Rosa'},
    {'hex': '#C62828', 'name': 'Rojo oscuro'},
    {'hex': '#D32F2F', 'name': 'Rojo medio'},
    {'hex': '#EF5350', 'name': 'Rojo claro'},

    // Púrpuras
    {'hex': '#9C27B0', 'name': 'Púrpura'},
    {'hex': '#673AB7', 'name': 'Violeta'},
    {'hex': '#6A1B9A', 'name': 'Púrpura oscuro'},
    {'hex': '#8E24AA', 'name': 'Púrpura medio'},
    {'hex': '#AB47BC', 'name': 'Púrpura claro'},

    // Azules
    {'hex': '#2196F3', 'name': 'Azul'},
    {'hex': '#3F51B5', 'name': 'Azul índigo'},
    {'hex': '#1976D2', 'name': 'Azul oscuro'},
    {'hex': '#1E88E5', 'name': 'Azul medio'},
    {'hex': '#42A5F5', 'name': 'Azul claro'},
    {'hex': '#03A9F4', 'name': 'Azul cielo'},
    {'hex': '#00BCD4', 'name': 'Cyan'},
    {'hex': '#0097A7', 'name': 'Cyan oscuro'},

    // Verdes
    {'hex': '#4CAF50', 'name': 'Verde'},
    {'hex': '#8BC34A', 'name': 'Verde lima'},
    {'hex': '#388E3C', 'name': 'Verde oscuro'},
    {'hex': '#43A047', 'name': 'Verde medio'},
    {'hex': '#66BB6A', 'name': 'Verde claro'},
    {'hex': '#009688', 'name': 'Verde azulado'},
    {'hex': '#00897B', 'name': 'Turquesa'},

    // Amarillos y naranjas
    {'hex': '#FFEB3B', 'name': 'Amarillo'},
    {'hex': '#FFC107', 'name': 'Ámbar'},
    {'hex': '#FF9800', 'name': 'Naranja'},
    {'hex': '#F57C00', 'name': 'Naranja oscuro'},
    {'hex': '#FFB74D', 'name': 'Naranja claro'},
    {'hex': '#FFA726', 'name': 'Naranja medio'},

    // Marrones
    {'hex': '#795548', 'name': 'Marrón'},
    {'hex': '#6D4C41', 'name': 'Marrón oscuro'},
    {'hex': '#8D6E63', 'name': 'Marrón claro'},
    {'hex': '#5D4037', 'name': 'Chocolate'},

    // Grises
    {'hex': '#9E9E9E', 'name': 'Gris'},
    {'hex': '#607D8B', 'name': 'Gris azulado'},
    {'hex': '#757575', 'name': 'Gris medio'},
    {'hex': '#616161', 'name': 'Gris oscuro'},
    {'hex': '#BDBDBD', 'name': 'Gris claro'},
    {'hex': '#455A64', 'name': 'Azul gris'},

    // Colores especiales
    {'hex': '#FF5722', 'name': 'Naranja profundo'},
    {'hex': '#E65100', 'name': 'Naranja quemado'},
    {'hex': '#CDDC39', 'name': 'Lima'},
    {'hex': '#9E9D24', 'name': 'Lima oscuro'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.currentColor ?? _colorPalette.first['hex']!;
  }

  @override
  Widget build(BuildContext context) {
    final currentColorObj = Color(
      int.parse(_selectedColor.replaceFirst('#', '0xFF')),
    );

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600, maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header con preview
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: currentColorObj,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Seleccionar Color',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: _getContrastColor(currentColorObj),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: _getContrastColor(currentColorObj),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: currentColorObj,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.greyLight, width: 2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedColor,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Grid de colores
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _colorPalette.length,
                itemBuilder: (context, index) {
                  final colorData = _colorPalette[index];
                  final colorHex = colorData['hex']!;
                  final colorObj = Color(
                    int.parse(colorHex.replaceFirst('#', '0xFF')),
                  );
                  final isSelected = colorHex == _selectedColor;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorHex;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorObj,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.black : AppColors.greyLight,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: colorObj.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check,
                              color: _getContrastColor(colorObj),
                              size: 24,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),

            // Botones
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.greyLight.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, _selectedColor),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentColorObj,
                        foregroundColor: _getContrastColor(currentColorObj),
                      ),
                      child: const Text('Seleccionar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getContrastColor(Color color) {
    // Calcular luminancia para determinar si usar blanco o negro
    final red = (color.r * 255.0).round() & 0xff;
    final green = (color.g * 255.0).round() & 0xff;
    final blue = (color.b * 255.0).round() & 0xff;
    final luminance = (0.299 * red + 0.587 * green + 0.114 * blue) / 255;
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
