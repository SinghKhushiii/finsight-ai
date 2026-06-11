class ApiConstants {
  static const defaultBaseUrl = String.fromEnvironment(
    'FINSIGHT_API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
}
