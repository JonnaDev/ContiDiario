import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Formato para moneda colombiana (COP)
  static final NumberFormat _copFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0, // Pesos colombianos no usan decimales
  );

  // Formato sin símbolo
  static final NumberFormat _copFormatterNoSymbol = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '',
    decimalDigits: 0,
  );

  // Formatear a COP con símbolo
  static String formatCOP(double amount) {
    return _copFormatter.format(amount);
  }

  // Formatear a COP sin símbolo
  static String formatCOPNoSymbol(double amount) {
    return _copFormatterNoSymbol.format(amount).trim();
  }

  // Parsear string a double (eliminar puntos y símbolos)
  static double? parseCOP(String value) {
    try {
      // Eliminar símbolo de moneda, espacios y puntos
      String cleaned = value.replaceAll(RegExp(r'[\$\s\.]'), '');
      // Reemplazar coma por punto si existe (aunque COP no usa decimales)
      cleaned = cleaned.replaceAll(',', '.');
      return double.tryParse(cleaned);
    } catch (e) {
      return null;
    }
  }

  // Formatear con abreviaciones (K, M)
  static String formatCOPCompact(double amount) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return formatCOP(amount);
    }
  }
}
