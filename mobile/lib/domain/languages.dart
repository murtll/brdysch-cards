class DeckLanguageOption {
  const DeckLanguageOption(this.code, this.name, this.shortCode);

  final String code;
  final String name;
  final String shortCode;
}

const List<DeckLanguageOption> kDeckLanguages = [
  DeckLanguageOption('en-US', 'English (US)', 'EN'),
  DeckLanguageOption('en-GB', 'English (UK)', 'EN'),
  DeckLanguageOption('de-DE', 'Deutsch (German)', 'DE'),
  DeckLanguageOption('fr-FR', 'Français (French)', 'FR'),
  DeckLanguageOption('es-ES', 'Español (Spanish)', 'ES'),
  DeckLanguageOption('it-IT', 'Italiano (Italian)', 'IT'),
  DeckLanguageOption('pt-PT', 'Português (Portuguese)', 'PT'),
  DeckLanguageOption('ru-RU', 'Русский (Russian)', 'RU'),
  DeckLanguageOption('uk-UA', 'Українська (Ukrainian)', 'UK'),
  DeckLanguageOption('pl-PL', 'Polski (Polish)', 'PL'),
  DeckLanguageOption('ja-JP', '日本語 (Japanese)', 'JA'),
  DeckLanguageOption('ko-KR', '한국어 (Korean)', 'KO'),
  DeckLanguageOption('zh-CN', '中文 (Chinese)', 'ZH'),
];

DeckLanguageOption findDeckLanguage(String code) {
  for (final opt in kDeckLanguages) {
    if (opt.code == code) return opt;
  }
  return kDeckLanguages.first;
}
