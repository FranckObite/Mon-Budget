/// Currencies offered to the user. One currency per account, never converted:
/// switching only changes how the amounts are written.
library;

class Currency {
  const Currency(this.code, this.symbol, this.decimals, this.nameFr, this.nameEn, {this.pivot = 1, this.prefixEn = false});

  /// ISO 4217 code, stored in Firestore (`settings.currency`).
  final String code;
  final String symbol;

  /// Digits after the decimal separator (0 for the CFA francs, 2 for the euro…).
  final int decimals;
  final String nameFr;
  final String nameEn;

  /// Everyday order of magnitude, worth about one euro rounded to a power of
  /// ten (1 000 for the CFA franc). Steps, suggestions and roundings scale on it.
  final int pivot;

  /// In English the symbol goes first ("$12.50"); French always writes it after.
  final bool prefixEn;

  String name(String lang) => lang == 'fr' ? nameFr : nameEn;

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

abstract final class Currencies {
  static const xof = Currency('XOF', 'FCFA', 0, 'Franc CFA d’Afrique de l’Ouest', 'West African CFA franc', pivot: 1000);
  static const xaf = Currency('XAF', 'FCFA', 0, 'Franc CFA d’Afrique centrale', 'Central African CFA franc', pivot: 1000);
  static const eur = Currency('EUR', '€', 2, 'Euro', 'Euro', prefixEn: true);
  static const usd = Currency('USD', r'$', 2, 'Dollar américain', 'US dollar', prefixEn: true);

  /// Most used first, then alphabetical by code.
  static const all = <Currency>[
    xof,
    xaf,
    eur,
    usd,
    Currency('GBP', '£', 2, 'Livre sterling', 'British pound', prefixEn: true),
    Currency('CAD', r'CA$', 2, 'Dollar canadien', 'Canadian dollar', prefixEn: true),
    Currency('CHF', 'CHF', 2, 'Franc suisse', 'Swiss franc'),
    Currency('MAD', 'DH', 2, 'Dirham marocain', 'Moroccan dirham', pivot: 10),
    Currency('DZD', 'DA', 2, 'Dinar algérien', 'Algerian dinar', pivot: 100),
    Currency('TND', 'DT', 3, 'Dinar tunisien', 'Tunisian dinar'),
    Currency('GNF', 'FG', 0, 'Franc guinéen', 'Guinean franc', pivot: 10000),
    Currency('CDF', 'FC', 2, 'Franc congolais', 'Congolese franc', pivot: 1000),
    Currency('NGN', '₦', 2, 'Naira nigérian', 'Nigerian naira', pivot: 1000, prefixEn: true),
    Currency('GHS', 'GH₵', 2, 'Cedi ghanéen', 'Ghanaian cedi', pivot: 10, prefixEn: true),
    Currency('AUD', r'A$', 2, 'Dollar australien', 'Australian dollar', prefixEn: true),
    Currency('BIF', 'FBu', 0, 'Franc burundais', 'Burundian franc', pivot: 1000),
    Currency('BRL', r'R$', 2, 'Réal brésilien', 'Brazilian real', pivot: 10, prefixEn: true),
    Currency('CNY', '¥', 2, 'Yuan chinois', 'Chinese yuan', pivot: 10, prefixEn: true),
    Currency('CVE', 'Esc', 2, 'Escudo cap-verdien', 'Cape Verdean escudo', pivot: 100),
    Currency('DJF', 'Fdj', 0, 'Franc djiboutien', 'Djiboutian franc', pivot: 100),
    Currency('EGP', 'E£', 2, 'Livre égyptienne', 'Egyptian pound', pivot: 10, prefixEn: true),
    Currency('GMD', 'D', 2, 'Dalasi gambien', 'Gambian dalasi', pivot: 10),
    Currency('HTG', 'G', 2, 'Gourde haïtienne', 'Haitian gourde', pivot: 100),
    Currency('INR', '₹', 2, 'Roupie indienne', 'Indian rupee', pivot: 100, prefixEn: true),
    Currency('JPY', '¥', 0, 'Yen japonais', 'Japanese yen', pivot: 100, prefixEn: true),
    Currency('KES', 'KSh', 2, 'Shilling kényan', 'Kenyan shilling', pivot: 100, prefixEn: true),
    Currency('KMF', 'FC', 0, 'Franc comorien', 'Comorian franc', pivot: 1000),
    Currency('LRD', r'L$', 2, 'Dollar libérien', 'Liberian dollar', pivot: 100, prefixEn: true),
    Currency('MGA', 'Ar', 0, 'Ariary malgache', 'Malagasy ariary', pivot: 1000),
    Currency('MRU', 'UM', 2, 'Ouguiya mauritanien', 'Mauritanian ouguiya', pivot: 10),
    Currency('MUR', 'Rs', 2, 'Roupie mauricienne', 'Mauritian rupee', pivot: 10),
    Currency('MXN', r'MX$', 2, 'Peso mexicain', 'Mexican peso', pivot: 10, prefixEn: true),
    Currency('RWF', 'FRw', 0, 'Franc rwandais', 'Rwandan franc', pivot: 1000),
    Currency('SLE', 'Le', 2, 'Leone sierra-léonais', 'Sierra Leonean leone', pivot: 10),
    Currency('XPF', 'F CFP', 0, 'Franc Pacifique', 'CFP franc', pivot: 100),
    Currency('ZAR', 'R', 2, 'Rand sud-africain', 'South African rand', pivot: 10, prefixEn: true),
  ];

  static Currency? byCode(String? code) {
    for (final c in all) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// Currency most likely used in [countryCode] (ISO 3166), or null if unknown.
  static Currency? forCountry(String? countryCode) => byCode(_byCountry[countryCode?.toUpperCase()]);

  static const _byCountry = <String, String>{
    // UEMOA and CEMAC
    'BJ': 'XOF', 'BF': 'XOF', 'CI': 'XOF', 'GW': 'XOF', 'ML': 'XOF', 'NE': 'XOF', 'SN': 'XOF', 'TG': 'XOF',
    'CM': 'XAF', 'CF': 'XAF', 'TD': 'XAF', 'CG': 'XAF', 'GQ': 'XAF', 'GA': 'XAF',
    // Euro area
    'AT': 'EUR', 'BE': 'EUR', 'HR': 'EUR', 'CY': 'EUR', 'EE': 'EUR', 'FI': 'EUR', 'FR': 'EUR', 'DE': 'EUR', 'GR': 'EUR', 'IE': 'EUR', 'IT': 'EUR',
    'LV': 'EUR', 'LT': 'EUR', 'LU': 'EUR', 'MT': 'EUR', 'NL': 'EUR', 'PT': 'EUR', 'SK': 'EUR', 'SI': 'EUR', 'ES': 'EUR', 'MC': 'EUR',
    'GP': 'EUR', 'MQ': 'EUR', 'GF': 'EUR', 'RE': 'EUR', 'YT': 'EUR', 'PM': 'EUR',
    // Others
    'US': 'USD', 'GB': 'GBP', 'CA': 'CAD', 'CH': 'CHF', 'MA': 'MAD', 'DZ': 'DZD', 'TN': 'TND', 'GN': 'GNF', 'CD': 'CDF', 'NG': 'NGN', 'GH': 'GHS',
    'AU': 'AUD', 'BI': 'BIF', 'BR': 'BRL', 'CN': 'CNY', 'CV': 'CVE', 'DJ': 'DJF', 'EG': 'EGP', 'GM': 'GMD', 'HT': 'HTG', 'IN': 'INR', 'JP': 'JPY',
    'KE': 'KES', 'KM': 'KMF', 'LR': 'LRD', 'MG': 'MGA', 'MR': 'MRU', 'MU': 'MUR', 'MX': 'MXN', 'RW': 'RWF', 'SL': 'SLE', 'NC': 'XPF', 'PF': 'XPF',
    'ZA': 'ZAR', 'EC': 'USD', 'SV': 'USD', 'PA': 'USD', 'ZW': 'USD', 'TL': 'USD',
  };
}
