/// Modelo de Estadísticas del Dashboard

class DashboardStats {
  final double totalVentas;
  final double totalGastos;
  final double ganancia;
  final int productosEnStock;
  final int usuariosActivos;
  final DateTime ultimaActualizacion;

  DashboardStats({
    required this.totalVentas,
    required this.totalGastos,
    required this.ganancia,
    required this.productosEnStock,
    required this.usuariosActivos,
    required this.ultimaActualizacion,
  });

  /// Calcular ganancia
  double calcularGanancia() => totalVentas - totalGastos;

  /// Calcular margen de ganancia
  double calcularMargenGanancia() {
    if (totalVentas == 0) return 0;
    return (ganancia / totalVentas) * 100;
  }

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalVentas: (json['totalVentas'] as num).toDouble(),
      totalGastos: (json['totalGastos'] as num).toDouble(),
      ganancia: (json['ganancia'] as num).toDouble(),
      productosEnStock: json['productosEnStock'] as int,
      usuariosActivos: json['usuariosActivos'] as int,
      ultimaActualizacion: DateTime.parse(json['ultimaActualizacion'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalVentas': totalVentas,
      'totalGastos': totalGastos,
      'ganancia': ganancia,
      'productosEnStock': productosEnStock,
      'usuariosActivos': usuariosActivos,
      'ultimaActualizacion': ultimaActualizacion.toIso8601String(),
    };
  }
}
