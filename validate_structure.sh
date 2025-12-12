#!/bin/bash

# Script para validar la estructura del proyecto MarketMove
# Uso: bash validate_structure.sh

echo "🔍 Validando estructura del proyecto MarketMove..."
echo ""

# Directorios requeridos
REQUIRED_DIRS=(
    "lib/src/features/auth"
    "lib/src/features/ventas"
    "lib/src/features/gastos"
    "lib/src/features/productos"
    "lib/src/features/resumen"
    "lib/src/shared/widgets"
    "lib/src/shared/models"
    "lib/src/shared/services"
    "lib/src/shared/providers"
    "assets/images"
    "assets/icons"
)

# Archivos requeridos
REQUIRED_FILES=(
    "lib/main.dart"
    "pubspec.yaml"
    "README.md"
    "DESARROLLO.md"
    "lib/src/features/auth/auth_feature.dart"
    "lib/src/features/ventas/ventas_feature.dart"
    "lib/src/features/gastos/gastos_feature.dart"
    "lib/src/features/productos/productos_feature.dart"
    "lib/src/features/resumen/resumen_feature.dart"
    "lib/src/shared/widgets/app_button.dart"
    "lib/src/shared/widgets/widgets.dart"
    "lib/src/shared/models/user.dart"
    "lib/src/shared/models/models.dart"
    "lib/src/shared/services/api_service.dart"
    "lib/src/shared/services/services.dart"
    "lib/src/shared/providers/providers.dart"
)

# Validar directorios
echo "Validando directorios..."
for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "✅ $dir"
    else
        echo "❌ $dir - NO ENCONTRADO"
    fi
done

echo ""
echo "Validando archivos..."
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file - NO ENCONTRADO"
    fi
done

echo ""
echo "🎉 Validación completada!"
