// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Lenvilo';

  @override
  String get homeLabel => 'Inicio';

  @override
  String get storeTabLabel => 'Tienda';

  @override
  String get wishlistLabel => 'Favoritos';

  @override
  String get profileTabLabel => 'Perfil';

  @override
  String get retry => 'Reintentar';

  @override
  String get tryAgain => 'Volver a intentar';

  @override
  String get close => 'Cerrar';

  @override
  String get save => 'Guardar';

  @override
  String get saving => 'Guardando...';

  @override
  String get edit => 'Editar';

  @override
  String get remove => 'Quitar';

  @override
  String get browseProducts => 'Ver productos';

  @override
  String get enterFullNameError => 'Escribe tu nombre completo.';

  @override
  String get signInAgain => 'Vuelve a iniciar sesión.';

  @override
  String get networkErrorRetry => 'Comprueba tu conexión a Internet e inténtalo de nuevo.';

  @override
  String get sessionCheckFailed => 'No se pudo verificar tu sesión. Inténtalo de nuevo.';

  @override
  String get onboardingDiscoverTitle => 'Encuentra tu próximo favorito';

  @override
  String get onboardingDiscoverDescription => 'Descubre las novedades y encuentra básicos que encajen con tu estilo.';

  @override
  String get onboardingRefreshTitle => 'Atrévete con algo nuevo';

  @override
  String get onboardingRefreshDescription => 'Renueva tu estilo con prendas que destaquen en cualquier ocasión.';

  @override
  String get onboardingFavoritesTitle => 'Hazlo tuyo';

  @override
  String get onboardingFavoritesDescription => 'Encuentra prendas que te gusten y guarda tus favoritas para tu próxima visita.';

  @override
  String get signInLoading => 'Cargando...';

  @override
  String continueWithProvider(String providerName) {
    return 'Continuar con $providerName';
  }

  @override
  String get appSettings => 'Ajustes de la app';

  @override
  String get themeLabel => 'Tema';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageSpanish => 'Español';

  @override
  String get autoplayBanners => 'Rotación automática de banners';

  @override
  String get autoplayBannersDescription => 'Cambiar automáticamente los banners de inicio';

  @override
  String get aboutLenvilo => 'Acerca de Lenvilo';

  @override
  String get aboutLenviloSubtitle => 'Información de la app y licencias de código abierto';

  @override
  String get selectTheme => 'Elige un tema';

  @override
  String get selectLanguage => 'Elige un idioma';

  @override
  String aboutCopyright(int year) {
    return '© $year Lenvilo';
  }

  @override
  String get aboutLenviloDescription => 'Descubre novedades, guarda tus favoritos y encuentra básicos para el día a día con Lenvilo.';

  @override
  String get themeSystem => 'Predeterminado del sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get wishlistEmpty => 'Tu lista de favoritos está vacía. Toca un corazón para guardar un producto.';

  @override
  String get searchProducts => 'Buscar productos';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get noSearchResults => 'No hay productos que coincidan con tu búsqueda.';

  @override
  String get noProducts => 'Aún no hay productos disponibles.';

  @override
  String get noCategoryProducts => 'Aún no hay productos en esta categoría.';

  @override
  String get productTitle => 'Producto';

  @override
  String get productNotFound => 'Producto no encontrado';

  @override
  String get productUnavailable => 'Este producto no está disponible.';

  @override
  String get back => 'Volver';

  @override
  String discountBadge(int percentage) {
    return '−$percentage%';
  }

  @override
  String get stockLabel => 'Disponibilidad: ';

  @override
  String get inStock => 'Disponible';

  @override
  String get outOfStock => 'Agotado';

  @override
  String get productDescription => 'Descripción';

  @override
  String get decreaseQuantity => 'Reducir cantidad';

  @override
  String get increaseQuantity => 'Aumentar cantidad';

  @override
  String get addingToCart => 'Añadiendo...';

  @override
  String get loadingCart => 'Cargando el carrito...';

  @override
  String get retryLoadingCart => 'Volver a cargar el carrito';

  @override
  String get addToBag => 'Añadir al carrito';

  @override
  String get retryLoadingWishlist => 'Volver a cargar favoritos';

  @override
  String get removeFromWishlist => 'Quitar de favoritos';

  @override
  String get addToWishlist => 'Añadir a favoritos';

  @override
  String get allCategories => 'Todos';

  @override
  String get verifiedBrand => 'Marca verificada';

  @override
  String get latestProducts => 'Últimos productos';

  @override
  String get viewAll => 'Ver todos';

  @override
  String get accountDetails => 'Datos de la cuenta';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get genderLabel => 'Género';

  @override
  String get notSet => 'Sin indicar';

  @override
  String get female => 'Mujer';

  @override
  String get male => 'Hombre';

  @override
  String get otherGender => 'Otro';

  @override
  String get preferNotToSay => 'Prefiero no decirlo';

  @override
  String get addressesTitle => 'Direcciones';

  @override
  String get addNewAddress => 'Añadir una dirección';

  @override
  String get deleteAddress => 'Eliminar dirección';

  @override
  String get noSavedAddresses => 'Aún no tienes direcciones guardadas.';

  @override
  String get selectAddressTitle => 'Elige una dirección';

  @override
  String get selectAddressAction => 'Seleccionar dirección';

  @override
  String get noSavedShippingAddresses => 'Aún no tienes direcciones guardadas. Añade una en los ajustes del perfil.';

  @override
  String get yourFavorites => 'Tus favoritos';

  @override
  String get savedFinds => 'Productos guardados';

  @override
  String get yourCart => 'Tu carrito';

  @override
  String get settingsSection => 'Ajustes';

  @override
  String get savedAddresses => 'Direcciones guardadas';

  @override
  String get shortcuts => 'Accesos directos';

  @override
  String get storeHome => 'Inicio de la tienda';

  @override
  String get reviewCheckout => 'Revisar pedido';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get welcome => '¡Hola!';

  @override
  String welcomeByName(String firstName) {
    return '¡Hola, $firstName!';
  }

  @override
  String get genderUpdated => 'Se ha actualizado el género.';

  @override
  String get editGender => 'Editar género';

  @override
  String get addressSaved => 'Se ha guardado la dirección.';

  @override
  String get addAddress => 'Añadir dirección';

  @override
  String get editAddress => 'Editar dirección';

  @override
  String get addressName => 'Nombre';

  @override
  String get phoneNumber => 'Número de teléfono';

  @override
  String get street => 'Calle';

  @override
  String get postalCode => 'Código postal';

  @override
  String get apartment => 'Piso, puerta, etc.';

  @override
  String get city => 'Ciudad';

  @override
  String get addressState => 'Estado o provincia';

  @override
  String get country => 'País';

  @override
  String get countryCodeError => 'Introduce un código de país de dos letras.';

  @override
  String requiredAddressField(String field) {
    return 'Completa el campo «$field».';
  }

  @override
  String get profileUpdated => 'Se ha actualizado el perfil.';

  @override
  String get editFullName => 'Editar nombre completo';

  @override
  String get enterFullNameHint => 'Escribe tu nombre completo';

  @override
  String get myCart => 'Mi carrito';

  @override
  String get loadingCartSemantics => 'Cargando el carrito';

  @override
  String checkoutWithTotal(String total) {
    return 'Ir a pagar · $total';
  }

  @override
  String get cartEmpty => 'Tu carrito está vacío';

  @override
  String get cartEmptyDescription => 'Añade productos a tu carrito para empezar.';

  @override
  String get orderReview => 'Revisar pedido';

  @override
  String appliedCoupon(String code, int percentage) {
    return '$code: $percentage% de descuento en el producto aplicable';
  }

  @override
  String get preparingPayment => 'Preparando el pago...';

  @override
  String get finishingCheckout => 'Finalizando el pedido...';

  @override
  String get paidCartNotCleared => 'El pago se completó, pero no se pudo vaciar el carrito. Quita los productos comprados antes de volver a pagar.';

  @override
  String get invalidCouponCode => 'Este código de descuento no es válido.';

  @override
  String get couponProductMissing => 'Este cupón se aplica a un producto que no está en tu carrito.';

  @override
  String get couponProductRemoved => 'El producto del cupón ya no está en tu carrito.';

  @override
  String get missingShippingAddress => 'Añade una dirección de envío en los ajustes del perfil antes de pagar.';

  @override
  String get paymentCompletionFailed => 'No se pudo completar el pago. Inténtalo de nuevo.';

  @override
  String get checkoutUnknownError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get promoCodeHint => '¿Tienes un código de descuento? Escríbelo aquí';

  @override
  String get checkingCoupon => 'Comprobando...';

  @override
  String get applyCoupon => 'Aplicar';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get couponDiscount => 'Descuento del cupón';

  @override
  String get shipping => 'Envío';

  @override
  String get freeShipping => 'Gratis';

  @override
  String taxWithRate(int percentage) {
    return 'Impuesto ($percentage%)';
  }

  @override
  String get orderTotal => 'Total del pedido';

  @override
  String get payWithCard => 'Pagar con tarjeta';

  @override
  String get itemTotal => 'Total del producto';

  @override
  String unitPrice(String price) {
    return '$price por unidad';
  }

  @override
  String get removeFromCart => 'Quitar del carrito';

  @override
  String get paymentConfirmation => 'Confirmación de pago';

  @override
  String get paymentSuccessful => 'El pago se completó correctamente';

  @override
  String get thankYouForShopping => 'Gracias por comprar en Lenvilo.';

  @override
  String get continueShopping => 'Seguir comprando';

  @override
  String get orderSummary => 'Resumen del pedido';

  @override
  String couponWithCode(String code) {
    return 'Cupón ($code)';
  }

  @override
  String get tax => 'Impuesto';

  @override
  String get totalPaid => 'Total pagado';

  @override
  String get receiptDate => 'Fecha';

  @override
  String get shippingTo => 'Dirección de envío';

  @override
  String quantitySemantics(int quantity) {
    return 'Cantidad: $quantity';
  }

  @override
  String get shippingAddress => 'Dirección de envío';

  @override
  String get changeShippingAddressButton => 'Cambiar';

  @override
  String get changeShippingAddress => 'Cambiar dirección de envío';

  @override
  String get loadingAddresses => 'Cargando direcciones';

  @override
  String get noShippingAddress => 'Aún no tienes una dirección de envío. Añade una en los ajustes del perfil.';

  @override
  String get confirmEmailBeforeSignIn => 'Confirma tu correo electrónico antes de iniciar sesión.';

  @override
  String get accountDisabled => 'Esta cuenta está desactivada.';

  @override
  String get tooManySignInAttempts => 'Demasiados intentos. Vuelve a intentarlo más tarde.';

  @override
  String get signInNetworkError => 'Comprueba tu conexión a Internet.';

  @override
  String get signInProviderUnavailable => 'Este proveedor de inicio de sesión no está disponible en este momento.';

  @override
  String get signInFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get settingsSaveFailed => 'No se pudieron guardar los ajustes en este dispositivo. Inténtalo de nuevo.';

  @override
  String get settingsUpdateFailed => 'No se pudieron actualizar los ajustes. Inténtalo de nuevo.';

  @override
  String get bannerAccessDenied => 'No tienes permiso para ver estos banners.';

  @override
  String get bannerLoadFailed => 'No se pudieron cargar los banners. Inténtalo de nuevo.';

  @override
  String get categoryAccessDenied => 'No tienes permiso para ver estas categorías.';

  @override
  String get categoryLoadFailed => 'No se pudieron cargar las categorías. Inténtalo de nuevo.';

  @override
  String get productAccessDenied => 'No tienes permiso para ver estos productos.';

  @override
  String get productLoadFailed => 'No se pudieron cargar los productos. Inténtalo de nuevo.';

  @override
  String get wishlistAccessDenied => 'No tienes permiso para acceder a esta lista de favoritos.';

  @override
  String get wishlistLoadFailed => 'No se pudo cargar tu lista de favoritos. Inténtalo de nuevo.';

  @override
  String get wishlistUpdateFailed => 'No se pudo actualizar tu lista de favoritos. Inténtalo de nuevo.';

  @override
  String get addressLoadFailed => 'No se pudieron cargar tus direcciones. Inténtalo de nuevo.';

  @override
  String get addressSaveFailed => 'No se pudo guardar tu dirección. Inténtalo de nuevo.';

  @override
  String get addressDeleteFailed => 'No se pudo eliminar tu dirección. Inténtalo de nuevo.';

  @override
  String get addressNotFound => 'Esta dirección ya no existe.';

  @override
  String get addressAccessDenied => 'No tienes permiso para acceder a esta dirección.';

  @override
  String get profileLoadFailed => 'No se pudo cargar tu perfil. Inténtalo de nuevo.';

  @override
  String get profileSaveFailed => 'No se pudo guardar tu perfil. Inténtalo de nuevo.';

  @override
  String get profileAccessDenied => 'No tienes permiso para acceder a este perfil.';

  @override
  String get profileNotFound => 'No se encontró tu perfil.';

  @override
  String get invalidAddress => 'Revisa los campos obligatorios y el código de país de dos letras.';

  @override
  String get couponCheckFailed => 'No se pudo comprobar el cupón. Inténtalo de nuevo.';

  @override
  String get cartLoadFailed => 'No se pudo cargar tu carrito. Inténtalo de nuevo.';

  @override
  String get cartUpdateFailed => 'No se pudo actualizar tu carrito. Inténtalo de nuevo.';

  @override
  String get cartAccessDenied => 'No tienes permiso para acceder a este carrito.';

  @override
  String get cartChangedBeforePayment => 'Tu carrito o cupón ha cambiado. Actualiza el carrito y vuelve a aplicar el cupón.';

  @override
  String get paymentFailed => 'El pago falló. Inténtalo de nuevo.';

  @override
  String get paymentStartFailed => 'No se pudo iniciar el pago. Inténtalo de nuevo.';

  @override
  String get paymentStartTimedOut => 'El pago tardó demasiado en iniciarse. Inténtalo de nuevo.';

  @override
  String get paymentInvalidCoupon => 'Este cupón ya no es válido para tu carrito. Quítalo o aplica otro código.';

  @override
  String get paymentAmountOutOfRange => 'El total tras los descuentos debe estar entre 0,50 y 999.999,99 USD.';
}
