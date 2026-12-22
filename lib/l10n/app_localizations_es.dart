// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navStats => 'Resumen';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get clear => 'Borrar';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get save => 'Guardar';

  @override
  String get add => 'Añadir';

  @override
  String get all => 'Todas';

  @override
  String genericError(String error) {
    return 'Se ha producido un error: $error';
  }

  @override
  String get importTitle => 'Buscar en extracto';

  @override
  String get searchSubscriptions => 'Buscar suscripciones';

  @override
  String get noSubscriptions => 'Aún no hay suscripciones';

  @override
  String get noSubscriptionsHint =>
      'Añade la primera con el botón de abajo a la derecha.';

  @override
  String get quickAddTemplate => 'Añadir desde plantilla';

  @override
  String get bulkAddStatement => 'Añadir varias desde un extracto PDF';

  @override
  String get noResults => 'No se han encontrado resultados';

  @override
  String get addSubscription => 'Añadir suscripción';

  @override
  String pausedCount(int count) {
    return 'En pausa ($count)';
  }

  @override
  String get groupThisWeek => 'Esta semana';

  @override
  String get groupThisMonth => 'Este mes';

  @override
  String get groupLater => 'Más adelante';

  @override
  String get monthlyTotal => 'Total mensual';

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suscripciones activas',
      one: '$count suscripción activa',
    );
    return '$_temp0';
  }

  @override
  String inTrialCount(int count) {
    return '$count en prueba';
  }

  @override
  String variableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count variables',
      one: '$count variable',
    );
    return '$_temp0';
  }

  @override
  String nextPayment(String when) {
    return 'Próximo: $when';
  }

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count días',
      one: 'Falta $count día',
    );
    return '$_temp0';
  }

  @override
  String get trialEndsToday => 'La prueba termina hoy';

  @override
  String get trialEndsTomorrow => 'La prueba termina mañana';

  @override
  String trialEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La prueba termina en $count días',
      one: 'La prueba termina en $count día',
    );
    return '$_temp0';
  }

  @override
  String get variableAmount => 'Importe variable';

  @override
  String get paused => 'En pausa';

  @override
  String get priceIncreased => 'Ha subido';

  @override
  String get priceDecreased => 'Ha bajado';

  @override
  String get deleteTitle => '¿Eliminar la suscripción?';

  @override
  String deleteBody(String name) {
    return '«$name» se eliminará de forma permanente.';
  }

  @override
  String get periodWeekly => 'Semanal';

  @override
  String get periodMonthly => 'Mensual';

  @override
  String get periodYearly => 'Anual';

  @override
  String get catEntertainment => 'Ocio';

  @override
  String get catMusic => 'Música';

  @override
  String get catSoftware => 'Software';

  @override
  String get catBills => 'Facturas';

  @override
  String get catEducation => 'Educación';

  @override
  String get catOther => 'Otros';

  @override
  String get editSubscription => 'Editar suscripción';

  @override
  String get newSubscription => 'Nueva suscripción';

  @override
  String get changeImage => 'Cambiar imagen';

  @override
  String get scanning => 'Escaneando';

  @override
  String get scanBill => 'Escanear factura';

  @override
  String get pickTemplate => 'Elegir plantilla';

  @override
  String get sectionSubscription => 'Suscripción';

  @override
  String get sectionPayment => 'Pago';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldNameHint => 'Netflix, Spotify, alquiler...';

  @override
  String get fieldNameRequired => 'Introduce un nombre';

  @override
  String get fieldWebsite => 'Sitio web';

  @override
  String get fieldWebsiteHint => 'ejemplo.com';

  @override
  String get fieldWebsiteHelper =>
      'El logotipo se busca en este sitio (opcional)';

  @override
  String get fieldVariable => 'El importe cambia cada mes';

  @override
  String get fieldAmount => 'Importe';

  @override
  String get fieldAmountInvalid => 'Introduce un importe válido';

  @override
  String get fieldCurrency => 'Moneda';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldStartDate => 'Fecha de inicio';

  @override
  String get fieldTrialEnd => 'Fin de la prueba (opcional)';

  @override
  String get noTrial => 'Sin prueba';

  @override
  String get removeTrial => 'Quitar prueba';

  @override
  String get tracking => 'En seguimiento';

  @override
  String get trackingOn =>
      'Incluida en el total, el calendario y las notificaciones';

  @override
  String get trackingOff =>
      'En pausa: fuera del total, el calendario y las notificaciones';

  @override
  String get priceHistory => 'Historial de precios';

  @override
  String get logoConsentTitle => '¿Buscar el logotipo?';

  @override
  String get logoConsentBody =>
      '¿Buscar en internet los logotipos de los servicios que no están en la lista?';

  @override
  String get pickFromGallery => 'Elegir de la galería';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get removePhotoHint => 'Se mostrará el logotipo o la inicial';

  @override
  String get camera => 'Cámara';

  @override
  String get gallery => 'Galería';

  @override
  String get scanNothing => 'No se han encontrado datos en la factura';

  @override
  String get scanCheck => 'Revisa los datos';

  @override
  String get saveFailed => 'No se ha podido guardar. Inténtalo de nuevo.';

  @override
  String get deleteFailed => 'No se ha podido eliminar. Inténtalo de nuevo.';

  @override
  String get searchTemplates => 'Buscar servicio (Netflix, Spotify...)';

  @override
  String get noTemplates => 'No hay plantillas que coincidan';

  @override
  String get country => 'País';

  @override
  String get allCountries => 'Todos los países';

  @override
  String get countryTr => 'Turquía';

  @override
  String get countryUs => 'Estados Unidos';

  @override
  String get countryUk => 'Reino Unido';

  @override
  String get countryDe => 'Alemania';

  @override
  String get countryEs => 'España';

  @override
  String get countryFr => 'Francia';

  @override
  String get billElectricity => 'Factura de la luz';

  @override
  String get billGas => 'Factura del gas';

  @override
  String get billWater => 'Factura del agua';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get noPayments => 'Sin pagos';

  @override
  String get noPaymentsOnDay => 'No hay pagos este día';

  @override
  String get statsEmpty => 'Añade una suscripción para ver el resumen';

  @override
  String get monthlySpending => 'Gasto mensual';

  @override
  String yearlyAmount(String amount) {
    return '$amount al año';
  }

  @override
  String get statsAllInTrial =>
      'Las suscripciones en esta moneda están en prueba. Los pagos aparecerán aquí cuando termine.';

  @override
  String get statsByCategory => 'Gasto mensual por categoría';

  @override
  String get statsFootnote =>
      'Las suscripciones semanales y anuales se convierten a su importe mensual. Un año equivale a 52 semanas.';

  @override
  String get statsPriceChanges => 'Cambios de precio en los últimos 12 meses';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsReminder => 'Momento del recordatorio';

  @override
  String get settingsReminderHint =>
      'Con cuánta antelación al día de pago avisarte, a las 9:00.';

  @override
  String get sameDay => 'Mismo día';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonthlySummary => 'Resumen mensual';

  @override
  String get settingsMonthlySummaryHint =>
      'Recibe el resumen de pagos del mes el día 1 a las 9:00';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get settingsLogos => 'Logotipos';

  @override
  String get settingsLogoLookup => 'Buscar logotipos en internet';

  @override
  String get settingsLogoLookupHint =>
      'Se descargan los logotipos de los servicios que no están en la lista';

  @override
  String get settingsSecurity => 'Seguridad';

  @override
  String get settingsBiometric => 'Bloqueo biométrico';

  @override
  String get settingsBiometricHint =>
      'Protege la app con huella, rostro o bloqueo de pantalla';

  @override
  String get settingsDeveloper => 'Desarrollador';

  @override
  String get sendTestNotification => 'Enviar notificación de prueba';

  @override
  String get biometricUnavailable =>
      'Este dispositivo no tiene bloqueo biométrico ni de pantalla.';

  @override
  String get biometricNotSetUp =>
      'Tu teléfono no tiene huella, rostro ni bloqueo de pantalla configurados. Añádelos primero en los ajustes del teléfono.';

  @override
  String get biometricLockedOut =>
      'Demasiados intentos fallidos. Espera un momento e inténtalo de nuevo.';

  @override
  String get biometricFailed =>
      'No se ha podido verificar. Inténtalo de nuevo.';

  @override
  String get biometricEnableReason =>
      'Verifica tu identidad para activar el bloqueo biométrico';

  @override
  String get biometricDisableReason =>
      'Verifica tu identidad para desactivar el bloqueo biométrico';

  @override
  String get unlockReason => 'Verifica tu identidad para desbloquear WhenApp';

  @override
  String get lockedTitle => 'WhenApp está bloqueada';

  @override
  String get lockedBody =>
      'Usa tu huella, rostro o bloqueo de pantalla para continuar.';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get pickAnotherPdf => 'Elegir otro PDF';

  @override
  String get readingStatement => 'Leyendo el extracto...';

  @override
  String foundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suscripciones encontradas',
      one: '$count suscripción encontrada',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get alreadyAdded => 'Ya añadida';

  @override
  String get addSelected => 'Añadir seleccionadas';

  @override
  String get importHeading =>
      'Encuentra suscripciones en el extracto de tu tarjeta';

  @override
  String get importBody =>
      'Elige el PDF de tu extracto. Se lee solo en tu dispositivo; no se guarda ni se envía a internet. Funciona mejor con extractos de bancos turcos.';

  @override
  String get pickPdf => 'Elegir extracto PDF';

  @override
  String get importEmptyTitle =>
      'No se ha encontrado ninguna suscripción conocida en el extracto';

  @override
  String get importEmptyBody =>
      'Si el PDF es solo una imagen escaneada, puede que no se lea el texto. Prueba con el PDF digital de tu banco.';

  @override
  String get pdfUnreadable =>
      'No se ha podido leer el PDF. Prueba con otro archivo.';

  @override
  String get pdfLocked => 'El PDF está protegido con contraseña';

  @override
  String get pdfWrongPassword => 'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get pdfEnterPassword =>
      'Introduce la contraseña del PDF para abrir el extracto.';

  @override
  String get pdfPassword => 'Contraseña del PDF';

  @override
  String get open => 'Abrir';

  @override
  String notifTitle(String label, String name) {
    return '$label: $name';
  }

  @override
  String get notifDueToday => 'Pago hoy';

  @override
  String get notifDueTomorrow => 'Pago mañana';

  @override
  String notifDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pago en $count días',
      one: 'Pago en $count día',
    );
    return '$_temp0';
  }

  @override
  String get notifBillDay => 'Día de factura';

  @override
  String notifTrialBody(String amount) {
    return 'Si no cancelas, empezarás a pagar $amount.';
  }

  @override
  String get notifTrialBodyVariable => 'Si no cancelas, empezarás a pagar.';

  @override
  String notifMonthTitle(String month) {
    return 'Resumen: $month';
  }

  @override
  String notifMonthVariable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Este mes hay $count facturas variables.',
      one: 'Este mes hay $count factura variable.',
    );
    return '$_temp0';
  }

  @override
  String notifMonthFixed(int count, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagos este mes: $amounts',
      one: '$count pago este mes: $amounts',
    );
    return '$_temp0';
  }

  @override
  String notifMonthExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count facturas variables',
      one: '+$count factura variable',
    );
    return '$_temp0';
  }

  @override
  String notifMonthDiff(String amount) {
    return '$amount respecto al mes pasado';
  }

  @override
  String get notifChannel => 'Recordatorios de pago';

  @override
  String get notifChannelHint =>
      'Recordatorios de los próximos pagos de suscripciones';

  @override
  String get settingsData => 'Datos';

  @override
  String get backupAction => 'Hacer copia';

  @override
  String get backupHint =>
      'Guarda suscripciones, historial de precios e imágenes en un archivo. El archivo no se cifra.';

  @override
  String get backupSaved => 'Copia guardada';

  @override
  String get backupFailed =>
      'No se ha podido guardar el archivo. Inténtalo de nuevo.';

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoreHint => 'Elige una copia que hayas guardado antes';

  @override
  String get restoreTitle => '¿Restaurar esta copia?';

  @override
  String restoreFound(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La copia del $date contiene $count suscripciones.',
      one: 'La copia del $date contiene $count suscripción.',
    );
    return '$_temp0';
  }

  @override
  String restoreReplaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tus $count suscripciones actuales se eliminarán de forma permanente y se sustituirán.',
      one:
          'Tu suscripción actual ($count) se eliminará de forma permanente y se sustituirá.',
    );
    return '$_temp0';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suscripciones restauradas',
      one: '$count suscripción restaurada',
    );
    return '$_temp0';
  }

  @override
  String get restoreInvalid =>
      'Este archivo no es una copia válida de WhenApp.';

  @override
  String get restoreNewer =>
      'Esta copia se hizo con una versión más reciente. Actualiza la app primero.';

  @override
  String get restoreFailed =>
      'No se ha podido restaurar. Tus suscripciones actuales no han cambiado.';

  @override
  String get csvAction => 'Exportar para Excel';

  @override
  String get csvHint => 'Guarda la lista de suscripciones en CSV';

  @override
  String get csvSaved => 'Lista guardada';

  @override
  String get csvPeriod => 'Periodo';

  @override
  String get csvTrialEnd => 'Fin de la prueba';

  @override
  String get csvStatus => 'Estado';

  @override
  String get csvActive => 'Activa';

  @override
  String get totalCurrency => 'Moneda de los totales';

  @override
  String get totalCurrencySeparate => 'Mostrar por separado';

  @override
  String get totalCurrencyHint =>
      'Si eliges una moneda, se obtienen los tipos de cambio de internet. Tus suscripciones no se envían.';

  @override
  String rateNote(String date) {
    return 'Convertido con el tipo del $date';
  }

  @override
  String get rateFailed =>
      'No se han podido obtener los tipos; los importes se muestran por separado';
}
