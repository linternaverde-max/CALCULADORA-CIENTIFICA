class AppConfig {
  /// URL para la Política de Privacidad de la aplicación.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://solutionsfactorystudio.com/privacidad',
  );

  /// URL para los Términos y Condiciones de la aplicación.
  static const String termsAndConditionsUrl = String.fromEnvironment(
    'TERMS_AND_CONDITIONS_URL',
    defaultValue: 'https://solutionsfactorystudio.com/terminos',
  );

  /// Si el sonido de clic de las teclas está activo.
  static bool clickSoundEnabled = true;
}
