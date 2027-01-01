/// The land the companion's little world shows.
enum SceneKind {
  hills,
  rice,
  beach,
  mountains,
  city;

  /// The land that feels like home where the phone is used: by its region
  /// ([countryCode], like `VN`) and, failing that, by [languageCode].
  static SceneKind forRegion(String? countryCode, String languageCode) =>
      switch (countryCode?.toUpperCase()) {
        'VN' || 'LA' || 'KH' || 'MM' || 'CN' || 'TW' => rice,
        'TH' ||
        'ID' ||
        'PH' ||
        'MY' ||
        'ES' ||
        'PT' ||
        'IT' ||
        'GR' ||
        'BR' ||
        'MX' ||
        'AU' ||
        'NZ' => beach,
        'DE' ||
        'AT' ||
        'CH' ||
        'NO' ||
        'SE' ||
        'FI' ||
        'CA' ||
        'JP' ||
        'KR' ||
        'NP' => mountains,
        'SG' || 'HK' || 'AE' || 'QA' => city,
        'US' || 'GB' || 'IE' || 'FR' || 'NL' || 'BE' => hills,
        _ => switch (languageCode.split(RegExp('[_-]')).first) {
          'vi' => rice,
          'es' => beach,
          'de' => mountains,
          _ => hills,
        },
      };

  /// The kind saved as [name], or null when there is no such one.
  static SceneKind? byName(String? name) => values.asNameMap()[name];
}
