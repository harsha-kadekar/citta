// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionSkip => 'Omitir';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionAdd => 'Agregar';

  @override
  String get actionBegin => 'Comenzar';

  @override
  String get navDhyana => 'Dhyana';

  @override
  String get navHistory => 'Historial';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navSettings => 'Configuración';

  @override
  String get splashGreeting => 'Namaskara';

  @override
  String splashGreetingWithName(String name) {
    return 'Namaskara, $name';
  }

  @override
  String get splashTapToBegin => 'Toca para comenzar';

  @override
  String get welcomeTitle => 'Bienvenido a Citta';

  @override
  String get welcomeNameHint => 'Ingresa tu nombre';

  @override
  String get firstTimeSetupSubtitle =>
      'Configuremos algunas cosas antes de empezar.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'Elige tu tema';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'El cifrado ya está activado para tus reflexiones.';

  @override
  String get firstTimeSetupContinueButton => 'Comenzar';

  @override
  String get homeBegin => 'Comenzar';

  @override
  String get homeCountdown => 'Cuenta regresiva';

  @override
  String get homeStopwatch => 'Cronómetro';

  @override
  String get homeMin => 'min';

  @override
  String get historyTitle => 'Historial';

  @override
  String historySelected(int count) {
    return 'Seleccionadas: $count';
  }

  @override
  String get historyDeleteTitle => 'Eliminar sesiones';

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count sesiones? Esta acción no se puede deshacer.',
      one: '¿Eliminar $count sesión? Esta acción no se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get historyFilterAll => 'Todo';

  @override
  String get historyEmpty => 'Aún no hay sesiones';

  @override
  String get historyEmptyHint =>
      'Completa tu primera sesión de dhyana\npara verla aquí';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get statsToggleCalendar => 'Alternar calendario';

  @override
  String get statsCurrentStreak => 'Racha actual';

  @override
  String get statsLongestStreak => 'Racha más larga';

  @override
  String get statsTotalSessions => 'Sesiones totales';

  @override
  String get statsAverage => 'Promedio';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsProfile => 'Perfil';

  @override
  String get settingsName => 'Nombre';

  @override
  String get settingsNameNotSet => 'No establecido';

  @override
  String get settingsEditName => 'Editar nombre';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsColorPalette => 'Paleta de colores';

  @override
  String get paletteSage => 'Salvia';

  @override
  String get paletteOcean => 'Océano';

  @override
  String get paletteLavender => 'Lavanda';

  @override
  String get paletteClay => 'Arcilla';

  @override
  String get paletteSlate => 'Pizarra';

  @override
  String get paletteAmber => 'Ámbar';

  @override
  String get paletteForest => 'Bosque';

  @override
  String get paletteHoysala => 'Hoysala';

  @override
  String get paletteRangoli => 'Rangoli';

  @override
  String get paletteIlkal => 'Ilkal';

  @override
  String get settingsLanguageSystem => 'Predeterminado del sistema';

  @override
  String get settingsTimer => 'Temporizador';

  @override
  String get settingsDefaultMode => 'Modo predeterminado';

  @override
  String get settingsDefaultDuration => 'Duración predeterminada';

  @override
  String settingsDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String get settingsCountdown => 'Cuenta regresiva';

  @override
  String get settingsCountdownDesc =>
      'Establece una duración y el temporizador hace la cuenta regresiva';

  @override
  String get settingsStopwatch => 'Cronómetro';

  @override
  String get settingsStopwatchDesc => 'Sin límite, detenlo manualmente';

  @override
  String get settingsBellSounds => 'Sonidos de campana';

  @override
  String get settingsStartBell => 'Campana de inicio';

  @override
  String get settingsEndBell => 'Campana final';

  @override
  String get settingsIntervalBell => 'Campana de intervalo';

  @override
  String get settingsBellNone => 'Ninguna';

  @override
  String get settingsBellCustomFile => 'Archivo personalizado';

  @override
  String get settingsAudioFileMissing => 'Falta el archivo';

  @override
  String get bellSoundBellMeditation => 'Campana de meditación';

  @override
  String get bellSoundBrightTibetanBell => 'Campana tibetana brillante';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'Cuenco tibetano plano';

  @override
  String get bellSoundIndianTempleBell => 'Campana de templo india';

  @override
  String get bellSoundSingingBell => 'Campana cantora';

  @override
  String get bellSoundTempleBells => 'Campanas de templo';

  @override
  String get bellSoundWindChime => 'Carillón de viento';

  @override
  String get bellSoundShivaBells => 'Campanas de Shiva';

  @override
  String get bellSoundHinduTempleBells => 'Campanas de templo hindú';

  @override
  String get bellSoundGhanta => 'Ghanta (campana de puja)';

  @override
  String get bellSoundBrassBell => 'Campana de latón';

  @override
  String get settingsPickFromDevice => 'Elegir del dispositivo...';

  @override
  String get settingsEnableInterval => 'Activar campana de intervalo';

  @override
  String settingsIntervalEvery(int count) {
    return 'Cada $count min';
  }

  @override
  String get settingsOff => 'Apagado';

  @override
  String get settingsIntervalDuration => 'Duración del intervalo';

  @override
  String get settingsIntervalSound => 'Sonido del intervalo';

  @override
  String get settingsBgMusic => 'Música de fondo';

  @override
  String get settingsMusicFile => 'Archivo de música';

  @override
  String get settingsMusicSelected => 'Seleccionado';

  @override
  String get settingsMusicNone => 'Ninguno';

  @override
  String get settingsRemoveMusic => 'Quitar música de fondo';

  @override
  String get settingsTags => 'Etiquetas';

  @override
  String get settingsAddTag => '+ Agregar';

  @override
  String get settingsAddTagTitle => 'Agregar etiqueta';

  @override
  String get settingsAddTagHint => 'p. ej., concentrado';

  @override
  String get settingsQuotes => 'Citas';

  @override
  String get settingsAddCustomQuote => 'Agregar cita personalizada';

  @override
  String settingsUserQuotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count citas propias',
      one: '$count cita propia',
    );
    return '$_temp0';
  }

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsExport => 'Exportar datos';

  @override
  String get settingsExportDesc =>
      'Guarda o comparte tus sesiones y configuración como JSON';

  @override
  String get settingsImport => 'Importar datos';

  @override
  String get settingsImportDesc =>
      'Cargar desde un archivo de exportación JSON de Citta';

  @override
  String get settingsImportReplaceMsg =>
      '¿Reemplazar todos los datos existentes o fusionarlos con los datos actuales?';

  @override
  String get settingsMerge => 'Fusionar';

  @override
  String get settingsReplaceAll => 'Reemplazar todo';

  @override
  String get settingsImportSuccess => 'Datos importados correctamente';

  @override
  String get settingsImportError => 'Archivo no válido';

  @override
  String settingsExportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String get settingsExportChooseTitle => 'Exportar datos';

  @override
  String get settingsExportChooseMsg => '¿Exportar como JSON simple o cifrado?';

  @override
  String get settingsExportChoosePlain => 'JSON simple';

  @override
  String get settingsExportChooseEncrypted => 'Cifrado';

  @override
  String get settingsExportDestMsg =>
      '¿Guardar la exportación en un archivo de este dispositivo o compartirla con otra app?';

  @override
  String get settingsExportSaveToFile => 'Guardar en archivo';

  @override
  String get settingsExportShare => 'Compartir';

  @override
  String get settingsExportSaved => 'Exportación guardada';

  @override
  String get settingsImportEncryptedTitle => 'Exportación cifrada';

  @override
  String get settingsImportEncryptedSubtitle =>
      'Ingresa la contraseña o la clave de recuperación usada para cifrar esta exportación.';

  @override
  String get settingsImportEncryptedInputLabel =>
      'Contraseña o clave de recuperación';

  @override
  String get settingsImportEncryptedSubmitButton => 'Desbloquear';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'Ingresa la contraseña o la clave de recuperación';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'Contraseña o clave de recuperación incorrecta. Inténtalo de nuevo.';

  @override
  String get notesTitle => 'Notas de sesión';

  @override
  String get notesPrompt => '¿Cómo fue tu práctica?';

  @override
  String get notesHint => 'Escribe sobre tu experiencia...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 palabras';
  }

  @override
  String get notesTags => 'Etiquetas';

  @override
  String get notesDiscardMessage =>
      '¿Descartar tu nota y etiquetas? La sesión en sí sigue guardada.';

  @override
  String get notesDiscardConfirm => 'Descartar';

  @override
  String get notesKeepEditing => 'Seguir editando';

  @override
  String get sessionComplete => 'Sesión completa';

  @override
  String get sessionTitle => 'Sesión';

  @override
  String sessionDateAt(String date, String time) {
    return '$date a las $time';
  }

  @override
  String get sessionCountdown => 'Cuenta regresiva';

  @override
  String get sessionStopwatch => 'Cronómetro';

  @override
  String get sessionCompleted => 'Completado';

  @override
  String get sessionNotes => 'Notas';

  @override
  String get sessionNoNotes => 'Sin notas para esta sesión';

  @override
  String get addQuoteTitle => 'Agregar cita';

  @override
  String get addQuoteOriginalText => 'Texto original *';

  @override
  String get addQuoteOriginalHint =>
      'Escribe la cita en su escritura original...';

  @override
  String get addQuoteLanguage => 'Idioma';

  @override
  String get addQuoteTranslation => 'Traducción al inglés *';

  @override
  String get addQuoteTranslationHint => 'Escribe la traducción al inglés...';

  @override
  String get addQuoteSource => 'Fuente';

  @override
  String get addQuoteSourceHint => 'p. ej., Bhagavad Gita';

  @override
  String get addQuoteReference => 'Referencia';

  @override
  String get addQuoteReferenceHint => 'p. ej., Capítulo 2, Verso 47';

  @override
  String get addQuoteSave => 'Guardar cita';

  @override
  String get addQuoteAdded => 'Cita agregada';

  @override
  String get langEnglish => 'Inglés';

  @override
  String get langHindi => 'Hindi';

  @override
  String get langKannada => 'Canarés';

  @override
  String get langSanskrit => 'Sánscrito';

  @override
  String get langTelugu => 'Telugu';

  @override
  String get langTamil => 'Tamil';

  @override
  String get langMalayalam => 'Malayalam';

  @override
  String get langFrench => 'Francés';

  @override
  String get langGerman => 'Alemán';

  @override
  String get langJapanese => 'Japonés';

  @override
  String get langHebrew => 'Hebreo';

  @override
  String get langChinese => 'Chino';

  @override
  String get langMarathi => 'Marathi';

  @override
  String get langGujarati => 'Gujarati';

  @override
  String get langOdia => 'Odia';

  @override
  String get langBengali => 'Bengalí';

  @override
  String get langTulu => 'Tulu';

  @override
  String get langKonkani => 'Konkani';

  @override
  String get langUrdu => 'Urdu';

  @override
  String get langItalian => 'Italiano';

  @override
  String get langSpanish => 'Español';

  @override
  String get langArabic => 'Árabe';

  @override
  String get langRussian => 'Ruso';

  @override
  String get langPortuguese => 'Portugués';

  @override
  String get langMaithili => 'Maithili';

  @override
  String get langAssamese => 'Asamés';

  @override
  String get langPunjabi => 'Punjabi';

  @override
  String get langOther => 'Otro';

  @override
  String get preSessionSetup => 'Configurar sesión';

  @override
  String get timerPaused => 'EN PAUSA';

  @override
  String get encryptionToggleTitle => 'Cifrar mis reflexiones';

  @override
  String get encryptionToggleSubtitle =>
      'Protege tus sesiones en este dispositivo con una contraseña';

  @override
  String get encryptionPasswordLabel => 'Contraseña';

  @override
  String get encryptionConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get encryptionEnableButton => 'Activar cifrado';

  @override
  String get encryptionErrorEmpty => 'Ingresa una contraseña';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'La contraseña debe tener al menos $minLength caracteres';
  }

  @override
  String get encryptionErrorMismatch => 'Las contraseñas no coinciden';

  @override
  String get encryptionErrorGeneric =>
      'No se pudo activar el cifrado. Inténtalo de nuevo.';

  @override
  String get recoveryKeyScreenTitle => 'Guarda tu clave de recuperación';

  @override
  String get recoveryKeyWarning =>
      'Esta es la única forma de recuperar tus datos si olvidas tu contraseña. Si pierdes ambas, tus datos serán irrecuperables permanentemente.';

  @override
  String get recoveryKeyCopyButton => 'Copiar';

  @override
  String get recoveryKeyShareButton => 'Compartir';

  @override
  String get recoveryKeyAckLabel =>
      'He guardado mi clave de recuperación en un lugar seguro';

  @override
  String get recoveryKeyContinueButton => 'Continuar';

  @override
  String get recoveryKeyErrorGeneric =>
      'No se pudo generar una clave de recuperación. Inténtalo de nuevo.';

  @override
  String get unlockTitle => 'Desbloquear Citta';

  @override
  String get unlockSubtitle =>
      'Ingresa tu contraseña o clave de recuperación para acceder a tus reflexiones.';

  @override
  String get unlockInputLabel => 'Contraseña o clave de recuperación';

  @override
  String get unlockSubmitButton => 'Desbloquear';

  @override
  String get unlockErrorEmpty =>
      'Ingresa tu contraseña o clave de recuperación';

  @override
  String get unlockErrorGeneric =>
      'Contraseña o clave de recuperación incorrecta. Inténtalo de nuevo.';

  @override
  String get unlockErrorCorrupted =>
      'No se pudieron leer tus datos cifrados. Puede que estén dañados.';

  @override
  String get settingsEncryptionTitle => 'Cifrado';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'Tus sesiones están cifradas en este dispositivo';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'Protege tus sesiones con una contraseña';

  @override
  String get enableEncryptionScreenTitle => 'Activar cifrado';

  @override
  String get settingsEncryptionDisableConfirmTitle => '¿Desactivar el cifrado?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'Tus sesiones se guardarán nuevamente como texto sin formato en este dispositivo.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'Desactivar';

  @override
  String get settingsEncryptionDisableError =>
      'No se pudo desactivar el cifrado. Inténtalo de nuevo.';

  @override
  String get settingsChangePasswordTitle => 'Cambiar contraseña';

  @override
  String get settingsChangePasswordSubtitle =>
      'Actualiza la contraseña que protege tus sesiones';

  @override
  String get changePasswordScreenTitle => 'Cambiar contraseña';

  @override
  String get changePasswordCurrentLabel => 'Contraseña actual';

  @override
  String get changePasswordNewLabel => 'Nueva contraseña';

  @override
  String get changePasswordConfirmLabel => 'Confirmar nueva contraseña';

  @override
  String get changePasswordSubmitButton => 'Cambiar contraseña';

  @override
  String get changePasswordErrorEmpty =>
      'Ingresa tu contraseña actual y la nueva';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'La nueva contraseña debe tener al menos $minLength caracteres';
  }

  @override
  String get changePasswordErrorMismatch =>
      'Las nuevas contraseñas no coinciden';

  @override
  String get changePasswordErrorWrongCurrent =>
      'La contraseña actual es incorrecta';

  @override
  String get changePasswordErrorGeneric =>
      'No se pudo cambiar la contraseña. Inténtalo de nuevo.';

  @override
  String get changePasswordSuccess => 'Contraseña cambiada correctamente';
}
