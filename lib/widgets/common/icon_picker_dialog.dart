import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class IconPickerDialog extends StatefulWidget {
  final String? currentIcon;

  const IconPickerDialog({super.key, this.currentIcon});

  @override
  State<IconPickerDialog> createState() => _IconPickerDialogState();
}

class _IconPickerDialogState extends State<IconPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredIcons = [];

  // Lista completa de iconos disponibles (100+ iconos)
  final List<Map<String, dynamic>> _allIcons = [
    // Categorías básicas
    {'name': 'category', 'icon': Icons.category, 'label': 'Categoría'},
    {'name': 'shopping_cart', 'icon': Icons.shopping_cart, 'label': 'Carrito'},
    {'name': 'shopping_bag', 'icon': Icons.shopping_bag, 'label': 'Bolsa'},

    // Comida y bebida
    {'name': 'restaurant', 'icon': Icons.restaurant, 'label': 'Restaurante'},
    {'name': 'local_cafe', 'icon': Icons.local_cafe, 'label': 'Café'},
    {'name': 'fastfood', 'icon': Icons.fastfood, 'label': 'Comida rápida'},
    {'name': 'local_pizza', 'icon': Icons.local_pizza, 'label': 'Pizza'},
    {'name': 'local_bar', 'icon': Icons.local_bar, 'label': 'Bar'},
    {'name': 'cake', 'icon': Icons.cake, 'label': 'Pastel'},
    {'name': 'lunch_dining', 'icon': Icons.lunch_dining, 'label': 'Comida'},
    {'name': 'dinner_dining', 'icon': Icons.dinner_dining, 'label': 'Cena'},
    {'name': 'breakfast_dining', 'icon': Icons.breakfast_dining, 'label': 'Desayuno'},

    // Hogar
    {'name': 'home', 'icon': Icons.home, 'label': 'Casa'},
    {'name': 'house', 'icon': Icons.house, 'label': 'Hogar'},
    {'name': 'cottage', 'icon': Icons.cottage, 'label': 'Cabaña'},
    {'name': 'bed', 'icon': Icons.bed, 'label': 'Cama'},
    {'name': 'chair', 'icon': Icons.chair, 'label': 'Silla'},
    {'name': 'countertops', 'icon': Icons.countertops, 'label': 'Cocina'},
    {'name': 'light', 'icon': Icons.lightbulb, 'label': 'Luz'},
    {'name': 'water_drop', 'icon': Icons.water_drop, 'label': 'Agua'},
    {'name': 'electric_bolt', 'icon': Icons.electric_bolt, 'label': 'Electricidad'},

    // Transporte
    {'name': 'directions_car', 'icon': Icons.directions_car, 'label': 'Auto'},
    {'name': 'directions_bus', 'icon': Icons.directions_bus, 'label': 'Bus'},
    {'name': 'two_wheeler', 'icon': Icons.two_wheeler, 'label': 'Moto'},
    {'name': 'subway', 'icon': Icons.subway, 'label': 'Metro'},
    {'name': 'train', 'icon': Icons.train, 'label': 'Tren'},
    {'name': 'flight', 'icon': Icons.flight, 'label': 'Avión'},
    {'name': 'local_taxi', 'icon': Icons.local_taxi, 'label': 'Taxi'},
    {'name': 'directions_bike', 'icon': Icons.directions_bike, 'label': 'Bicicleta'},
    {'name': 'local_shipping', 'icon': Icons.local_shipping, 'label': 'Envío'},
    {'name': 'local_gas_station', 'icon': Icons.local_gas_station, 'label': 'Gasolina'},

    // Salud
    {'name': 'local_hospital', 'icon': Icons.local_hospital, 'label': 'Hospital'},
    {'name': 'medical_services', 'icon': Icons.medical_services, 'label': 'Médico'},
    {'name': 'medication', 'icon': Icons.medication, 'label': 'Medicamento'},
    {'name': 'healing', 'icon': Icons.healing, 'label': 'Curación'},
    {'name': 'vaccines', 'icon': Icons.vaccines, 'label': 'Vacuna'},
    {'name': 'health_and_safety', 'icon': Icons.health_and_safety, 'label': 'Salud'},
    {'name': 'spa', 'icon': Icons.spa, 'label': 'Spa'},
    {'name': 'fitness_center', 'icon': Icons.fitness_center, 'label': 'Gimnasio'},

    // Finanzas
    {'name': 'credit_card', 'icon': Icons.credit_card, 'label': 'Tarjeta'},
    {'name': 'receipt', 'icon': Icons.receipt, 'label': 'Recibo'},
    {'name': 'receipt_long', 'icon': Icons.receipt_long, 'label': 'Factura'},
    {'name': 'attach_money', 'icon': Icons.attach_money, 'label': 'Dinero'},
    {'name': 'account_balance', 'icon': Icons.account_balance, 'label': 'Banco'},
    {'name': 'savings', 'icon': Icons.savings, 'label': 'Ahorros'},
    {'name': 'payments', 'icon': Icons.payments, 'label': 'Pagos'},
    {'name': 'currency_exchange', 'icon': Icons.currency_exchange, 'label': 'Cambio'},

    // Lujo y entretenimiento
    {'name': 'diamond', 'icon': Icons.diamond, 'label': 'Diamante'},
    {'name': 'movie', 'icon': Icons.movie, 'label': 'Cine'},
    {'name': 'theater_comedy', 'icon': Icons.theater_comedy, 'label': 'Teatro'},
    {'name': 'sports_esports', 'icon': Icons.sports_esports, 'label': 'Videojuegos'},
    {'name': 'music_note', 'icon': Icons.music_note, 'label': 'Música'},
    {'name': 'headphones', 'icon': Icons.headphones, 'label': 'Audífonos'},
    {'name': 'nightlife', 'icon': Icons.nightlife, 'label': 'Vida nocturna'},
    {'name': 'celebration', 'icon': Icons.celebration, 'label': 'Celebración'},
    {'name': 'redeem', 'icon': Icons.redeem, 'label': 'Regalo'},

    // Educación y trabajo
    {'name': 'school', 'icon': Icons.school, 'label': 'Escuela'},
    {'name': 'work', 'icon': Icons.work, 'label': 'Trabajo'},
    {'name': 'business_center', 'icon': Icons.business_center, 'label': 'Oficina'},
    {'name': 'laptop', 'icon': Icons.laptop, 'label': 'Laptop'},
    {'name': 'phone', 'icon': Icons.phone, 'label': 'Teléfono'},
    {'name': 'book', 'icon': Icons.book, 'label': 'Libro'},
    {'name': 'menu_book', 'icon': Icons.menu_book, 'label': 'Cuaderno'},
    {'name': 'science', 'icon': Icons.science, 'label': 'Ciencia'},

    // Deportes
    {'name': 'sports_soccer', 'icon': Icons.sports_soccer, 'label': 'Fútbol'},
    {'name': 'sports_basketball', 'icon': Icons.sports_basketball, 'label': 'Basketball'},
    {'name': 'sports_tennis', 'icon': Icons.sports_tennis, 'label': 'Tenis'},
    {'name': 'sports_baseball', 'icon': Icons.sports_baseball, 'label': 'Béisbol'},
    {'name': 'pool', 'icon': Icons.pool, 'label': 'Piscina'},
    {'name': 'downhill_skiing', 'icon': Icons.downhill_skiing, 'label': 'Ski'},

    // Familia y mascotas
    {'name': 'pets', 'icon': Icons.pets, 'label': 'Mascotas'},
    {'name': 'child_care', 'icon': Icons.child_care, 'label': 'Niños'},
    {'name': 'elderly', 'icon': Icons.elderly, 'label': 'Adultos mayores'},
    {'name': 'face', 'icon': Icons.face, 'label': 'Persona'},
    {'name': 'people', 'icon': Icons.people, 'label': 'Gente'},
    {'name': 'family_restroom', 'icon': Icons.family_restroom, 'label': 'Familia'},

    // Ropa y belleza
    {'name': 'checkroom', 'icon': Icons.checkroom, 'label': 'Ropa'},
    {'name': 'watch', 'icon': Icons.watch, 'label': 'Reloj'},
    {'name': 'face_retouching_natural', 'icon': Icons.face_retouching_natural, 'label': 'Belleza'},
    {'name': 'cut', 'icon': Icons.cut, 'label': 'Corte'},

    // Tecnología
    {'name': 'smartphone', 'icon': Icons.smartphone, 'label': 'Smartphone'},
    {'name': 'tablet', 'icon': Icons.tablet, 'label': 'Tablet'},
    {'name': 'computer', 'icon': Icons.computer, 'label': 'Computadora'},
    {'name': 'headset', 'icon': Icons.headset, 'label': 'Headset'},
    {'name': 'mouse', 'icon': Icons.mouse, 'label': 'Mouse'},
    {'name': 'keyboard', 'icon': Icons.keyboard, 'label': 'Teclado'},
    {'name': 'camera', 'icon': Icons.camera_alt, 'label': 'Cámara'},

    // Otros
    {'name': 'emergency', 'icon': Icons.emergency, 'label': 'Emergencia'},
    {'name': 'build', 'icon': Icons.build, 'label': 'Herramienta'},
    {'name': 'construction', 'icon': Icons.construction, 'label': 'Construcción'},
    {'name': 'cleaning_services', 'icon': Icons.cleaning_services, 'label': 'Limpieza'},
    {'name': 'local_laundry_service', 'icon': Icons.local_laundry_service, 'label': 'Lavandería'},
    {'name': 'park', 'icon': Icons.park, 'label': 'Parque'},
    {'name': 'interests', 'icon': Icons.interests, 'label': 'Intereses'},
    {'name': 'handyman', 'icon': Icons.handyman, 'label': 'Reparaciones'},
  ];

  @override
  void initState() {
    super.initState();
    _filteredIcons = List.from(_allIcons);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterIcons(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredIcons = List.from(_allIcons);
      } else {
        _filteredIcons = _allIcons.where((icon) {
          final label = icon['label'].toString().toLowerCase();
          final name = icon['name'].toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return label.contains(searchLower) || name.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600, maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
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
                          'Seleccionar Icono',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Búsqueda
                  TextField(
                    controller: _searchController,
                    onChanged: _filterIcons,
                    style: const TextStyle(color: AppColors.white),
                    decoration: InputDecoration(
                      hintText: 'Buscar icono...',
                      hintStyle: TextStyle(color: AppColors.white.withValues(alpha: 0.7)),
                      prefixIcon: Icon(Icons.search, color: AppColors.white.withValues(alpha: 0.7)),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: AppColors.white.withValues(alpha: 0.7)),
                              onPressed: () {
                                _searchController.clear();
                                _filterIcons('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.white.withValues(alpha: 0.2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),

            // Grid de iconos
            Expanded(
              child: _filteredIcons.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: AppColors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron iconos',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.grey,
                                ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _filteredIcons.length,
                      itemBuilder: (context, index) {
                        final iconData = _filteredIcons[index];
                        final isSelected = iconData['name'] == widget.currentIcon;

                        return InkWell(
                          onTap: () => Navigator.pop(context, iconData['name']),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : AppColors.greyLight.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  iconData['icon'],
                                  size: 28,
                                  color: isSelected ? AppColors.primary : AppColors.greyDark,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  iconData['label'],
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontSize: 9,
                                        color: isSelected ? AppColors.primary : AppColors.grey,
                                      ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Footer con contador
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.greyLight.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Text(
                '${_filteredIcons.length} ${_filteredIcons.length == 1 ? 'icono' : 'iconos'} disponibles',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
