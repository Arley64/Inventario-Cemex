# Estructura de la Aplicación de Inventario

Esta aplicación de inventario offline está estructurada siguiendo principios de arquitectura limpia y separación de responsabilidades.

## Estructura de Carpetas

```
lib/
├── models/              # Modelos de datos
│   ├── producto.dart
│   ├── categoria.dart
│   └── movimiento_inventario.dart
├── services/            # Servicios de negocio
│   ├── hive_service.dart
│   └── product_service.dart
├── repositories/        # Repositorios para acceso a datos
│   ├── product_repository.dart
│   ├── categoria_repository.dart
│   └── movimiento_repository.dart
├── screens/             # Pantallas de la aplicación
│   ├── lista_productos_screen.dart
│   ├── agregar_producto_screen.dart
│   ├── editar_producto_screen.dart
│   └── detalle_producto_screen.dart
├── widgets/             # Widgets reutilizables
│   ├── product_card.dart
│   └── product_form.dart
├── utils/               # Utilidades y constantes
│   └── constants.dart
└── main.dart            # Punto de entrada de la aplicación
```

## Configuración Inicial

Para que la aplicación funcione correctamente, necesitas generar los adaptadores de Hive:

```bash
flutter pub get
flutter pub run build_runner build
```

## Características

- **Almacenamiento Offline**: Usa Hive para almacenamiento local
- **Gestión de Productos**: CRUD completo de productos
- **Control de Inventario**: Ajustes de entrada, salida y ajustes de stock
- **Alertas de Stock Bajo**: Notificaciones cuando el stock está bajo el mínimo
- **Búsqueda**: Búsqueda de productos por nombre o código de barras
- **Categorías**: Organización de productos por categorías

## Modelos

- **Producto**: Información del producto (nombre, precio, cantidad, etc.)
- **Categoría**: Categorías para organizar productos
- **MovimientoInventario**: Historial de movimientos de inventario

## Servicios

- **HiveService**: Inicialización y configuración de Hive
- **ProductService**: Lógica de negocio para productos

## Repositorios

- **ProductRepository**: Acceso a datos de productos
- **CategoriaRepository**: Acceso a datos de categorías
- **MovimientoRepository**: Acceso a datos de movimientos

