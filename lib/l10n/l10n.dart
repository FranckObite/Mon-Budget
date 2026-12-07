import 'package:flutter/widgets.dart';

import '../app/format.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Languages offered in the profile; the device language is used when it is
/// one of them, English otherwise.
const appLanguages = ['fr', 'en'];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Strings built outside the widget tree (data layer), in the app language.
AppLocalizations get tr => lookupAppLocalizations(Locale(AppFormat.lang));
