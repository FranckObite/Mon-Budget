import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon Budget'**
  String get appTitle;

  /// No description provided for @catAlim.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation'**
  String get catAlim;

  /// No description provided for @catAlimShort.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation'**
  String get catAlimShort;

  /// No description provided for @catTransport.
  ///
  /// In fr, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catLogement.
  ///
  /// In fr, this message translates to:
  /// **'Logement & factures'**
  String get catLogement;

  /// No description provided for @catLogementShort.
  ///
  /// In fr, this message translates to:
  /// **'Logement'**
  String get catLogementShort;

  /// No description provided for @catSante.
  ///
  /// In fr, this message translates to:
  /// **'Santé'**
  String get catSante;

  /// No description provided for @catComm.
  ///
  /// In fr, this message translates to:
  /// **'Communication & Internet'**
  String get catComm;

  /// No description provided for @catCommShort.
  ///
  /// In fr, this message translates to:
  /// **'Communic.'**
  String get catCommShort;

  /// No description provided for @catCommChart.
  ///
  /// In fr, this message translates to:
  /// **'Communication'**
  String get catCommChart;

  /// No description provided for @catLoisirs.
  ///
  /// In fr, this message translates to:
  /// **'Loisirs'**
  String get catLoisirs;

  /// No description provided for @catEpargne.
  ///
  /// In fr, this message translates to:
  /// **'Épargne'**
  String get catEpargne;

  /// No description provided for @catAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autres dépenses'**
  String get catAutre;

  /// No description provided for @catAutreShort.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get catAutreShort;

  /// No description provided for @catSalaire.
  ///
  /// In fr, this message translates to:
  /// **'Salaires'**
  String get catSalaire;

  /// No description provided for @catCommerce.
  ///
  /// In fr, this message translates to:
  /// **'Activités commerciales'**
  String get catCommerce;

  /// No description provided for @catCommerceShort.
  ///
  /// In fr, this message translates to:
  /// **'Activités commerciales'**
  String get catCommerceShort;

  /// No description provided for @catPresta.
  ///
  /// In fr, this message translates to:
  /// **'Prestations & services'**
  String get catPresta;

  /// No description provided for @catPrestaShort.
  ///
  /// In fr, this message translates to:
  /// **'Prestations'**
  String get catPrestaShort;

  /// No description provided for @catComplem.
  ///
  /// In fr, this message translates to:
  /// **'Revenus complémentaires'**
  String get catComplem;

  /// No description provided for @catComplemShort.
  ///
  /// In fr, this message translates to:
  /// **'Revenus complém.'**
  String get catComplemShort;

  /// No description provided for @catAutrerec.
  ///
  /// In fr, this message translates to:
  /// **'Autres recettes'**
  String get catAutrerec;

  /// No description provided for @iconCart.
  ///
  /// In fr, this message translates to:
  /// **'Courses'**
  String get iconCart;

  /// No description provided for @iconCar.
  ///
  /// In fr, this message translates to:
  /// **'Véhicule'**
  String get iconCar;

  /// No description provided for @iconFuel.
  ///
  /// In fr, this message translates to:
  /// **'Carburant'**
  String get iconFuel;

  /// No description provided for @iconHouse.
  ///
  /// In fr, this message translates to:
  /// **'Maison'**
  String get iconHouse;

  /// No description provided for @iconUsers.
  ///
  /// In fr, this message translates to:
  /// **'Famille, tontine'**
  String get iconUsers;

  /// No description provided for @iconSchool.
  ///
  /// In fr, this message translates to:
  /// **'École'**
  String get iconSchool;

  /// No description provided for @iconHeart.
  ///
  /// In fr, this message translates to:
  /// **'Santé'**
  String get iconHeart;

  /// No description provided for @iconGift.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau, fête'**
  String get iconGift;

  /// No description provided for @iconShirt.
  ///
  /// In fr, this message translates to:
  /// **'Vêtements'**
  String get iconShirt;

  /// No description provided for @iconWifi.
  ///
  /// In fr, this message translates to:
  /// **'Internet'**
  String get iconWifi;

  /// No description provided for @iconPlay.
  ///
  /// In fr, this message translates to:
  /// **'Loisirs'**
  String get iconPlay;

  /// No description provided for @iconLaptop.
  ///
  /// In fr, this message translates to:
  /// **'Matériel'**
  String get iconLaptop;

  /// No description provided for @iconBriefcase.
  ///
  /// In fr, this message translates to:
  /// **'Travail'**
  String get iconBriefcase;

  /// No description provided for @iconStore.
  ///
  /// In fr, this message translates to:
  /// **'Commerce'**
  String get iconStore;

  /// No description provided for @iconWrench.
  ///
  /// In fr, this message translates to:
  /// **'Réparations'**
  String get iconWrench;

  /// No description provided for @iconMoney.
  ///
  /// In fr, this message translates to:
  /// **'Argent'**
  String get iconMoney;

  /// No description provided for @iconCoins.
  ///
  /// In fr, this message translates to:
  /// **'Épargne'**
  String get iconCoins;

  /// No description provided for @iconShield.
  ///
  /// In fr, this message translates to:
  /// **'Assurance'**
  String get iconShield;

  /// No description provided for @colorTeal.
  ///
  /// In fr, this message translates to:
  /// **'Turquoise'**
  String get colorTeal;

  /// No description provided for @colorNavy.
  ///
  /// In fr, this message translates to:
  /// **'Bleu nuit'**
  String get colorNavy;

  /// No description provided for @colorBlue.
  ///
  /// In fr, this message translates to:
  /// **'Bleu'**
  String get colorBlue;

  /// No description provided for @colorViolet.
  ///
  /// In fr, this message translates to:
  /// **'Violet'**
  String get colorViolet;

  /// No description provided for @colorRose.
  ///
  /// In fr, this message translates to:
  /// **'Rose'**
  String get colorRose;

  /// No description provided for @colorAmber.
  ///
  /// In fr, this message translates to:
  /// **'Ambre'**
  String get colorAmber;

  /// No description provided for @colorGreen.
  ///
  /// In fr, this message translates to:
  /// **'Vert'**
  String get colorGreen;

  /// No description provided for @colorSlate.
  ///
  /// In fr, this message translates to:
  /// **'Gris'**
  String get colorSlate;

  /// No description provided for @tipLoisirs.
  ///
  /// In fr, this message translates to:
  /// **'Limitez les sorties à 2 par semaine pour tenir Loisirs dans son budget.'**
  String get tipLoisirs;

  /// No description provided for @tipAlim.
  ///
  /// In fr, this message translates to:
  /// **'Faites les courses en une fois au marché en début de semaine.'**
  String get tipAlim;

  /// No description provided for @tipTransport.
  ///
  /// In fr, this message translates to:
  /// **'Regroupez vos trajets ou privilégiez les transports partagés.'**
  String get tipTransport;

  /// No description provided for @tipComm.
  ///
  /// In fr, this message translates to:
  /// **'Comparez les forfaits : un forfait mensuel revient moins cher que les recharges.'**
  String get tipComm;

  /// No description provided for @tipSante.
  ///
  /// In fr, this message translates to:
  /// **'Prévoyez une petite réserve Santé pour les imprévus.'**
  String get tipSante;

  /// No description provided for @tipAutre.
  ///
  /// In fr, this message translates to:
  /// **'Classez ces dépenses dans une vraie catégorie pour mieux les suivre.'**
  String get tipAutre;

  /// No description provided for @errCategoryNameEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à la catégorie.'**
  String get errCategoryNameEmpty;

  /// No description provided for @errCategoryNameLong.
  ///
  /// In fr, this message translates to:
  /// **'Nom trop long : 24 caractères au maximum.'**
  String get errCategoryNameLong;

  /// No description provided for @errCategoryExists.
  ///
  /// In fr, this message translates to:
  /// **'Cette catégorie existe déjà.'**
  String get errCategoryExists;

  /// No description provided for @errCategoryLimit.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez atteint {max} catégories personnelles. Archivez-en une d’abord.'**
  String errCategoryLimit(int max);

  /// No description provided for @goalDepositLabel.
  ///
  /// In fr, this message translates to:
  /// **'Versement · {goal}'**
  String goalDepositLabel(String goal);

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// No description provided for @notifOverTitle.
  ///
  /// In fr, this message translates to:
  /// **'{name} : budget dépassé (100 %)'**
  String notifOverTitle(String name);

  /// No description provided for @notifOverBody.
  ///
  /// In fr, this message translates to:
  /// **'{spent} / {cap} · dépassement de {over}'**
  String notifOverBody(String spent, String cap, String over);

  /// No description provided for @notif90Title.
  ///
  /// In fr, this message translates to:
  /// **'{name} : 90 % atteint'**
  String notif90Title(String name);

  /// No description provided for @notif70Title.
  ///
  /// In fr, this message translates to:
  /// **'{name} : 70 % atteint'**
  String notif70Title(String name);

  /// No description provided for @notifLeftBody.
  ///
  /// In fr, this message translates to:
  /// **'Il reste {left} pour {days, plural, =1{1 jour} other{{days} jours}}'**
  String notifLeftBody(String left, int days);

  /// No description provided for @notifLeftPerDayBody.
  ///
  /// In fr, this message translates to:
  /// **'Il reste {left} pour {days, plural, =1{1 jour} other{{days} jours}}, soit {perDay}/jour'**
  String notifLeftPerDayBody(String left, int days, String perDay);

  /// No description provided for @notifReminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappel : vos opérations du jour'**
  String get notifReminderTitle;

  /// No description provided for @notifReminderBody.
  ///
  /// In fr, this message translates to:
  /// **'Avez-vous noté vos dépenses ? Cela prend 10 secondes.'**
  String get notifReminderBody;

  /// No description provided for @notifReportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre bilan {ofMonth} est prêt'**
  String notifReportTitle(String ofMonth);

  /// No description provided for @notifReportBody.
  ///
  /// In fr, this message translates to:
  /// **'Solde du mois {balance} · {respected} budgets sur {capped} respectés'**
  String notifReportBody(String balance, int respected, int capped);

  /// No description provided for @sliceOther.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get sliceOther;

  /// No description provided for @deltaVsPrevWeek.
  ///
  /// In fr, this message translates to:
  /// **'vs sem. préc.'**
  String get deltaVsPrevWeek;

  /// No description provided for @deltaVsDate.
  ///
  /// In fr, this message translates to:
  /// **'vs le {date}'**
  String deltaVsDate(String date);

  /// No description provided for @deltaVsYear.
  ///
  /// In fr, this message translates to:
  /// **'vs {year}'**
  String deltaVsYear(String year);

  /// No description provided for @overBy.
  ///
  /// In fr, this message translates to:
  /// **'Dépassé de {amount}'**
  String overBy(String amount);

  /// No description provided for @leftAmount.
  ///
  /// In fr, this message translates to:
  /// **'Reste {amount}'**
  String leftAmount(String amount);

  /// No description provided for @statsWeekCaption.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses du {from} au {to}'**
  String statsWeekCaption(String from, String to);

  /// No description provided for @statsWeekChart.
  ///
  /// In fr, this message translates to:
  /// **'Évolution quotidienne des dépenses'**
  String get statsWeekChart;

  /// No description provided for @statsWeekNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense cette semaine.'**
  String get statsWeekNone;

  /// No description provided for @statsWeekWeekend.
  ///
  /// In fr, this message translates to:
  /// **'Le week-end concentre {share} de vos dépenses de la semaine. '**
  String statsWeekWeekend(String share);

  /// No description provided for @statsTopItem.
  ///
  /// In fr, this message translates to:
  /// **'{name} est votre premier poste ({amount}).'**
  String statsTopItem(String name, String amount);

  /// No description provided for @statsMonthAllOk.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos budgets sont respectés à ce jour.'**
  String get statsMonthAllOk;

  /// No description provided for @statsMonthOver.
  ///
  /// In fr, this message translates to:
  /// **'{name} dépasse déjà son budget de {amount}.'**
  String statsMonthOver(String name, String amount);

  /// No description provided for @statsMonthTransportGood.
  ///
  /// In fr, this message translates to:
  /// **' Bonne nouvelle : {name} est {share} en dessous {ofMonth} à la même date.'**
  String statsMonthTransportGood(String name, String share, String ofMonth);

  /// No description provided for @statsMonthCaption.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses {ofMonth} (en cours)'**
  String statsMonthCaption(String ofMonth);

  /// No description provided for @statsMonthChart.
  ///
  /// In fr, this message translates to:
  /// **'Évolution mensuelle des dépenses'**
  String get statsMonthChart;

  /// No description provided for @statsOverIn.
  ///
  /// In fr, this message translates to:
  /// **'Dépassé en {months}'**
  String statsOverIn(String months);

  /// No description provided for @monthsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} mois'**
  String monthsCount(int count);

  /// No description provided for @statsYearNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense enregistrée cette année pour l’instant.'**
  String get statsYearNone;

  /// No description provided for @statsYearFirst.
  ///
  /// In fr, this message translates to:
  /// **'Premier mois de suivi : le bilan annuel s’enrichira à chaque mois clôturé.'**
  String get statsYearFirst;

  /// No description provided for @statsYearPeak.
  ///
  /// In fr, this message translates to:
  /// **'Votre mois le plus dépensier a été {month} ({amount}). Un objectif d’épargne dédié lisserait ce pic l’an prochain.'**
  String statsYearPeak(String month, String amount);

  /// No description provided for @statsYearCaption.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses {year} (à date)'**
  String statsYearCaption(String year);

  /// No description provided for @statsYearChart.
  ///
  /// In fr, this message translates to:
  /// **'Évolution par trimestre'**
  String get statsYearChart;

  /// No description provided for @quarterShort.
  ///
  /// In fr, this message translates to:
  /// **'T{n}'**
  String quarterShort(String n);

  /// No description provided for @csvTxHeader.
  ///
  /// In fr, this message translates to:
  /// **'date;heure;type;categorie;sous_categorie;libelle;montant_{code};note'**
  String csvTxHeader(String code);

  /// No description provided for @csvExpense.
  ///
  /// In fr, this message translates to:
  /// **'depense'**
  String get csvExpense;

  /// No description provided for @csvIncome.
  ///
  /// In fr, this message translates to:
  /// **'revenu'**
  String get csvIncome;

  /// No description provided for @csvBudgetHeader.
  ///
  /// In fr, this message translates to:
  /// **'categorie;prevu_{code};realise_{code};ecart_{code};taux'**
  String csvBudgetHeader(String code);

  /// No description provided for @csvTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get csvTotal;

  /// No description provided for @csvStatsHeader.
  ///
  /// In fr, this message translates to:
  /// **'indicateur;valeur'**
  String get csvStatsHeader;

  /// No description provided for @csvStatsIncome.
  ///
  /// In fr, this message translates to:
  /// **'revenus_{code}'**
  String csvStatsIncome(String code);

  /// No description provided for @csvStatsExpense.
  ///
  /// In fr, this message translates to:
  /// **'depenses_{code}'**
  String csvStatsExpense(String code);

  /// No description provided for @csvStatsBalance.
  ///
  /// In fr, this message translates to:
  /// **'solde_{code}'**
  String csvStatsBalance(String code);

  /// No description provided for @csvStatsConsumption.
  ///
  /// In fr, this message translates to:
  /// **'taux_consommation'**
  String get csvStatsConsumption;

  /// No description provided for @csvStatsShare.
  ///
  /// In fr, this message translates to:
  /// **'part_{name}'**
  String csvStatsShare(String name);

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @pendingSync.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchro'**
  String get pendingSync;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navBudgets.
  ///
  /// In fr, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navSavings.
  ///
  /// In fr, this message translates to:
  /// **'Épargne'**
  String get navSavings;

  /// No description provided for @navStats.
  ///
  /// In fr, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @addTransaction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une opération'**
  String get addTransaction;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @expense.
  ///
  /// In fr, this message translates to:
  /// **'Dépense'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In fr, this message translates to:
  /// **'Revenu'**
  String get income;

  /// No description provided for @catOpsNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération n’est classée dans cette catégorie pour le moment.'**
  String get catOpsNone;

  /// No description provided for @catOpsFollow.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Son opération, son budget et ses statistiques suivront automatiquement.} other{Ses {count} opérations, son budget et ses statistiques suivront automatiquement.}}'**
  String catOpsFollow(int count);

  /// No description provided for @catRenameTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renommer la catégorie ?'**
  String get catRenameTitle;

  /// No description provided for @catSaveChangesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications ?'**
  String get catSaveChangesTitle;

  /// No description provided for @catRenameOpen.
  ///
  /// In fr, this message translates to:
  /// **'« '**
  String get catRenameOpen;

  /// No description provided for @catRenameMiddle.
  ///
  /// In fr, this message translates to:
  /// **' » deviendra « '**
  String get catRenameMiddle;

  /// No description provided for @catRenameClose.
  ///
  /// In fr, this message translates to:
  /// **' ».\n\n'**
  String get catRenameClose;

  /// No description provided for @catNewLook.
  ///
  /// In fr, this message translates to:
  /// **'La nouvelle icône et la nouvelle couleur seront utilisées partout.\n\n'**
  String get catNewLook;

  /// No description provided for @rename.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get rename;

  /// No description provided for @catEditFailed.
  ///
  /// In fr, this message translates to:
  /// **'Modification impossible.'**
  String get catEditFailed;

  /// No description provided for @catNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle catégorie'**
  String get catNewTitle;

  /// No description provided for @catEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la catégorie'**
  String get catEditTitle;

  /// No description provided for @catNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la catégorie'**
  String get catNameLabel;

  /// No description provided for @catNameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Tontine, Scolarité, Famille'**
  String get catNameHint;

  /// No description provided for @catIconLabel.
  ///
  /// In fr, this message translates to:
  /// **'Icône'**
  String get catIconLabel;

  /// No description provided for @catColorLabel.
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get catColorLabel;

  /// No description provided for @catPreview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu · {type}'**
  String catPreview(String type);

  /// No description provided for @catCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer la catégorie'**
  String get catCreate;

  /// No description provided for @homeIncome.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get homeIncome;

  /// No description provided for @homeExpenses.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses'**
  String get homeExpenses;

  /// No description provided for @addIncomeHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un revenu'**
  String get addIncomeHint;

  /// No description provided for @addExpenseHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une dépense'**
  String get addExpenseHint;

  /// No description provided for @homeBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde disponible'**
  String get homeBalance;

  /// No description provided for @homeBalanceSub.
  ///
  /// In fr, this message translates to:
  /// **'Revenus − dépenses'**
  String get homeBalanceSub;

  /// No description provided for @homeWatched.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 budget à surveiller} other{{count} budgets à surveiller}}'**
  String homeWatched(int count);

  /// No description provided for @categoryOver.
  ///
  /// In fr, this message translates to:
  /// **'{name} dépassé'**
  String categoryOver(String name);

  /// No description provided for @profileAndSettings.
  ///
  /// In fr, this message translates to:
  /// **'Profil et paramètres'**
  String get profileAndSettings;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour,'**
  String get hello;

  /// No description provided for @showAmounts.
  ///
  /// In fr, this message translates to:
  /// **'Afficher les montants'**
  String get showAmounts;

  /// No description provided for @hideAmounts.
  ///
  /// In fr, this message translates to:
  /// **'Masquer les montants'**
  String get hideAmounts;

  /// No description provided for @alerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes et notifications'**
  String get alerts;

  /// No description provided for @alertsUnread.
  ///
  /// In fr, this message translates to:
  /// **'Alertes et notifications, {count, plural, =1{1 nouvelle} other{{count} nouvelles}}'**
  String alertsUnread(int count);

  /// No description provided for @budgetLeftOf.
  ///
  /// In fr, this message translates to:
  /// **'Budget restant · {month}'**
  String budgetLeftOf(String month);

  /// No description provided for @daysLeftBadge.
  ///
  /// In fr, this message translates to:
  /// **'J-{days}'**
  String daysLeftBadge(String days);

  /// No description provided for @perDayBefore.
  ///
  /// In fr, this message translates to:
  /// **'soit environ '**
  String get perDayBefore;

  /// No description provided for @perDayAfter.
  ///
  /// In fr, this message translates to:
  /// **' par jour'**
  String get perDayAfter;

  /// No description provided for @consumed.
  ///
  /// In fr, this message translates to:
  /// **' consommé · {amount}'**
  String consumed(String amount);

  /// No description provided for @planned.
  ///
  /// In fr, this message translates to:
  /// **'Prévu {amount}'**
  String planned(String amount);

  /// No description provided for @budgetOf.
  ///
  /// In fr, this message translates to:
  /// **'Budget · {month}'**
  String budgetOf(String month);

  /// No description provided for @noBudget.
  ///
  /// In fr, this message translates to:
  /// **'Aucun budget défini'**
  String get noBudget;

  /// No description provided for @noBudgetBody.
  ///
  /// In fr, this message translates to:
  /// **'Fixez votre budget du mois pour savoir chaque jour ce qu’il vous reste à dépenser.'**
  String get noBudgetBody;

  /// No description provided for @setMyBudget.
  ///
  /// In fr, this message translates to:
  /// **'Définir mon budget'**
  String get setMyBudget;

  /// No description provided for @latestTransactions.
  ///
  /// In fr, this message translates to:
  /// **'Dernières opérations'**
  String get latestTransactions;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// No description provided for @noTransactions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération'**
  String get noTransactions;

  /// No description provided for @validate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @txDateHelp.
  ///
  /// In fr, this message translates to:
  /// **'Date de l’opération'**
  String get txDateHelp;

  /// No description provided for @savedExpenseSnack.
  ///
  /// In fr, this message translates to:
  /// **'Dépense de {amount} enregistrée'**
  String savedExpenseSnack(String amount);

  /// No description provided for @savedIncomeSnack.
  ///
  /// In fr, this message translates to:
  /// **'Revenu de {amount} enregistré'**
  String savedIncomeSnack(String amount);

  /// No description provided for @hintIncome.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté au solde disponible du mois'**
  String get hintIncome;

  /// No description provided for @hintAlreadyOver.
  ///
  /// In fr, this message translates to:
  /// **'Budget déjà dépassé de {amount}'**
  String hintAlreadyOver(String amount);

  /// No description provided for @hintReached.
  ///
  /// In fr, this message translates to:
  /// **'Budget de la catégorie déjà atteint'**
  String get hintReached;

  /// No description provided for @hintWillExceed.
  ///
  /// In fr, this message translates to:
  /// **'Dépassera le budget de {amount}'**
  String hintWillExceed(String amount);

  /// No description provided for @hintAlert90.
  ///
  /// In fr, this message translates to:
  /// **'Alerte 90 % · reste ensuite {amount}'**
  String hintAlert90(String amount);

  /// No description provided for @hintAlert70.
  ///
  /// In fr, this message translates to:
  /// **'Alerte 70 % · reste ensuite {amount}'**
  String hintAlert70(String amount);

  /// No description provided for @hintLeftIn.
  ///
  /// In fr, this message translates to:
  /// **'Reste ensuite {amount} en {name}'**
  String hintLeftIn(String amount, String name);

  /// No description provided for @newTransaction.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle opération'**
  String get newTransaction;

  /// No description provided for @pickOtherDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une autre date'**
  String get pickOtherDate;

  /// No description provided for @noteHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note (facultatif)'**
  String get noteHint;

  /// No description provided for @keyErase.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get keyErase;

  /// No description provided for @keyThreeZeros.
  ///
  /// In fr, this message translates to:
  /// **'Trois zéros'**
  String get keyThreeZeros;

  /// No description provided for @keyDecimal.
  ///
  /// In fr, this message translates to:
  /// **'Virgule'**
  String get keyDecimal;

  /// No description provided for @saveExpense.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la dépense'**
  String get saveExpense;

  /// No description provided for @saveIncome.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le revenu'**
  String get saveIncome;

  /// No description provided for @savedOffline.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrée même hors connexion, synchronisée ensuite'**
  String get savedOffline;

  /// No description provided for @createCategory.
  ///
  /// In fr, this message translates to:
  /// **'Créer une nouvelle catégorie'**
  String get createCategory;

  /// No description provided for @newShort.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle'**
  String get newShort;

  /// No description provided for @allAllocated.
  ///
  /// In fr, this message translates to:
  /// **'Tout est réparti'**
  String get allAllocated;

  /// No description provided for @leftToAllocate.
  ///
  /// In fr, this message translates to:
  /// **'Reste {amount} à répartir'**
  String leftToAllocate(String amount);

  /// No description provided for @overAllocated.
  ///
  /// In fr, this message translates to:
  /// **'Dépasse de {amount}'**
  String overAllocated(String amount);

  /// No description provided for @budgetMonthTitle.
  ///
  /// In fr, this message translates to:
  /// **'Budget {ofMonth}'**
  String budgetMonthTitle(String ofMonth);

  /// No description provided for @globalBudgetOfMonth.
  ///
  /// In fr, this message translates to:
  /// **'Budget global du mois'**
  String get globalBudgetOfMonth;

  /// No description provided for @decreaseGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer le budget global de {amount}'**
  String decreaseGlobal(String amount);

  /// No description provided for @increaseGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter le budget global de {amount}'**
  String increaseGlobal(String amount);

  /// No description provided for @typeGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le budget global'**
  String get typeGlobal;

  /// No description provided for @monthIncomeUnbudgeted.
  ///
  /// In fr, this message translates to:
  /// **'Revenus du mois : {income} · non budgété : {rest}'**
  String monthIncomeUnbudgeted(String income, String rest);

  /// No description provided for @allocatedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Réparti : '**
  String get allocatedLabel;

  /// No description provided for @capsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plafonds par catégorie'**
  String get capsTitle;

  /// No description provided for @tapToType.
  ///
  /// In fr, this message translates to:
  /// **'touchez un montant pour le saisir'**
  String get tapToType;

  /// No description provided for @spentAmount.
  ///
  /// In fr, this message translates to:
  /// **'Réalisé {amount}'**
  String spentAmount(String amount);

  /// No description provided for @decreaseCategory.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer {name}'**
  String decreaseCategory(String name);

  /// No description provided for @increaseCategory.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter {name}'**
  String increaseCategory(String name);

  /// No description provided for @typeCap.
  ///
  /// In fr, this message translates to:
  /// **'Saisir le plafond {name}'**
  String typeCap(String name);

  /// No description provided for @addCategory.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une catégorie'**
  String get addCategory;

  /// No description provided for @repeatMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Reconduire chaque mois'**
  String get repeatMonthly;

  /// No description provided for @repeatMonthlySub.
  ///
  /// In fr, this message translates to:
  /// **'Les mêmes plafonds seront proposés le mois prochain'**
  String get repeatMonthlySub;

  /// No description provided for @saveBudget.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le budget'**
  String get saveBudget;

  /// No description provided for @budgetSavedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Budget enregistré : {amount}'**
  String budgetSavedSnack(String amount);

  /// No description provided for @setMonthBudget.
  ///
  /// In fr, this message translates to:
  /// **'Définir le budget du mois'**
  String get setMonthBudget;

  /// No description provided for @prevMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get nextMonth;

  /// No description provided for @currentMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois en cours'**
  String get currentMonth;

  /// No description provided for @archivedMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois archivé · consultation'**
  String get archivedMonth;

  /// No description provided for @setBudgetCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Définissez votre budget du mois'**
  String get setBudgetCardTitle;

  /// No description provided for @setBudgetCardSub.
  ///
  /// In fr, this message translates to:
  /// **'Fixez vos plafonds pour être alerté à 70, 90 et 100 %'**
  String get setBudgetCardSub;

  /// No description provided for @spentThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Réalisé ce mois'**
  String get spentThisMonth;

  /// No description provided for @spent.
  ///
  /// In fr, this message translates to:
  /// **'Réalisé'**
  String get spent;

  /// No description provided for @ofPlanned.
  ///
  /// In fr, this message translates to:
  /// **'sur {amount} prévus'**
  String ofPlanned(String amount);

  /// No description provided for @dayMarker.
  ///
  /// In fr, this message translates to:
  /// **'Repère du jour : {share} du mois écoulé'**
  String dayMarker(String share);

  /// No description provided for @filterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tous ({count})'**
  String filterAll(int count);

  /// No description provided for @filterWatch.
  ///
  /// In fr, this message translates to:
  /// **'À surveiller ({count})'**
  String filterWatch(int count);

  /// No description provided for @filterOk.
  ///
  /// In fr, this message translates to:
  /// **'Dans les clous'**
  String get filterOk;

  /// No description provided for @categoryHeader.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie · réalisé / prévu'**
  String get categoryHeader;

  /// No description provided for @inCurrency.
  ///
  /// In fr, this message translates to:
  /// **'en {unit}'**
  String inCurrency(String unit);

  /// No description provided for @noCategoryInFilter.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie dans ce filtre.'**
  String get noCategoryInFilter;

  /// No description provided for @reportAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Bilan {ofMonth} disponible'**
  String reportAvailable(String ofMonth);

  /// No description provided for @categoriesWithinBudget.
  ///
  /// In fr, this message translates to:
  /// **'{respected} catégories sur {capped} dans le budget'**
  String categoriesWithinBudget(int respected, int capped);

  /// No description provided for @ringLabel.
  ///
  /// In fr, this message translates to:
  /// **'{share} du budget mensuel consommé'**
  String ringLabel(String share);

  /// No description provided for @statusFixedPaid.
  ///
  /// In fr, this message translates to:
  /// **'Charge fixe · payée'**
  String get statusFixedPaid;

  /// No description provided for @statusOver.
  ///
  /// In fr, this message translates to:
  /// **'Dépassé de {amount} · alerte 100 %'**
  String statusOver(String amount);

  /// No description provided for @statusWarn90.
  ///
  /// In fr, this message translates to:
  /// **'Reste {amount} · alerte 90 %'**
  String statusWarn90(String amount);

  /// No description provided for @statusWarn70.
  ///
  /// In fr, this message translates to:
  /// **'Reste {amount} · alerte 70 %'**
  String statusWarn70(String amount);

  /// No description provided for @statusOk.
  ///
  /// In fr, this message translates to:
  /// **'Reste {amount} · {share}'**
  String statusOk(String amount, String share);

  /// No description provided for @ofAmount.
  ///
  /// In fr, this message translates to:
  /// **'sur {amount}'**
  String ofAmount(String amount);

  /// No description provided for @createGoal.
  ///
  /// In fr, this message translates to:
  /// **'Créer un objectif'**
  String get createGoal;

  /// No description provided for @totalSaved.
  ///
  /// In fr, this message translates to:
  /// **'Total épargné'**
  String get totalSaved;

  /// No description provided for @savedInMonth.
  ///
  /// In fr, this message translates to:
  /// **'{amount} mis de côté en {month}'**
  String savedInMonth(String amount, String month);

  /// No description provided for @noSavingsCap.
  ///
  /// In fr, this message translates to:
  /// **'Aucun plafond Épargne dans le budget du mois'**
  String get noSavingsCap;

  /// No description provided for @savingsCapProgress.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie Épargne du budget : {saved} / {cap} prévus'**
  String savingsCapProgress(String saved, String cap);

  /// No description provided for @tipMargin.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez {amount} de marge ce mois-ci. '**
  String tipMargin(String amount);

  /// No description provided for @tipPutAside.
  ///
  /// In fr, this message translates to:
  /// **'Mettre {amount} de côté pour « {goal} » ?'**
  String tipPutAside(String amount, String goal);

  /// No description provided for @later.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get later;

  /// No description provided for @saveAmount.
  ///
  /// In fr, this message translates to:
  /// **'Épargner {amount}'**
  String saveAmount(String amount);

  /// No description provided for @myGoals.
  ///
  /// In fr, this message translates to:
  /// **'Mes objectifs'**
  String get myGoals;

  /// No description provided for @noGoals.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objectif pour l’instant'**
  String get noGoals;

  /// No description provided for @noGoalsBody.
  ///
  /// In fr, this message translates to:
  /// **'Fonds de sécurité, rentrée scolaire, équipement… Fixez un montant et suivez votre progression.'**
  String get noGoalsBody;

  /// No description provided for @goalReached.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint, bravo !'**
  String get goalReached;

  /// No description provided for @goalPerMonthBy.
  ///
  /// In fr, this message translates to:
  /// **'Mettre {amount}/mois pour être prêt en {when}'**
  String goalPerMonthBy(String amount, String when);

  /// No description provided for @goalStillToSave.
  ///
  /// In fr, this message translates to:
  /// **'Encore {amount} à mettre de côté'**
  String goalStillToSave(String amount);

  /// No description provided for @goalAtMonthly.
  ///
  /// In fr, this message translates to:
  /// **'À {amount}/mois : atteint en {when}'**
  String goalAtMonthly(String amount, String when);

  /// No description provided for @goalSavedOf.
  ///
  /// In fr, this message translates to:
  /// **'{saved} sur {target}'**
  String goalSavedOf(String saved, String target);

  /// No description provided for @addToGoal.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {amount} à {goal}'**
  String addToGoal(String amount, String goal);

  /// No description provided for @goalNameMissing.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à votre objectif.'**
  String get goalNameMissing;

  /// No description provided for @goalTargetMissing.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le montant à atteindre.'**
  String get goalTargetMissing;

  /// No description provided for @goalCreatedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Objectif « {name} » créé'**
  String goalCreatedSnack(String name);

  /// No description provided for @newGoal.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel objectif'**
  String get newGoal;

  /// No description provided for @goalStyleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Icône {name}'**
  String goalStyleLabel(String name);

  /// No description provided for @goalStyleSecu.
  ///
  /// In fr, this message translates to:
  /// **'sécurité'**
  String get goalStyleSecu;

  /// No description provided for @goalStyleEcole.
  ///
  /// In fr, this message translates to:
  /// **'école'**
  String get goalStyleEcole;

  /// No description provided for @goalStylePc.
  ///
  /// In fr, this message translates to:
  /// **'ordinateur'**
  String get goalStylePc;

  /// No description provided for @goalStyleMaison.
  ///
  /// In fr, this message translates to:
  /// **'maison'**
  String get goalStyleMaison;

  /// No description provided for @goalStyleAuto.
  ///
  /// In fr, this message translates to:
  /// **'voiture'**
  String get goalStyleAuto;

  /// No description provided for @goalStyleSante.
  ///
  /// In fr, this message translates to:
  /// **'santé'**
  String get goalStyleSante;

  /// No description provided for @goalName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’objectif'**
  String get goalName;

  /// No description provided for @goalNameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Fonds de sécurité'**
  String get goalNameHint;

  /// No description provided for @goalTarget.
  ///
  /// In fr, this message translates to:
  /// **'Montant à atteindre'**
  String get goalTarget;

  /// No description provided for @exampleAmount.
  ///
  /// In fr, this message translates to:
  /// **'ex. {amount}'**
  String exampleAmount(String amount);

  /// No description provided for @planMonthly.
  ///
  /// In fr, this message translates to:
  /// **'Montant par mois'**
  String get planMonthly;

  /// No description provided for @planDated.
  ///
  /// In fr, this message translates to:
  /// **'Date à atteindre'**
  String get planDated;

  /// No description provided for @monthlyOptional.
  ///
  /// In fr, this message translates to:
  /// **'Je mets de côté chaque mois (facultatif)'**
  String get monthlyOptional;

  /// No description provided for @monthEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Un mois plus tôt'**
  String get monthEarlier;

  /// No description provided for @monthLater.
  ///
  /// In fr, this message translates to:
  /// **'Un mois plus tard'**
  String get monthLater;

  /// No description provided for @inMonths.
  ///
  /// In fr, this message translates to:
  /// **'dans {count} mois'**
  String inMonths(int count);

  /// No description provided for @createTheGoal.
  ///
  /// In fr, this message translates to:
  /// **'Créer l’objectif'**
  String get createTheGoal;

  /// No description provided for @statistics.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statistics;

  /// No description provided for @exportAndArchives.
  ///
  /// In fr, this message translates to:
  /// **'Exporter et archives'**
  String get exportAndArchives;

  /// No description provided for @periodWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get periodYear;

  /// No description provided for @incomeVsExpenses.
  ///
  /// In fr, this message translates to:
  /// **'Revenus vs dépenses'**
  String get incomeVsExpenses;

  /// No description provided for @periodBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde de la période'**
  String get periodBalance;

  /// No description provided for @byCategory.
  ///
  /// In fr, this message translates to:
  /// **'Répartition par catégorie'**
  String get byCategory;

  /// No description provided for @noExpenseInPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Aucune dépense sur la période.'**
  String get noExpenseInPeriod;

  /// No description provided for @budgetOverruns.
  ///
  /// In fr, this message translates to:
  /// **'Dépassements de budget'**
  String get budgetOverruns;

  /// No description provided for @noBudgetAlert.
  ///
  /// In fr, this message translates to:
  /// **'Aucun budget en alerte, bravo !'**
  String get noBudgetAlert;

  /// No description provided for @financialHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique financier'**
  String get financialHistory;

  /// No description provided for @financialHistorySub.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les opérations, mois par mois'**
  String get financialHistorySub;

  /// No description provided for @tipScheduleSaving.
  ///
  /// In fr, this message translates to:
  /// **'Programmez {amount} d’épargne le 1er de chaque mois.'**
  String tipScheduleSaving(String amount);

  /// No description provided for @tipAllKept.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos budgets sont respectés : pensez à augmenter votre épargne.'**
  String get tipAllKept;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bilan {ofMonth}'**
  String reportTitle(String ofMonth);

  /// No description provided for @exportReport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter le bilan'**
  String get exportReport;

  /// No description provided for @monthClosed.
  ///
  /// In fr, this message translates to:
  /// **'{month} {year} · mois clôturé'**
  String monthClosed(String month, String year);

  /// No description provided for @positive.
  ///
  /// In fr, this message translates to:
  /// **'Positif'**
  String get positive;

  /// No description provided for @negative.
  ///
  /// In fr, this message translates to:
  /// **'Négatif'**
  String get negative;

  /// No description provided for @youHadLeft.
  ///
  /// In fr, this message translates to:
  /// **'Il vous est resté'**
  String get youHadLeft;

  /// No description provided for @youOverspent.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez dépensé de plus'**
  String get youOverspent;

  /// No description provided for @shareOfIncome.
  ///
  /// In fr, this message translates to:
  /// **'soit {share} de vos revenus du mois'**
  String shareOfIncome(String share);

  /// No description provided for @qEarned.
  ///
  /// In fr, this message translates to:
  /// **'Combien ai-je gagné ?'**
  String get qEarned;

  /// No description provided for @qSpent.
  ///
  /// In fr, this message translates to:
  /// **'Combien ai-je dépensé ?'**
  String get qSpent;

  /// No description provided for @noBudgetThatMonth.
  ///
  /// In fr, this message translates to:
  /// **'Aucun budget défini ce mois-là'**
  String get noBudgetThatMonth;

  /// No description provided for @shareOfPlanned.
  ///
  /// In fr, this message translates to:
  /// **'{share} du budget prévu ({amount})'**
  String shareOfPlanned(String share, String amount);

  /// No description provided for @qLeft.
  ///
  /// In fr, this message translates to:
  /// **'Combien me reste-t-il ?'**
  String get qLeft;

  /// No description provided for @ofWhichSaved.
  ///
  /// In fr, this message translates to:
  /// **'dont {amount} déjà mis en épargne'**
  String ofWhichSaved(String amount);

  /// No description provided for @qWhere.
  ///
  /// In fr, this message translates to:
  /// **'Où est-ce que je dépense le plus ?'**
  String get qWhere;

  /// No description provided for @qBudget.
  ///
  /// In fr, this message translates to:
  /// **'Est-ce que je respecte mon budget ?'**
  String get qBudget;

  /// No description provided for @noOverrunThatMonth.
  ///
  /// In fr, this message translates to:
  /// **'Aucun dépassement ce mois-là. Bravo !'**
  String get noOverrunThatMonth;

  /// No description provided for @overrunsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Dépassements : '**
  String get overrunsLabel;

  /// No description provided for @listAnd.
  ///
  /// In fr, this message translates to:
  /// **' et '**
  String get listAnd;

  /// No description provided for @qImprove.
  ///
  /// In fr, this message translates to:
  /// **'Comment puis-je m’améliorer ?'**
  String get qImprove;

  /// No description provided for @seeMyBudget.
  ///
  /// In fr, this message translates to:
  /// **'Voir mon budget {ofMonth}'**
  String seeMyBudget(String ofMonth);

  /// No description provided for @monthReport.
  ///
  /// In fr, this message translates to:
  /// **'Bilan du mois'**
  String get monthReport;

  /// No description provided for @noReportYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de bilan'**
  String get noReportYet;

  /// No description provided for @noReportYetBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre premier bilan sera prêt le 1er du mois prochain, avec les réponses aux 6 questions sur votre mois.'**
  String get noReportYetBody;

  /// No description provided for @allCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les catégories'**
  String get allCategories;

  /// No description provided for @history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get history;

  /// No description provided for @exportCsv.
  ///
  /// In fr, this message translates to:
  /// **'Exporter les transactions en CSV'**
  String get exportCsv;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une opération, une note…'**
  String get searchHint;

  /// No description provided for @filterEverything.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get filterEverything;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @balance.
  ///
  /// In fr, this message translates to:
  /// **'Solde'**
  String get balance;

  /// No description provided for @noSearchResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération ne correspond à votre recherche.'**
  String get noSearchResult;

  /// No description provided for @alertsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get alertsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get markAllRead;

  /// No description provided for @dailyReminder.
  ///
  /// In fr, this message translates to:
  /// **'Rappel quotidien'**
  String get dailyReminder;

  /// No description provided for @dailyReminderSub.
  ///
  /// In fr, this message translates to:
  /// **'Chaque soir à 20:00 pour saisir vos opérations'**
  String get dailyReminderSub;

  /// No description provided for @alertWhenReaches.
  ///
  /// In fr, this message translates to:
  /// **'Alerter quand une catégorie atteint'**
  String get alertWhenReaches;

  /// No description provided for @noAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte pour le moment.'**
  String get noAlerts;

  /// No description provided for @unread.
  ///
  /// In fr, this message translates to:
  /// **'Non lue'**
  String get unread;

  /// No description provided for @exportTxTitle.
  ///
  /// In fr, this message translates to:
  /// **'Transactions'**
  String get exportTxTitle;

  /// No description provided for @exportTxSub.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les opérations : date, catégorie, sous-catégorie, montant, note'**
  String get exportTxSub;

  /// No description provided for @exportBudgetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Budget prévu / réalisé'**
  String get exportBudgetTitle;

  /// No description provided for @exportBudgetSub.
  ///
  /// In fr, this message translates to:
  /// **'Plafonds, dépenses réelles et écarts par catégorie (Excel)'**
  String get exportBudgetSub;

  /// No description provided for @exportStatsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques mensuelles'**
  String get exportStatsTitle;

  /// No description provided for @exportStatsSub.
  ///
  /// In fr, this message translates to:
  /// **'Graphiques, répartition et bilan du mois'**
  String get exportStatsSub;

  /// No description provided for @exportStatsFile.
  ///
  /// In fr, this message translates to:
  /// **'statistiques'**
  String get exportStatsFile;

  /// No description provided for @linesCopied.
  ///
  /// In fr, this message translates to:
  /// **'{file} · {count, plural, =1{1 ligne copiée} other{{count} lignes copiées}}'**
  String linesCopied(String file, int count);

  /// No description provided for @exportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Export & archives'**
  String get exportTitle;

  /// No description provided for @period.
  ///
  /// In fr, this message translates to:
  /// **'Période'**
  String get period;

  /// No description provided for @whatToExport.
  ///
  /// In fr, this message translates to:
  /// **'Que voulez-vous exporter ?'**
  String get whatToExport;

  /// No description provided for @exportAs.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en {format}'**
  String exportAs(String format);

  /// No description provided for @fileReady.
  ///
  /// In fr, this message translates to:
  /// **'Fichier prêt : {detail}'**
  String fileReady(String detail);

  /// No description provided for @archivedMonths.
  ///
  /// In fr, this message translates to:
  /// **'Mois archivés'**
  String get archivedMonths;

  /// No description provided for @readOnly.
  ///
  /// In fr, this message translates to:
  /// **'Consultation seule'**
  String get readOnly;

  /// No description provided for @allBudgetsKept.
  ///
  /// In fr, this message translates to:
  /// **'Tous les budgets respectés'**
  String get allBudgetsKept;

  /// No description provided for @budgetsKept.
  ///
  /// In fr, this message translates to:
  /// **'{respected} budgets sur {capped} respectés'**
  String budgetsKept(int respected, int capped);

  /// No description provided for @archiveNote.
  ///
  /// In fr, this message translates to:
  /// **'Chaque mois est archivé automatiquement à sa clôture et reste consultable à tout moment.'**
  String get archiveNote;

  /// No description provided for @catCreatedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie « {name} » créée'**
  String catCreatedSnack(String name);

  /// No description provided for @myCategories.
  ///
  /// In fr, this message translates to:
  /// **'Mes catégories'**
  String get myCategories;

  /// No description provided for @myCategoriesIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez vos propres catégories : tontine, scolarité, famille… Elles apparaissent dans la saisie, les budgets et les statistiques.'**
  String get myCategoriesIntro;

  /// No description provided for @myCategoriesCount.
  ///
  /// In fr, this message translates to:
  /// **'Mes catégories ({count})'**
  String myCategoriesCount(int count);

  /// No description provided for @noCustomYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pour le moment. Touchez « Nouvelle catégorie » pour commencer.'**
  String get noCustomYet;

  /// No description provided for @archivedGroup.
  ///
  /// In fr, this message translates to:
  /// **'Archivées · gardées dans l’historique'**
  String get archivedGroup;

  /// No description provided for @baseCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories de base · communes à tous'**
  String get baseCategories;

  /// No description provided for @opsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune opération} =1{1 opération} other{{count} opérations}}'**
  String opsCount(int count);

  /// No description provided for @activeNameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Une catégorie active porte déjà ce nom.'**
  String get activeNameTaken;

  /// No description provided for @catRestoredSnack.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » est de nouveau proposée'**
  String catRestoredSnack(String name);

  /// No description provided for @catArchivedSnack.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » archivée. Ses opérations restent dans l’historique.'**
  String catArchivedSnack(String name);

  /// No description provided for @renameNamed.
  ///
  /// In fr, this message translates to:
  /// **'Renommer {name}'**
  String renameNamed(String name);

  /// No description provided for @catSavedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie « {name} » enregistrée'**
  String catSavedSnack(String name);

  /// No description provided for @restore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer'**
  String get restore;

  /// No description provided for @archive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get archive;

  /// No description provided for @authGoogleNoIdentity.
  ///
  /// In fr, this message translates to:
  /// **'Google n’a pas renvoyé d’identité. Réessayez.'**
  String get authGoogleNoIdentity;

  /// No description provided for @authGoogleFailed.
  ///
  /// In fr, this message translates to:
  /// **'Connexion Google impossible ({code}). Réessayez.'**
  String authGoogleFailed(String code);

  /// No description provided for @authInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n’est pas valide.'**
  String get authInvalidEmail;

  /// No description provided for @authUserDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé.'**
  String get authUserDisabled;

  /// No description provided for @authWrongCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet e-mail. Connectez-vous.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible : au moins 6 caractères.'**
  String get authWeakPassword;

  /// No description provided for @authOtherMethod.
  ///
  /// In fr, this message translates to:
  /// **'Cet e-mail est déjà utilisé avec une autre méthode de connexion.'**
  String get authOtherMethod;

  /// No description provided for @authTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get authTooMany;

  /// No description provided for @authNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion Internet. La première connexion nécessite le réseau.'**
  String get authNetwork;

  /// No description provided for @authNotEnabled.
  ///
  /// In fr, this message translates to:
  /// **'Cette méthode de connexion n’est pas activée.'**
  String get authNotEnabled;

  /// No description provided for @authUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible ({code}). Réessayez.'**
  String authUnknown(String code);

  /// No description provided for @tagline.
  ///
  /// In fr, this message translates to:
  /// **'Votre argent, enfin clair.'**
  String get tagline;

  /// No description provided for @continueGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueGoogle;

  /// No description provided for @continueEmail.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec l’e-mail'**
  String get continueEmail;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get haveAccount;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @fillSignUp.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez votre nom, votre e-mail et un mot de passe.'**
  String get fillSignUp;

  /// No description provided for @fillSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Renseignez votre e-mail et votre mot de passe.'**
  String get fillSignIn;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop court : au moins 6 caractères.'**
  String get passwordTooShort;

  /// No description provided for @emailFirst.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez d’abord votre e-mail, puis touchez « Oublié ? ».'**
  String get emailFirst;

  /// No description provided for @resetSent.
  ///
  /// In fr, this message translates to:
  /// **'Lien de réinitialisation envoyé à {email}'**
  String resetSent(String email);

  /// No description provided for @createYourAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte'**
  String get createYourAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get welcomeBack;

  /// No description provided for @signUpSub.
  ///
  /// In fr, this message translates to:
  /// **'C’est gratuit et prend moins d’une minute.'**
  String get signUpSub;

  /// No description provided for @signInSub.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver votre budget.'**
  String get signInSub;

  /// No description provided for @yourName.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get yourName;

  /// No description provided for @nameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Awa Koné'**
  String get nameHint;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. awa@exemple.ci'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @forgot.
  ///
  /// In fr, this message translates to:
  /// **'Oublié ?'**
  String get forgot;

  /// No description provided for @passwordHintNew.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 6 caractères'**
  String get passwordHintNew;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe'**
  String get passwordHint;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @createMyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createMyAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// No description provided for @createAnAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAnAccount;

  /// No description provided for @ob1Title.
  ///
  /// In fr, this message translates to:
  /// **'Votre argent, enfin clair'**
  String get ob1Title;

  /// No description provided for @ob1Body.
  ///
  /// In fr, this message translates to:
  /// **'D’un coup d’œil, voyez combien vous avez gagné, dépensé, et surtout combien il vous reste pour finir le mois.'**
  String get ob1Body;

  /// No description provided for @ob1Art.
  ///
  /// In fr, this message translates to:
  /// **'Un portefeuille avec des billets et des pièces, et la jauge de ce qu’il vous reste'**
  String get ob1Art;

  /// No description provided for @ob2Title.
  ///
  /// In fr, this message translates to:
  /// **'Une dépense, 3 touches'**
  String get ob2Title;

  /// No description provided for @ob2Body.
  ///
  /// In fr, this message translates to:
  /// **'Notez chaque dépense au moment où vous la faites : taxi, marché, recharge… En quelques secondes.'**
  String get ob2Body;

  /// No description provided for @ob2Art.
  ///
  /// In fr, this message translates to:
  /// **'Un téléphone avec le bouton plus, le montant et les catégories taxi, marché et recharge'**
  String get ob2Art;

  /// No description provided for @ob3Title.
  ///
  /// In fr, this message translates to:
  /// **'Fixez vos limites, on veille'**
  String get ob3Title;

  /// No description provided for @ob3Body.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un montant à chaque catégorie. L’app vous prévient à 70 %, 90 % et 100 %, avant qu’il ne soit trop tard.'**
  String get ob3Body;

  /// No description provided for @ob3Art.
  ///
  /// In fr, this message translates to:
  /// **'Une jauge avec les seuils 70, 90 et 100 pour cent, et une cloche d’alerte'**
  String get ob3Art;

  /// No description provided for @ob4Title.
  ///
  /// In fr, this message translates to:
  /// **'Mettez de côté pour vos projets'**
  String get ob4Title;

  /// No description provided for @ob4Body.
  ///
  /// In fr, this message translates to:
  /// **'Créez un objectif, l’app calcule combien épargner chaque mois. Votre compte démarre vide : tout ce que vous verrez sera à vous.'**
  String get ob4Body;

  /// No description provided for @ob4Art.
  ///
  /// In fr, this message translates to:
  /// **'Une pièce tombe dans un bocal d’épargne, entouré de projets : maison, études, sécurité, voiture'**
  String get ob4Art;

  /// No description provided for @previousStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get previousStep;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// No description provided for @createFreeAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte gratuit'**
  String get createFreeAccount;

  /// No description provided for @iHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà un compte'**
  String get iHaveAccount;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @offlineNote.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau ? Notez quand même : tout se synchronise dès le retour d’Internet.'**
  String get offlineNote;

  /// No description provided for @stepOfUpper.
  ///
  /// In fr, this message translates to:
  /// **'ÉTAPE {n} SUR {total}'**
  String stepOfUpper(int n, int total);

  /// No description provided for @stepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {n} sur {total}'**
  String stepOf(int n, int total);

  /// No description provided for @currency.
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get currency;

  /// No description provided for @currencyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la devise'**
  String get currencyTitle;

  /// No description provided for @currencySub.
  ///
  /// In fr, this message translates to:
  /// **'Une seule devise par compte. Les montants ne sont pas convertis.'**
  String get currencySub;

  /// No description provided for @currencySearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher : euro, XOF, dollar…'**
  String get currencySearch;

  /// No description provided for @currencyNoResult.
  ///
  /// In fr, this message translates to:
  /// **'Aucune devise ne correspond.'**
  String get currencyNoResult;

  /// No description provided for @currencyConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passer en {name} ?'**
  String currencyConfirmTitle(String name);

  /// No description provided for @currencyConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Les montants déjà saisis ne sont pas convertis : {before} deviendra {after}. Changez de devise seulement si vous vous êtes trompé ou si vous recommencez votre suivi.'**
  String currencyConfirmBody(String before, String after);

  /// No description provided for @change.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get change;

  /// No description provided for @currencyChangedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Devise : {name}'**
  String currencyChangedSnack(String name);

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue'**
  String get languageTitle;

  /// No description provided for @languageDevice.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageDevice;

  /// No description provided for @languageDeviceSub.
  ///
  /// In fr, this message translates to:
  /// **'Actuellement : {name}'**
  String languageDeviceSub(String name);

  /// No description provided for @languageAuto.
  ///
  /// In fr, this message translates to:
  /// **'Automatique · {name}'**
  String languageAuto(String name);

  /// No description provided for @langFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get langFr;

  /// No description provided for @langEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'{what} : bientôt disponible'**
  String comingSoon(String what);

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil & paramètres'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modification du profil'**
  String get editProfile;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @dataSynced.
  ///
  /// In fr, this message translates to:
  /// **'Données synchronisées'**
  String get dataSynced;

  /// No description provided for @syncPending.
  ///
  /// In fr, this message translates to:
  /// **'Synchro en attente'**
  String get syncPending;

  /// No description provided for @syncConnecting.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au cloud en cours…'**
  String get syncConnecting;

  /// No description provided for @upToDateNow.
  ///
  /// In fr, this message translates to:
  /// **'À jour · à l’instant'**
  String get upToDateNow;

  /// No description provided for @upToDateMinutes.
  ///
  /// In fr, this message translates to:
  /// **'À jour · il y a {minutes} min'**
  String upToDateMinutes(int minutes);

  /// No description provided for @upToDateAt.
  ///
  /// In fr, this message translates to:
  /// **'À jour · le {date} à {time}'**
  String upToDateAt(String date, String time);

  /// No description provided for @pendingOffline.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 opération saisie hors ligne} other{{count} opérations saisies hors ligne}}'**
  String pendingOffline(int count);

  /// No description provided for @syncNow.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser'**
  String get syncNow;

  /// No description provided for @preferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get preferences;

  /// No description provided for @customCategoriesSub.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Créer vos propres catégories} =1{1 catégorie personnelle} other{{count} catégories personnelles}}'**
  String customCategoriesSub(int count);

  /// No description provided for @monthStart.
  ///
  /// In fr, this message translates to:
  /// **'Début du mois budgétaire'**
  String get monthStart;

  /// No description provided for @monthStartSub.
  ///
  /// In fr, this message translates to:
  /// **'Le 1er de chaque mois'**
  String get monthStartSub;

  /// No description provided for @monthStartShort.
  ///
  /// In fr, this message translates to:
  /// **'Début du mois'**
  String get monthStartShort;

  /// No description provided for @dailyReminderAt.
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours à 20:00'**
  String get dailyReminderAt;

  /// No description provided for @budgetAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes de budget'**
  String get budgetAlerts;

  /// No description provided for @disabled.
  ///
  /// In fr, this message translates to:
  /// **'Désactivées'**
  String get disabled;

  /// No description provided for @alertsAtThresholds.
  ///
  /// In fr, this message translates to:
  /// **'À {list} % d’une catégorie'**
  String alertsAtThresholds(String list);

  /// No description provided for @monthEndReport.
  ///
  /// In fr, this message translates to:
  /// **'Bilan de fin de mois'**
  String get monthEndReport;

  /// No description provided for @monthEndReportSub.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé le 1er du mois suivant'**
  String get monthEndReportSub;

  /// No description provided for @data.
  ///
  /// In fr, this message translates to:
  /// **'Données'**
  String get data;

  /// No description provided for @autoBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde automatique'**
  String get autoBackup;

  /// No description provided for @autoBackupSub.
  ///
  /// In fr, this message translates to:
  /// **'Copie chiffrée dans le cloud'**
  String get autoBackupSub;

  /// No description provided for @offlineMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors connexion'**
  String get offlineMode;

  /// No description provided for @offlineModeSub.
  ///
  /// In fr, this message translates to:
  /// **'Saisie et consultation sans Internet'**
  String get offlineModeSub;

  /// No description provided for @offlineAlwaysOn.
  ///
  /// In fr, this message translates to:
  /// **'Toujours actif : vos saisies hors ligne sont envoyées dès le retour du réseau.'**
  String get offlineAlwaysOn;

  /// No description provided for @exportSub.
  ///
  /// In fr, this message translates to:
  /// **'CSV, Excel, PDF · mois archivés'**
  String get exportSub;

  /// No description provided for @security.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In fr, this message translates to:
  /// **'Verrouillage de l’app'**
  String get appLock;

  /// No description provided for @appLockSub.
  ///
  /// In fr, this message translates to:
  /// **'Empreinte ou code PIN à l’ouverture'**
  String get appLockSub;

  /// No description provided for @hideOnStart.
  ///
  /// In fr, this message translates to:
  /// **'Masquer les montants à l’ouverture'**
  String get hideOnStart;

  /// No description provided for @hideOnStartSub.
  ///
  /// In fr, this message translates to:
  /// **'Comme le bouton œil de l’accueil'**
  String get hideOnStartSub;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @changePasswordSub.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un lien par e-mail'**
  String get changePasswordSub;

  /// No description provided for @passwordChangeShort.
  ///
  /// In fr, this message translates to:
  /// **'Changement de mot de passe'**
  String get passwordChangeShort;

  /// No description provided for @linkSent.
  ///
  /// In fr, this message translates to:
  /// **'Lien envoyé à {email}'**
  String linkSent(String email);

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @versionSuffix.
  ///
  /// In fr, this message translates to:
  /// **' · version {version}'**
  String versionSuffix(String version);

  /// No description provided for @copyright.
  ///
  /// In fr, this message translates to:
  /// **'© {year} Obité Franck · Développeur mobile Flutter'**
  String copyright(String year);

  /// No description provided for @amountTooHigh.
  ///
  /// In fr, this message translates to:
  /// **'Montant trop élevé : {max} au maximum.'**
  String amountTooHigh(String max);

  /// No description provided for @depositConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Verser {amount} ?'**
  String depositConfirmTitle(String amount);

  /// No description provided for @depositConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'{amount} seront mis de côté pour « {goal} » et comptés dans la catégorie Épargne de ce mois.'**
  String depositConfirmBody(String amount, String goal);

  /// No description provided for @deposit.
  ///
  /// In fr, this message translates to:
  /// **'Verser'**
  String get deposit;

  /// No description provided for @depositDoneSnack.
  ///
  /// In fr, this message translates to:
  /// **'{amount} versés sur « {goal} »'**
  String depositDoneSnack(String amount, String goal);

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @depositUndoneSnack.
  ///
  /// In fr, this message translates to:
  /// **'Versement annulé'**
  String get depositUndoneSnack;

  /// No description provided for @goalActionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez pour gérer l’objectif'**
  String get goalActionsHint;

  /// No description provided for @depositAmount.
  ///
  /// In fr, this message translates to:
  /// **'Verser un montant'**
  String get depositAmount;

  /// No description provided for @depositAmountSub.
  ///
  /// In fr, this message translates to:
  /// **'Le montant exact de votre choix'**
  String get depositAmountSub;

  /// No description provided for @depositTo.
  ///
  /// In fr, this message translates to:
  /// **'Verser sur « {goal} »'**
  String depositTo(String goal);

  /// No description provided for @withdrawAmount.
  ///
  /// In fr, this message translates to:
  /// **'Retirer un montant'**
  String get withdrawAmount;

  /// No description provided for @withdrawAmountSub.
  ///
  /// In fr, this message translates to:
  /// **'Argent utilisé, ou correction du total épargné'**
  String get withdrawAmountSub;

  /// No description provided for @withdrawFrom.
  ///
  /// In fr, this message translates to:
  /// **'Retirer de « {goal} »'**
  String withdrawFrom(String goal);

  /// No description provided for @withdrawMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le total épargné diminue. Vos versements restent dans l’historique : pour annuler un versement fait par erreur, supprimez-le plutôt dans l’Historique.'**
  String get withdrawMessage;

  /// No description provided for @withdraw.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get withdraw;

  /// No description provided for @withdrawDoneSnack.
  ///
  /// In fr, this message translates to:
  /// **'{amount} retirés de « {goal} »'**
  String withdrawDoneSnack(String amount, String goal);

  /// No description provided for @editGoal.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’objectif'**
  String get editGoal;

  /// No description provided for @editGoalSub.
  ///
  /// In fr, this message translates to:
  /// **'Nom, montant à atteindre, rythme, icône'**
  String get editGoalSub;

  /// No description provided for @deleteGoal.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’objectif'**
  String get deleteGoal;

  /// No description provided for @deleteGoalSub.
  ///
  /// In fr, this message translates to:
  /// **'Les versements restent dans l’historique'**
  String get deleteGoalSub;

  /// No description provided for @deleteGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {goal} » ?'**
  String deleteGoalTitle(String goal);

  /// No description provided for @deleteGoalBody.
  ///
  /// In fr, this message translates to:
  /// **'L’objectif disparaît. Ses versements restent dans l’historique et dans la catégorie Épargne.'**
  String get deleteGoalBody;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @goalDeletedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Objectif « {goal} » supprimé'**
  String goalDeletedSnack(String goal);

  /// No description provided for @goalSavedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Objectif « {goal} » enregistré'**
  String goalSavedSnack(String goal);

  /// No description provided for @txDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détail de l’opération'**
  String get txDetails;

  /// No description provided for @txDepositTo.
  ///
  /// In fr, this message translates to:
  /// **'Versement sur l’objectif « {goal} »'**
  String txDepositTo(String goal);

  /// No description provided for @txNote.
  ///
  /// In fr, this message translates to:
  /// **'Note : {note}'**
  String txNote(String note);

  /// No description provided for @deleteTx.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’opération'**
  String get deleteTx;

  /// No description provided for @deleteTxTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette opération ?'**
  String get deleteTxTitle;

  /// No description provided for @deleteTxBody.
  ///
  /// In fr, this message translates to:
  /// **'« {label} » ({amount}) sera retirée de vos comptes, de vos budgets et de vos statistiques.'**
  String deleteTxBody(String label, String amount);

  /// No description provided for @deleteTxGoalBody.
  ///
  /// In fr, this message translates to:
  /// **'Le total épargné de « {goal} » diminuera aussi de {amount}.'**
  String deleteTxGoalBody(String goal, String amount);

  /// No description provided for @txDeletedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Opération supprimée'**
  String get txDeletedSnack;

  /// No description provided for @orSeparator.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get orSeparator;

  /// No description provided for @editTx.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’opération'**
  String get editTx;

  /// No description provided for @saveChanges.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get saveChanges;

  /// No description provided for @txUpdatedSnack.
  ///
  /// In fr, this message translates to:
  /// **'Opération modifiée'**
  String get txUpdatedSnack;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get loginTitle;

  /// No description provided for @loginSub.
  ///
  /// In fr, this message translates to:
  /// **'Ravi de vous revoir !'**
  String get loginSub;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @statusSavingLeft.
  ///
  /// In fr, this message translates to:
  /// **'Encore {amount} à mettre de côté · {percent}'**
  String statusSavingLeft(String amount, String percent);

  /// No description provided for @statusSavingDone.
  ///
  /// In fr, this message translates to:
  /// **'Objectif d’épargne atteint · bravo !'**
  String get statusSavingDone;

  /// No description provided for @statusSavingBeyond.
  ///
  /// In fr, this message translates to:
  /// **'Objectif dépassé de {amount} · bravo !'**
  String statusSavingBeyond(String amount);

  /// No description provided for @hintSavingLeft.
  ///
  /// In fr, this message translates to:
  /// **'Encore {amount} pour votre épargne du mois'**
  String hintSavingLeft(String amount);

  /// No description provided for @hintSavingDone.
  ///
  /// In fr, this message translates to:
  /// **'Épargne du mois atteinte, bravo !'**
  String get hintSavingDone;

  /// No description provided for @txGoalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Objectif d’épargne'**
  String get txGoalLabel;

  /// No description provided for @optional.
  ///
  /// In fr, this message translates to:
  /// **'facultatif'**
  String get optional;

  /// No description provided for @txGoalHelp.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un objectif pour y ajouter ce montant, ou épargnez librement.'**
  String get txGoalHelp;

  /// No description provided for @txGoalNoneYet.
  ///
  /// In fr, this message translates to:
  /// **'Vous n’avez pas encore d’objectif. Créez-en un si vous voulez, ou épargnez librement.'**
  String get txGoalNoneYet;

  /// No description provided for @txGoalNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get txGoalNone;

  /// No description provided for @budgetRowAddHint.
  ///
  /// In fr, this message translates to:
  /// **'ajouter une opération dans cette catégorie'**
  String get budgetRowAddHint;

  /// No description provided for @budgetRowHistoryHint.
  ///
  /// In fr, this message translates to:
  /// **'voir les opérations de cette catégorie'**
  String get budgetRowHistoryHint;

  /// No description provided for @errSubcategoryNameEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à la sous-catégorie.'**
  String get errSubcategoryNameEmpty;

  /// No description provided for @errSubcategoryExists.
  ///
  /// In fr, this message translates to:
  /// **'Cette sous-catégorie existe déjà.'**
  String get errSubcategoryExists;

  /// No description provided for @errSubcategoryLimit.
  ///
  /// In fr, this message translates to:
  /// **'{count} sous-catégories au maximum par catégorie.'**
  String errSubcategoryLimit(int count);

  /// No description provided for @subLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sous-catégorie'**
  String get subLabel;

  /// No description provided for @subNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get subNone;

  /// No description provided for @subNewShort.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle'**
  String get subNewShort;

  /// No description provided for @subAddLink.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une sous-catégorie (facultatif)'**
  String get subAddLink;

  /// No description provided for @subNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle sous-catégorie · {category}'**
  String subNewTitle(String category);

  /// No description provided for @subRenameTitle.
  ///
  /// In fr, this message translates to:
  /// **'Renommer la sous-catégorie'**
  String get subRenameTitle;

  /// No description provided for @subNameHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. Travail, Église, Cours de violon'**
  String get subNameHint;

  /// No description provided for @subAddConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get subAddConfirm;

  /// No description provided for @subSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sous-catégories · {category}'**
  String subSheetTitle(String category);

  /// No description provided for @subSheetHelp.
  ///
  /// In fr, this message translates to:
  /// **'Facultatives, elles détaillent où part l’argent de la catégorie. Le budget reste celui de la catégorie.'**
  String get subSheetHelp;

  /// No description provided for @subNoneYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune sous-catégorie pour l’instant.'**
  String get subNoneYet;

  /// No description provided for @subAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une sous-catégorie'**
  String get subAdd;

  /// No description provided for @subArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivée'**
  String get subArchived;

  /// No description provided for @subArchivedSnack.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » archivée'**
  String subArchivedSnack(String name);

  /// No description provided for @subSectionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sous-catégories'**
  String get subSectionTitle;

  /// No description provided for @subSectionHelp.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une catégorie pour détailler ses opérations (ex. Transport › Travail, Église).'**
  String get subSectionHelp;

  /// No description provided for @subCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune sous-catégorie} =1{1 sous-catégorie} other{{count} sous-catégories}}'**
  String subCount(int count);

  /// No description provided for @subAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get subAll;

  /// No description provided for @subWithout.
  ///
  /// In fr, this message translates to:
  /// **'Sans sous-catégorie'**
  String get subWithout;

  /// No description provided for @subSplitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Répartition · {category}'**
  String subSplitTitle(String category);

  /// No description provided for @csvStatsSubShare.
  ///
  /// In fr, this message translates to:
  /// **'part_{category}_{subcategory}'**
  String csvStatsSubShare(String category, String subcategory);

  /// No description provided for @statsBySubcategory.
  ///
  /// In fr, this message translates to:
  /// **'Détail par sous-catégorie'**
  String get statsBySubcategory;

  /// No description provided for @statsSubCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 sous-catégorie} other{{count} sous-catégories}}'**
  String statsSubCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
