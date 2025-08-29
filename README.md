# flutter_product_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

/////////////BLOC/////////////////////
Para este proyecto optamos por BLoC/Cubit porque nos da un flujo de datos predecible, testeable y escalable sin acoplar la UI a los detalles de obtención de datos. En nuestro caso, la pantalla de productos combina varias fuentes y efectos asíncronos:

Carga inicial remota de products (ProductsRemoteDatasource).

Lectura local de favorites (FavoritesRepository).

Feature flags asíncronos (asset JSON) que disparan ofertas condicionales.

Acciones de usuario con efectos inmediatos (toggle de favoritos).

Integración con APIs de plataforma (batería por MethodChannel), sin mezclarlo con el estado de UI.

//////////////////////////////////////////////////////////////////////////////////////////
## Pruebas y cobertura

**Requisito:** mínimo **70%** de cobertura total.  
**Resultado actual:** (medido con `flutter test --coverage`)

Este proyecto incluye **pruebas unitarias y de widget** para:
- `ProductsCubit` (cargas, ofertas, errores, favoritos)
- `ProductsPage` (loading, error, lista, ofertas, botón de batería)
- `ProductsRemoteDatasource` (200 / errores HTTP)
- `FavoritesRepository`
- `FeatureFlagsRepository` (lectura de asset y errores)
- `BatteryRepository` (éxito y `PlatformException`)
- `DioClient` (timeouts, headers, interceptores)

### Cómo generar el reporte de cobertura

```bash
flutter test --coverage