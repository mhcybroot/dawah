import 'dart:html' as html;

/// Keeps the document head honest for screen readers, search and
/// sharing: html lang and dir follow the reader language (Urdu is
/// right to left), and title plus description follow the page.
void updatePageMeta({required String lang, required bool rtl, String? title, String? description}) {
  final root = html.document.documentElement;
  root?.setAttribute('lang', lang);
  root?.setAttribute('dir', rtl ? 'rtl' : 'ltr');
  if (title != null && title.isNotEmpty) html.document.title = title;
  if (description != null && description.isNotEmpty) {
    for (final selector in ['meta[name="description"]', 'meta[property="og:description"]', 'meta[name="twitter:description"]']) {
      html.document.querySelector(selector)?.setAttribute('content', description);
    }
  }
  final ogLocale = switch (lang) {
    'bn' => 'bn_BD',
    'ur' => 'ur_PK',
    'hi' => 'hi_IN',
    'es' => 'es_ES',
    _ => 'en_US',
  };
  var og = html.document.querySelector('meta[property="og:locale"]');
  if (og == null) {
    og = html.MetaElement()..setAttribute('property', 'og:locale');
    html.document.head?.append(og);
  }
  og.setAttribute('content', ogLocale);
}
