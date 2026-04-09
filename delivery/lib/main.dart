import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 4;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 24 << 20;
  runApp(const FoodDesignApp());
}

class FoodDesignApp extends StatelessWidget {
  const FoodDesignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Foodgo',
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const FoodDesignFlow(),
    );
  }
}

enum AppScreen {
  splash,
  home,
  product1,
  product2,
  product3,
  product4,
  product5,
  payment,
  popupMessage,
  userProfile,
  customerSupport,
}

enum HotspotAction {
  navigate,
  back,
  home,
  logout,
  showMessage,
  selectProduct,
  customizeSelectedProduct,
  updateQuantity,
  updateSpice,
  selectPaymentMethod,
  toggleSaveCard,
  submitSupport,
  editProfile,
}

class FoodDesignFlow extends StatefulWidget {
  const FoodDesignFlow({super.key});

  @override
  State<FoodDesignFlow> createState() => _FoodDesignFlowState();
}

class _FoodDesignFlowState extends State<FoodDesignFlow> {
  static const double _designWidth = 430;
  static const double _designHeight = 932;

  AppScreen _currentScreen = AppScreen.splash;
  final List<AppScreen> _history = <AppScreen>[];
  AppScreen _selectedProduct = AppScreen.product1;
  int _quantity = 2;
  String _spiceLevel = 'Hot';
  String _paymentMethod = 'credit';
  bool _saveCardDetails = true;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _startSplashTimer();
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  void _startSplashTimer() {
    _splashTimer?.cancel();
    _splashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _currentScreen == AppScreen.splash) {
        _replaceWith(AppScreen.home);
      }
    });
  }

  void _replaceWith(AppScreen screen) {
    _history.clear();
    setState(() {
      _currentScreen = screen;
    });
    _clearImageCache();
    _syncScreenState(screen);
    if (screen == AppScreen.splash) {
      _startSplashTimer();
    } else {
      _splashTimer?.cancel();
    }
  }

  void _goTo(AppScreen screen, {bool rememberCurrent = true}) {
    if (rememberCurrent && _currentScreen != screen) {
      _history.add(_currentScreen);
    }
    setState(() {
      _currentScreen = screen;
    });
    _clearImageCache();
    _syncScreenState(screen);
    _splashTimer?.cancel();
  }

  void _goBack({AppScreen fallback = AppScreen.home}) {
    if (_history.isNotEmpty) {
      final previousScreen = _history.removeLast();
      setState(() {
        _currentScreen = previousScreen;
      });
      _clearImageCache();
      _syncScreenState(previousScreen);
      return;
    }
    _replaceWith(fallback);
  }

  void _clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
  }

  void _syncScreenState(AppScreen screen) {
    if (_isProductScreen(screen)) {
      _selectedProduct = screen;
      _quantity = _defaultQuantityFor(screen);
    }
    if (screen == AppScreen.product5) {
      _quantity = _defaultQuantityFor(_selectedProduct);
    }
  }

  bool _isProductScreen(AppScreen screen) {
    return screen == AppScreen.product1 ||
        screen == AppScreen.product2 ||
        screen == AppScreen.product3 ||
        screen == AppScreen.product4;
  }

  int _defaultQuantityFor(AppScreen screen) {
    switch (screen) {
      case AppScreen.product1:
        return 2;
      case AppScreen.product2:
        return 1;
      case AppScreen.product3:
        return 2;
      case AppScreen.product4:
        return 4;
      case AppScreen.product5:
        return 2;
      case AppScreen.splash:
      case AppScreen.home:
      case AppScreen.payment:
      case AppScreen.popupMessage:
      case AppScreen.userProfile:
      case AppScreen.customerSupport:
        return _quantity;
    }
  }

  String _productName(AppScreen screen) {
    switch (screen) {
      case AppScreen.product1:
        return "Cheeseburger Wendy's Burger";
      case AppScreen.product2:
        return 'Hamburger Veggie Burger';
      case AppScreen.product3:
        return 'Hamburger Chicken Burger';
      case AppScreen.product4:
        return 'Fried Chicken Burger';
      case AppScreen.product5:
        return 'Burger personalizado';
      case AppScreen.splash:
      case AppScreen.home:
      case AppScreen.payment:
      case AppScreen.popupMessage:
      case AppScreen.userProfile:
      case AppScreen.customerSupport:
        return 'Burger';
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _handleHotspotTap(ScreenHotspot hotspot) {
    switch (hotspot.action) {
      case HotspotAction.navigate:
        if (hotspot.destination != null) {
          _goTo(hotspot.destination!, rememberCurrent: hotspot.rememberCurrent);
        }
        return;
      case HotspotAction.back:
        _goBack(fallback: hotspot.destination ?? AppScreen.home);
        return;
      case HotspotAction.home:
        _replaceWith(AppScreen.home);
        return;
      case HotspotAction.logout:
        _replaceWith(AppScreen.splash);
        return;
      case HotspotAction.showMessage:
        _showMessage(hotspot.message ?? 'Accion disponible.');
        return;
      case HotspotAction.selectProduct:
        if (hotspot.destination != null) {
          _selectedProduct = hotspot.destination!;
          _quantity = _defaultQuantityFor(_selectedProduct);
          _goTo(hotspot.destination!);
        }
        return;
      case HotspotAction.customizeSelectedProduct:
        _goTo(AppScreen.product5);
        _showMessage('Personalizando ${_productName(_selectedProduct)}');
        return;
      case HotspotAction.updateQuantity:
        final delta = hotspot.value ?? 0;
        setState(() {
          _quantity = (_quantity + delta).clamp(1, 9);
        });
        _showMessage('Porcion: $_quantity');
        return;
      case HotspotAction.updateSpice:
        final spice = hotspot.message ?? 'Hot';
        setState(() {
          _spiceLevel = spice;
        });
        _showMessage('Nivel de picante: $_spiceLevel');
        return;
      case HotspotAction.selectPaymentMethod:
        final method = hotspot.message ?? 'credit';
        setState(() {
          _paymentMethod = method;
        });
        _showMessage(
          method == 'credit'
              ? 'Tarjeta de credito seleccionada'
              : 'Tarjeta de debito seleccionada',
        );
        return;
      case HotspotAction.toggleSaveCard:
        setState(() {
          _saveCardDetails = !_saveCardDetails;
        });
        _showMessage(
          _saveCardDetails
              ? 'Se guardaran los datos de la tarjeta'
              : 'No se guardaran los datos de la tarjeta',
        );
        return;
      case HotspotAction.submitSupport:
        _showMessage('Mensaje enviado a soporte');
        return;
      case HotspotAction.editProfile:
        _showMessage('Edicion de perfil disponible en la siguiente iteracion');
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = _specFor(_currentScreen);
    return Scaffold(
      body: ColoredBox(
        color: spec.backgroundColor,
        child: SafeArea(
          child: Center(
            child: AspectRatio(
              aspectRatio: _designWidth / _designHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final actualWidth = constraints.maxWidth;
                  final actualHeight = constraints.maxHeight;
                  final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
                  final targetWidth = (actualWidth * devicePixelRatio).round();
                  final targetHeight = (actualHeight * devicePixelRatio).round();

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      IgnorePointer(
                        child: Image.asset(
                          spec.assetPath,
                          key: const Key('figma-screen'),
                          fit: BoxFit.cover,
                          cacheWidth: targetWidth > 0 ? targetWidth : null,
                          cacheHeight: targetHeight > 0 ? targetHeight : null,
                          filterQuality: FilterQuality.low,
                          excludeFromSemantics: true,
                        ),
                      ),
                      for (final hotspot in spec.hotspots)
                        Positioned(
                          left: hotspot.left * actualWidth,
                          top: hotspot.top * actualHeight,
                          width: hotspot.width * actualWidth,
                          height: hotspot.height * actualHeight,
                          child: Semantics(
                            button: true,
                            label: hotspot.label,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _handleHotspotTap(hotspot),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  ScreenSpec _specFor(AppScreen screen) {
    switch (screen) {
      case AppScreen.splash:
        return const ScreenSpec(
          assetPath: 'assets/figma/splash_screen.png',
          backgroundColor: Color(0xFFEF2A39),
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.home,
              left: 0,
              top: 0,
              width: 1,
              height: 1,
              label: 'Ir a inicio',
            ),
          ],
        );
      case AppScreen.home:
        return const ScreenSpec(
          assetPath: 'assets/figma/home.png',
          backgroundColor: Colors.white,
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.04,
              top: 0.17,
              width: 0.74,
              height: 0.07,
              label: 'Buscar',
              message: 'Busqueda disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.82,
              top: 0.17,
              width: 0.13,
              height: 0.07,
              label: 'Filtros',
              message: 'Filtros disponibles en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.userProfile,
              left: 0.82,
              top: 0.03,
              width: 0.12,
              height: 0.08,
              label: 'Abrir perfil superior',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.04,
              top: 0.28,
              width: 0.18,
              height: 0.06,
              label: 'Categoria All',
              message: 'Categoria All seleccionada',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.25,
              top: 0.28,
              width: 0.28,
              height: 0.06,
              label: 'Categoria Combos',
              message: 'Categoria Combos seleccionada',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.56,
              top: 0.28,
              width: 0.28,
              height: 0.06,
              label: 'Categoria Sliders',
              message: 'Categoria Sliders seleccionada',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.86,
              top: 0.28,
              width: 0.14,
              height: 0.06,
              label: 'Categoria Classic',
              message: 'Categoria Classic seleccionada',
            ),
            ScreenHotspot(
              action: HotspotAction.selectProduct,
              destination: AppScreen.product1,
              left: 0.05,
              top: 0.36,
              width: 0.42,
              height: 0.23,
              label: 'Abrir producto 1',
            ),
            ScreenHotspot(
              action: HotspotAction.selectProduct,
              destination: AppScreen.product2,
              left: 0.53,
              top: 0.36,
              width: 0.42,
              height: 0.23,
              label: 'Abrir producto 2',
            ),
            ScreenHotspot(
              action: HotspotAction.selectProduct,
              destination: AppScreen.product3,
              left: 0.05,
              top: 0.60,
              width: 0.42,
              height: 0.23,
              label: 'Abrir producto 3',
            ),
            ScreenHotspot(
              action: HotspotAction.selectProduct,
              destination: AppScreen.product4,
              left: 0.53,
              top: 0.60,
              width: 0.42,
              height: 0.23,
              label: 'Abrir producto 4',
            ),
            ScreenHotspot(
              action: HotspotAction.home,
              left: 0.01,
              top: 0.89,
              width: 0.16,
              height: 0.08,
              label: 'Inicio',
              rememberCurrent: false,
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.userProfile,
              left: 0.20,
              top: 0.89,
              width: 0.17,
              height: 0.08,
              label: 'Perfil',
            ),
            ScreenHotspot(
              action: HotspotAction.customizeSelectedProduct,
              left: 0.38,
              top: 0.83,
              width: 0.24,
              height: 0.14,
              label: 'Crear pedido',
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.customerSupport,
              left: 0.67,
              top: 0.89,
              width: 0.14,
              height: 0.08,
              label: 'Abrir soporte',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.84,
              top: 0.89,
              width: 0.14,
              height: 0.08,
              label: 'Favoritos',
              message: 'Favoritos disponibles en la siguiente iteracion',
            ),
          ],
        );
      case AppScreen.product1:
        return _productSpec('assets/figma/product1.png');
      case AppScreen.product2:
        return _productSpec('assets/figma/product2.png');
      case AppScreen.product3:
        return _productSpec('assets/figma/product3.png');
      case AppScreen.product4:
        return _productSpec('assets/figma/product4.png');
      case AppScreen.product5:
        return const ScreenSpec(
          assetPath: 'assets/figma/product5.png',
          backgroundColor: Colors.white,
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.back,
              left: 0.02,
              top: 0.02,
              width: 0.12,
              height: 0.07,
              label: 'Volver',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.88,
              top: 0.02,
              width: 0.10,
              height: 0.06,
              label: 'Buscar',
              message: 'Busqueda disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.updateSpice,
              left: 0.63,
              top: 0.23,
              width: 0.15,
              height: 0.08,
              label: 'Picante suave',
              message: 'Mild',
            ),
            ScreenHotspot(
              action: HotspotAction.updateSpice,
              left: 0.79,
              top: 0.23,
              width: 0.17,
              height: 0.08,
              label: 'Picante alto',
              message: 'Hot',
            ),
            ScreenHotspot(
              action: HotspotAction.updateQuantity,
              left: 0.63,
              top: 0.38,
              width: 0.10,
              height: 0.06,
              label: 'Reducir porcion',
              value: -1,
            ),
            ScreenHotspot(
              action: HotspotAction.updateQuantity,
              left: 0.88,
              top: 0.38,
              width: 0.10,
              height: 0.06,
              label: 'Aumentar porcion',
              value: 1,
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.03,
              top: 0.53,
              width: 0.22,
              height: 0.12,
              label: 'Tomato',
              message: 'Tomato agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.30,
              top: 0.53,
              width: 0.22,
              height: 0.12,
              label: 'Onions',
              message: 'Onions agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.57,
              top: 0.53,
              width: 0.22,
              height: 0.12,
              label: 'Pickles',
              message: 'Pickles agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.84,
              top: 0.53,
              width: 0.15,
              height: 0.12,
              label: 'Bacons',
              message: 'Bacons agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.03,
              top: 0.69,
              width: 0.22,
              height: 0.12,
              label: 'Fries',
              message: 'Fries agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.30,
              top: 0.69,
              width: 0.22,
              height: 0.12,
              label: 'Coleslaw',
              message: 'Coleslaw agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.57,
              top: 0.69,
              width: 0.22,
              height: 0.12,
              label: 'Salad',
              message: 'Salad agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.84,
              top: 0.69,
              width: 0.15,
              height: 0.12,
              label: 'Onion',
              message: 'Onion agregado',
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.payment,
              left: 0.49,
              top: 0.86,
              width: 0.47,
              height: 0.08,
              label: 'Ordenar ahora',
            ),
          ],
        );
      case AppScreen.payment:
        return const ScreenSpec(
          assetPath: 'assets/figma/payment.png',
          backgroundColor: Colors.white,
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.back,
              left: 0.02,
              top: 0.02,
              width: 0.12,
              height: 0.07,
              label: 'Volver',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.88,
              top: 0.02,
              width: 0.10,
              height: 0.06,
              label: 'Buscar',
              message: 'Busqueda disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.selectPaymentMethod,
              left: 0.03,
              top: 0.49,
              width: 0.93,
              height: 0.10,
              label: 'Seleccionar tarjeta de credito',
              message: 'credit',
            ),
            ScreenHotspot(
              action: HotspotAction.selectPaymentMethod,
              left: 0.03,
              top: 0.61,
              width: 0.93,
              height: 0.10,
              label: 'Seleccionar tarjeta de debito',
              message: 'debit',
            ),
            ScreenHotspot(
              action: HotspotAction.toggleSaveCard,
              left: 0.03,
              top: 0.74,
              width: 0.70,
              height: 0.05,
              label: 'Guardar tarjeta',
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.popupMessage,
              left: 0.47,
              top: 0.87,
              width: 0.44,
              height: 0.09,
              label: 'Pagar pedido',
            ),
          ],
        );
      case AppScreen.popupMessage:
        return const ScreenSpec(
          assetPath: 'assets/figma/popup_message.png',
          backgroundColor: Colors.white,
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.home,
              left: 0.24,
              top: 0.62,
              width: 0.52,
              height: 0.08,
              label: 'Volver al inicio',
            ),
          ],
        );
      case AppScreen.userProfile:
        return const ScreenSpec(
          assetPath: 'assets/figma/user_profile.png',
          backgroundColor: Color(0xFFEF2A39),
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.back,
              left: 0.02,
              top: 0.02,
              width: 0.12,
              height: 0.07,
              label: 'Volver',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.89,
              top: 0.02,
              width: 0.09,
              height: 0.06,
              label: 'Configuracion',
              message: 'Configuracion disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.navigate,
              destination: AppScreen.payment,
              left: 0.08,
              top: 0.72,
              width: 0.84,
              height: 0.05,
              label: 'Abrir detalles de pago',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.08,
              top: 0.78,
              width: 0.84,
              height: 0.05,
              label: 'Abrir historial de pedidos',
              message:
                  'Historial de pedidos disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.editProfile,
              left: 0.04,
              top: 0.88,
              width: 0.42,
              height: 0.08,
              label: 'Editar perfil',
            ),
            ScreenHotspot(
              action: HotspotAction.logout,
              left: 0.55,
              top: 0.88,
              width: 0.40,
              height: 0.08,
              label: 'Cerrar sesion',
            ),
          ],
        );
      case AppScreen.customerSupport:
        return const ScreenSpec(
          assetPath: 'assets/figma/customer_support.png',
          backgroundColor: Colors.white,
          hotspots: [
            ScreenHotspot(
              action: HotspotAction.back,
              left: 0.02,
              top: 0.02,
              width: 0.12,
              height: 0.07,
              label: 'Volver',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.88,
              top: 0.02,
              width: 0.09,
              height: 0.05,
              label: 'Opciones de chat',
              message: 'Opciones de chat disponibles en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.showMessage,
              left: 0.05,
              top: 0.88,
              width: 0.73,
              height: 0.08,
              label: 'Escribir mensaje',
              message: 'Entrada de texto disponible en la siguiente iteracion',
            ),
            ScreenHotspot(
              action: HotspotAction.submitSupport,
              left: 0.78,
              top: 0.88,
              width: 0.17,
              height: 0.08,
              label: 'Enviar mensaje',
            ),
          ],
        );
    }
  }

  ScreenSpec _productSpec(String assetPath) {
    return ScreenSpec(
      assetPath: assetPath,
      backgroundColor: Colors.white,
      hotspots: const [
        ScreenHotspot(
          action: HotspotAction.back,
          left: 0.02,
          top: 0.02,
          width: 0.12,
          height: 0.07,
          label: 'Volver',
        ),
        ScreenHotspot(
          action: HotspotAction.showMessage,
          left: 0.88,
          top: 0.02,
          width: 0.10,
          height: 0.06,
          label: 'Buscar',
          message: 'Busqueda disponible en la siguiente iteracion',
        ),
        ScreenHotspot(
          action: HotspotAction.updateSpice,
          left: 0.04,
          top: 0.73,
          width: 0.22,
          height: 0.07,
          label: 'Picante suave',
          message: 'Mild',
        ),
        ScreenHotspot(
          action: HotspotAction.updateSpice,
          left: 0.30,
          top: 0.73,
          width: 0.18,
          height: 0.07,
          label: 'Picante alto',
          message: 'Hot',
        ),
        ScreenHotspot(
          action: HotspotAction.updateQuantity,
          left: 0.67,
          top: 0.73,
          width: 0.10,
          height: 0.07,
          label: 'Reducir porcion',
          value: -1,
        ),
        ScreenHotspot(
          action: HotspotAction.updateQuantity,
          left: 0.88,
          top: 0.73,
          width: 0.10,
          height: 0.07,
          label: 'Aumentar porcion',
          value: 1,
        ),
        ScreenHotspot(
          action: HotspotAction.customizeSelectedProduct,
          left: 0.36,
          top: 0.86,
          width: 0.58,
          height: 0.10,
          label: 'Ordenar ahora',
        ),
      ],
    );
  }
}

class ScreenSpec {
  const ScreenSpec({
    required this.assetPath,
    required this.backgroundColor,
    required this.hotspots,
  });

  final String assetPath;
  final Color backgroundColor;
  final List<ScreenHotspot> hotspots;
}

class ScreenHotspot {
  const ScreenHotspot({
    required this.action,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.label,
    this.destination,
    this.message,
    this.value,
    this.rememberCurrent = true,
  });

  final HotspotAction action;
  final AppScreen? destination;
  final double left;
  final double top;
  final double width;
  final double height;
  final String label;
  final String? message;
  final int? value;
  final bool rememberCurrent;
}
