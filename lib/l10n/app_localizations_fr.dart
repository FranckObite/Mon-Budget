// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mon Budget';

  @override
  String get catAlim => 'Alimentation';

  @override
  String get catAlimShort => 'Alimentation';

  @override
  String get catTransport => 'Transport';

  @override
  String get catLogement => 'Logement & factures';

  @override
  String get catLogementShort => 'Logement';

  @override
  String get catSante => 'Santé';

  @override
  String get catComm => 'Communication & Internet';

  @override
  String get catCommShort => 'Communic.';

  @override
  String get catCommChart => 'Communication';

  @override
  String get catLoisirs => 'Loisirs';

  @override
  String get catEpargne => 'Épargne';

  @override
  String get catAutre => 'Autres dépenses';

  @override
  String get catAutreShort => 'Autres';

  @override
  String get catSalaire => 'Salaires';

  @override
  String get catCommerce => 'Activités commerciales';

  @override
  String get catCommerceShort => 'Activités commerciales';

  @override
  String get catPresta => 'Prestations & services';

  @override
  String get catPrestaShort => 'Prestations';

  @override
  String get catComplem => 'Revenus complémentaires';

  @override
  String get catComplemShort => 'Revenus complém.';

  @override
  String get catAutrerec => 'Autres recettes';

  @override
  String get iconCart => 'Courses';

  @override
  String get iconCar => 'Véhicule';

  @override
  String get iconFuel => 'Carburant';

  @override
  String get iconHouse => 'Maison';

  @override
  String get iconUsers => 'Famille, tontine';

  @override
  String get iconSchool => 'École';

  @override
  String get iconHeart => 'Santé';

  @override
  String get iconGift => 'Cadeau, fête';

  @override
  String get iconShirt => 'Vêtements';

  @override
  String get iconWifi => 'Internet';

  @override
  String get iconPlay => 'Loisirs';

  @override
  String get iconLaptop => 'Matériel';

  @override
  String get iconBriefcase => 'Travail';

  @override
  String get iconStore => 'Commerce';

  @override
  String get iconWrench => 'Réparations';

  @override
  String get iconMoney => 'Argent';

  @override
  String get iconCoins => 'Épargne';

  @override
  String get iconShield => 'Assurance';

  @override
  String get colorTeal => 'Turquoise';

  @override
  String get colorNavy => 'Bleu nuit';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorRose => 'Rose';

  @override
  String get colorAmber => 'Ambre';

  @override
  String get colorGreen => 'Vert';

  @override
  String get colorSlate => 'Gris';

  @override
  String get tipLoisirs =>
      'Limitez les sorties à 2 par semaine pour tenir Loisirs dans son budget.';

  @override
  String get tipAlim =>
      'Faites les courses en une fois au marché en début de semaine.';

  @override
  String get tipTransport =>
      'Regroupez vos trajets ou privilégiez les transports partagés.';

  @override
  String get tipComm =>
      'Comparez les forfaits : un forfait mensuel revient moins cher que les recharges.';

  @override
  String get tipSante => 'Prévoyez une petite réserve Santé pour les imprévus.';

  @override
  String get tipAutre =>
      'Classez ces dépenses dans une vraie catégorie pour mieux les suivre.';

  @override
  String get errCategoryNameEmpty => 'Donnez un nom à la catégorie.';

  @override
  String get errCategoryNameLong => 'Nom trop long : 24 caractères au maximum.';

  @override
  String get errCategoryExists => 'Cette catégorie existe déjà.';

  @override
  String errCategoryLimit(int max) {
    return 'Vous avez atteint $max catégories personnelles. Archivez-en une d’abord.';
  }

  @override
  String goalDepositLabel(String goal) {
    return 'Versement · $goal';
  }

  @override
  String get today => 'Aujourd’hui';

  @override
  String get yesterday => 'Hier';

  @override
  String notifOverTitle(String name) {
    return '$name : budget dépassé (100 %)';
  }

  @override
  String notifOverBody(String spent, String cap, String over) {
    return '$spent / $cap · dépassement de $over';
  }

  @override
  String notif90Title(String name) {
    return '$name : 90 % atteint';
  }

  @override
  String notif70Title(String name) {
    return '$name : 70 % atteint';
  }

  @override
  String notifLeftBody(String left, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Il reste $left pour $_temp0';
  }

  @override
  String notifLeftPerDayBody(String left, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Il reste $left pour $_temp0, soit $perDay/jour';
  }

  @override
  String get notifReminderTitle => 'Rappel : vos opérations du jour';

  @override
  String get notifReminderBody =>
      'Avez-vous noté vos dépenses ? Cela prend 10 secondes.';

  @override
  String notifReportTitle(String ofMonth) {
    return 'Votre bilan $ofMonth est prêt';
  }

  @override
  String notifReportBody(String balance, int respected, int capped) {
    return 'Solde du mois $balance · $respected budgets sur $capped respectés';
  }

  @override
  String get sliceOther => 'Autres';

  @override
  String get deltaVsPrevWeek => 'vs sem. préc.';

  @override
  String deltaVsDate(String date) {
    return 'vs le $date';
  }

  @override
  String deltaVsYear(String year) {
    return 'vs $year';
  }

  @override
  String overBy(String amount) {
    return 'Dépassé de $amount';
  }

  @override
  String leftAmount(String amount) {
    return 'Reste $amount';
  }

  @override
  String statsWeekCaption(String from, String to) {
    return 'Dépenses du $from au $to';
  }

  @override
  String get statsWeekChart => 'Évolution quotidienne des dépenses';

  @override
  String get statsWeekNone => 'Aucune dépense cette semaine.';

  @override
  String statsWeekWeekend(String share) {
    return 'Le week-end concentre $share de vos dépenses de la semaine. ';
  }

  @override
  String statsTopItem(String name, String amount) {
    return '$name est votre premier poste ($amount).';
  }

  @override
  String get statsMonthAllOk => 'Tous vos budgets sont respectés à ce jour.';

  @override
  String statsMonthOver(String name, String amount) {
    return '$name dépasse déjà son budget de $amount.';
  }

  @override
  String statsMonthTransportGood(String name, String share, String ofMonth) {
    return ' Bonne nouvelle : $name est $share en dessous $ofMonth à la même date.';
  }

  @override
  String statsMonthCaption(String ofMonth) {
    return 'Dépenses $ofMonth (en cours)';
  }

  @override
  String get statsMonthChart => 'Évolution mensuelle des dépenses';

  @override
  String statsOverIn(String months) {
    return 'Dépassé en $months';
  }

  @override
  String monthsCount(int count) {
    return '$count mois';
  }

  @override
  String get statsYearNone =>
      'Aucune dépense enregistrée cette année pour l’instant.';

  @override
  String get statsYearFirst =>
      'Premier mois de suivi : le bilan annuel s’enrichira à chaque mois clôturé.';

  @override
  String statsYearPeak(String month, String amount) {
    return 'Votre mois le plus dépensier a été $month ($amount). Un objectif d’épargne dédié lisserait ce pic l’an prochain.';
  }

  @override
  String statsYearCaption(String year) {
    return 'Dépenses $year (à date)';
  }

  @override
  String get statsYearChart => 'Évolution par trimestre';

  @override
  String quarterShort(String n) {
    return 'T$n';
  }

  @override
  String csvTxHeader(String code) {
    return 'date;heure;type;categorie;sous_categorie;libelle;montant_$code;note';
  }

  @override
  String get csvExpense => 'depense';

  @override
  String get csvIncome => 'revenu';

  @override
  String csvBudgetHeader(String code) {
    return 'categorie;prevu_$code;realise_$code;ecart_$code;taux';
  }

  @override
  String get csvTotal => 'Total';

  @override
  String get csvStatsHeader => 'indicateur;valeur';

  @override
  String csvStatsIncome(String code) {
    return 'revenus_$code';
  }

  @override
  String csvStatsExpense(String code) {
    return 'depenses_$code';
  }

  @override
  String csvStatsBalance(String code) {
    return 'solde_$code';
  }

  @override
  String get csvStatsConsumption => 'taux_consommation';

  @override
  String csvStatsShare(String name) {
    return 'part_$name';
  }

  @override
  String get close => 'Fermer';

  @override
  String get back => 'Retour';

  @override
  String get pendingSync => 'En attente de synchro';

  @override
  String get navHome => 'Accueil';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navSavings => 'Épargne';

  @override
  String get navStats => 'Stats';

  @override
  String get addTransaction => 'Ajouter une opération';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get expense => 'Dépense';

  @override
  String get income => 'Revenu';

  @override
  String get catOpsNone =>
      'Aucune opération n’est classée dans cette catégorie pour le moment.';

  @override
  String catOpsFollow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ses $count opérations, son budget et ses statistiques suivront automatiquement.',
      one: 'Son opération, son budget et ses statistiques suivront automatiquement.',
    );
    return '$_temp0';
  }

  @override
  String get catRenameTitle => 'Renommer la catégorie ?';

  @override
  String get catSaveChangesTitle => 'Enregistrer les modifications ?';

  @override
  String get catRenameOpen => '« ';

  @override
  String get catRenameMiddle => ' » deviendra « ';

  @override
  String get catRenameClose => ' ».\n\n';

  @override
  String get catNewLook =>
      'La nouvelle icône et la nouvelle couleur seront utilisées partout.\n\n';

  @override
  String get rename => 'Renommer';

  @override
  String get catEditFailed => 'Modification impossible.';

  @override
  String get catNewTitle => 'Nouvelle catégorie';

  @override
  String get catEditTitle => 'Modifier la catégorie';

  @override
  String get catNameLabel => 'Nom de la catégorie';

  @override
  String get catNameHint => 'ex. Tontine, Scolarité, Famille';

  @override
  String get catIconLabel => 'Icône';

  @override
  String get catColorLabel => 'Couleur';

  @override
  String catPreview(String type) {
    return 'Aperçu · $type';
  }

  @override
  String get catCreate => 'Créer la catégorie';

  @override
  String get homeIncome => 'Revenus';

  @override
  String get homeExpenses => 'Dépenses';

  @override
  String get addIncomeHint => 'Ajouter un revenu';

  @override
  String get addExpenseHint => 'Ajouter une dépense';

  @override
  String get homeBalance => 'Solde disponible';

  @override
  String get homeBalanceSub => 'Revenus − dépenses';

  @override
  String homeWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets à surveiller',
      one: '1 budget à surveiller',
    );
    return '$_temp0';
  }

  @override
  String categoryOver(String name) {
    return '$name dépassé';
  }

  @override
  String get profileAndSettings => 'Profil et paramètres';

  @override
  String get hello => 'Bonjour,';

  @override
  String get showAmounts => 'Afficher les montants';

  @override
  String get hideAmounts => 'Masquer les montants';

  @override
  String get alerts => 'Alertes et notifications';

  @override
  String alertsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouvelles',
      one: '1 nouvelle',
    );
    return 'Alertes et notifications, $_temp0';
  }

  @override
  String budgetLeftOf(String month) {
    return 'Budget restant · $month';
  }

  @override
  String daysLeftBadge(String days) {
    return 'J-$days';
  }

  @override
  String get perDayBefore => 'soit environ ';

  @override
  String get perDayAfter => ' par jour';

  @override
  String consumed(String amount) {
    return ' consommé · $amount';
  }

  @override
  String planned(String amount) {
    return 'Prévu $amount';
  }

  @override
  String budgetOf(String month) {
    return 'Budget · $month';
  }

  @override
  String get noBudget => 'Aucun budget défini';

  @override
  String get noBudgetBody =>
      'Fixez votre budget du mois pour savoir chaque jour ce qu’il vous reste à dépenser.';

  @override
  String get setMyBudget => 'Définir mon budget';

  @override
  String get latestTransactions => 'Dernières opérations';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get noTransactions => 'Aucune opération';

  @override
  String get validate => 'Valider';

  @override
  String get txDateHelp => 'Date de l’opération';

  @override
  String savedExpenseSnack(String amount) {
    return 'Dépense de $amount enregistrée';
  }

  @override
  String savedIncomeSnack(String amount) {
    return 'Revenu de $amount enregistré';
  }

  @override
  String get hintIncome => 'Ajouté au solde disponible du mois';

  @override
  String hintAlreadyOver(String amount) {
    return 'Budget déjà dépassé de $amount';
  }

  @override
  String get hintReached => 'Budget de la catégorie déjà atteint';

  @override
  String hintWillExceed(String amount) {
    return 'Dépassera le budget de $amount';
  }

  @override
  String hintAlert90(String amount) {
    return 'Alerte 90 % · reste ensuite $amount';
  }

  @override
  String hintAlert70(String amount) {
    return 'Alerte 70 % · reste ensuite $amount';
  }

  @override
  String hintLeftIn(String amount, String name) {
    return 'Reste ensuite $amount en $name';
  }

  @override
  String get newTransaction => 'Nouvelle opération';

  @override
  String get pickOtherDate => 'Choisir une autre date';

  @override
  String get noteHint => 'Ajouter une note (facultatif)';

  @override
  String get keyErase => 'Effacer';

  @override
  String get keyThreeZeros => 'Trois zéros';

  @override
  String get keyDecimal => 'Virgule';

  @override
  String get saveExpense => 'Enregistrer la dépense';

  @override
  String get saveIncome => 'Enregistrer le revenu';

  @override
  String get savedOffline =>
      'Enregistrée même hors connexion, synchronisée ensuite';

  @override
  String get createCategory => 'Créer une nouvelle catégorie';

  @override
  String get newShort => 'Nouvelle';

  @override
  String get allAllocated => 'Tout est réparti';

  @override
  String leftToAllocate(String amount) {
    return 'Reste $amount à répartir';
  }

  @override
  String overAllocated(String amount) {
    return 'Dépasse de $amount';
  }

  @override
  String budgetMonthTitle(String ofMonth) {
    return 'Budget $ofMonth';
  }

  @override
  String get globalBudgetOfMonth => 'Budget global du mois';

  @override
  String decreaseGlobal(String amount) {
    return 'Diminuer le budget global de $amount';
  }

  @override
  String increaseGlobal(String amount) {
    return 'Augmenter le budget global de $amount';
  }

  @override
  String get typeGlobal => 'Saisir le budget global';

  @override
  String monthIncomeUnbudgeted(String income, String rest) {
    return 'Revenus du mois : $income · non budgété : $rest';
  }

  @override
  String get allocatedLabel => 'Réparti : ';

  @override
  String get capsTitle => 'Plafonds par catégorie';

  @override
  String get tapToType => 'touchez un montant pour le saisir';

  @override
  String spentAmount(String amount) {
    return 'Réalisé $amount';
  }

  @override
  String decreaseCategory(String name) {
    return 'Diminuer $name';
  }

  @override
  String increaseCategory(String name) {
    return 'Augmenter $name';
  }

  @override
  String typeCap(String name) {
    return 'Saisir le plafond $name';
  }

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get repeatMonthly => 'Reconduire chaque mois';

  @override
  String get repeatMonthlySub =>
      'Les mêmes plafonds seront proposés le mois prochain';

  @override
  String get saveBudget => 'Enregistrer le budget';

  @override
  String budgetSavedSnack(String amount) {
    return 'Budget enregistré : $amount';
  }

  @override
  String get setMonthBudget => 'Définir le budget du mois';

  @override
  String get prevMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get currentMonth => 'Mois en cours';

  @override
  String get archivedMonth => 'Mois archivé · consultation';

  @override
  String get setBudgetCardTitle => 'Définissez votre budget du mois';

  @override
  String get setBudgetCardSub =>
      'Fixez vos plafonds pour être alerté à 70, 90 et 100 %';

  @override
  String get spentThisMonth => 'Réalisé ce mois';

  @override
  String get spent => 'Réalisé';

  @override
  String ofPlanned(String amount) {
    return 'sur $amount prévus';
  }

  @override
  String dayMarker(String share) {
    return 'Repère du jour : $share du mois écoulé';
  }

  @override
  String filterAll(int count) {
    return 'Tous ($count)';
  }

  @override
  String filterWatch(int count) {
    return 'À surveiller ($count)';
  }

  @override
  String get filterOk => 'Dans les clous';

  @override
  String get categoryHeader => 'Catégorie · réalisé / prévu';

  @override
  String inCurrency(String unit) {
    return 'en $unit';
  }

  @override
  String get noCategoryInFilter => 'Aucune catégorie dans ce filtre.';

  @override
  String reportAvailable(String ofMonth) {
    return 'Bilan $ofMonth disponible';
  }

  @override
  String categoriesWithinBudget(int respected, int capped) {
    return '$respected catégories sur $capped dans le budget';
  }

  @override
  String ringLabel(String share) {
    return '$share du budget mensuel consommé';
  }

  @override
  String get statusFixedPaid => 'Charge fixe · payée';

  @override
  String statusOver(String amount) {
    return 'Dépassé de $amount · alerte 100 %';
  }

  @override
  String statusWarn90(String amount) {
    return 'Reste $amount · alerte 90 %';
  }

  @override
  String statusWarn70(String amount) {
    return 'Reste $amount · alerte 70 %';
  }

  @override
  String statusOk(String amount, String share) {
    return 'Reste $amount · $share';
  }

  @override
  String ofAmount(String amount) {
    return 'sur $amount';
  }

  @override
  String get createGoal => 'Créer un objectif';

  @override
  String get totalSaved => 'Total épargné';

  @override
  String savedInMonth(String amount, String month) {
    return '$amount mis de côté en $month';
  }

  @override
  String get noSavingsCap => 'Aucun plafond Épargne dans le budget du mois';

  @override
  String savingsCapProgress(String saved, String cap) {
    return 'Catégorie Épargne du budget : $saved / $cap prévus';
  }

  @override
  String tipMargin(String amount) {
    return 'Vous avez $amount de marge ce mois-ci. ';
  }

  @override
  String tipPutAside(String amount, String goal) {
    return 'Mettre $amount de côté pour « $goal » ?';
  }

  @override
  String get later => 'Plus tard';

  @override
  String saveAmount(String amount) {
    return 'Épargner $amount';
  }

  @override
  String get myGoals => 'Mes objectifs';

  @override
  String get noGoals => 'Aucun objectif pour l’instant';

  @override
  String get noGoalsBody =>
      'Fonds de sécurité, rentrée scolaire, équipement… Fixez un montant et suivez votre progression.';

  @override
  String get goalReached => 'Objectif atteint, bravo !';

  @override
  String goalPerMonthBy(String amount, String when) {
    return 'Mettre $amount/mois pour être prêt en $when';
  }

  @override
  String goalStillToSave(String amount) {
    return 'Encore $amount à mettre de côté';
  }

  @override
  String goalAtMonthly(String amount, String when) {
    return 'À $amount/mois : atteint en $when';
  }

  @override
  String goalSavedOf(String saved, String target) {
    return '$saved sur $target';
  }

  @override
  String addToGoal(String amount, String goal) {
    return 'Ajouter $amount à $goal';
  }

  @override
  String get goalNameMissing => 'Donnez un nom à votre objectif.';

  @override
  String get goalTargetMissing => 'Indiquez le montant à atteindre.';

  @override
  String goalCreatedSnack(String name) {
    return 'Objectif « $name » créé';
  }

  @override
  String get newGoal => 'Nouvel objectif';

  @override
  String goalStyleLabel(String name) {
    return 'Icône $name';
  }

  @override
  String get goalStyleSecu => 'sécurité';

  @override
  String get goalStyleEcole => 'école';

  @override
  String get goalStylePc => 'ordinateur';

  @override
  String get goalStyleMaison => 'maison';

  @override
  String get goalStyleAuto => 'voiture';

  @override
  String get goalStyleSante => 'santé';

  @override
  String get goalName => 'Nom de l’objectif';

  @override
  String get goalNameHint => 'ex. Fonds de sécurité';

  @override
  String get goalTarget => 'Montant à atteindre';

  @override
  String exampleAmount(String amount) {
    return 'ex. $amount';
  }

  @override
  String get planMonthly => 'Montant par mois';

  @override
  String get planDated => 'Date à atteindre';

  @override
  String get monthlyOptional => 'Je mets de côté chaque mois (facultatif)';

  @override
  String get monthEarlier => 'Un mois plus tôt';

  @override
  String get monthLater => 'Un mois plus tard';

  @override
  String inMonths(int count) {
    return 'dans $count mois';
  }

  @override
  String get createTheGoal => 'Créer l’objectif';

  @override
  String get statistics => 'Statistiques';

  @override
  String get exportAndArchives => 'Exporter et archives';

  @override
  String get periodWeek => 'Semaine';

  @override
  String get periodMonth => 'Mois';

  @override
  String get periodYear => 'Année';

  @override
  String get incomeVsExpenses => 'Revenus vs dépenses';

  @override
  String get periodBalance => 'Solde de la période';

  @override
  String get byCategory => 'Répartition par catégorie';

  @override
  String get noExpenseInPeriod => 'Aucune dépense sur la période.';

  @override
  String get budgetOverruns => 'Dépassements de budget';

  @override
  String get noBudgetAlert => 'Aucun budget en alerte, bravo !';

  @override
  String get financialHistory => 'Historique financier';

  @override
  String get financialHistorySub => 'Toutes les opérations, mois par mois';

  @override
  String tipScheduleSaving(String amount) {
    return 'Programmez $amount d’épargne le 1er de chaque mois.';
  }

  @override
  String get tipAllKept =>
      'Tous vos budgets sont respectés : pensez à augmenter votre épargne.';

  @override
  String reportTitle(String ofMonth) {
    return 'Bilan $ofMonth';
  }

  @override
  String get exportReport => 'Exporter le bilan';

  @override
  String monthClosed(String month, String year) {
    return '$month $year · mois clôturé';
  }

  @override
  String get positive => 'Positif';

  @override
  String get negative => 'Négatif';

  @override
  String get youHadLeft => 'Il vous est resté';

  @override
  String get youOverspent => 'Vous avez dépensé de plus';

  @override
  String shareOfIncome(String share) {
    return 'soit $share de vos revenus du mois';
  }

  @override
  String get qEarned => 'Combien ai-je gagné ?';

  @override
  String get qSpent => 'Combien ai-je dépensé ?';

  @override
  String get noBudgetThatMonth => 'Aucun budget défini ce mois-là';

  @override
  String shareOfPlanned(String share, String amount) {
    return '$share du budget prévu ($amount)';
  }

  @override
  String get qLeft => 'Combien me reste-t-il ?';

  @override
  String ofWhichSaved(String amount) {
    return 'dont $amount déjà mis en épargne';
  }

  @override
  String get qWhere => 'Où est-ce que je dépense le plus ?';

  @override
  String get qBudget => 'Est-ce que je respecte mon budget ?';

  @override
  String get noOverrunThatMonth => 'Aucun dépassement ce mois-là. Bravo !';

  @override
  String get overrunsLabel => 'Dépassements : ';

  @override
  String get listAnd => ' et ';

  @override
  String get qImprove => 'Comment puis-je m’améliorer ?';

  @override
  String seeMyBudget(String ofMonth) {
    return 'Voir mon budget $ofMonth';
  }

  @override
  String get monthReport => 'Bilan du mois';

  @override
  String get noReportYet => 'Pas encore de bilan';

  @override
  String get noReportYetBody =>
      'Votre premier bilan sera prêt le 1er du mois prochain, avec les réponses aux 6 questions sur votre mois.';

  @override
  String get allCategories => 'Toutes les catégories';

  @override
  String get history => 'Historique';

  @override
  String get exportCsv => 'Exporter les transactions en CSV';

  @override
  String get searchHint => 'Rechercher une opération, une note…';

  @override
  String get filterEverything => 'Tout';

  @override
  String get category => 'Catégorie';

  @override
  String get balance => 'Solde';

  @override
  String get noSearchResult =>
      'Aucune opération ne correspond à votre recherche.';

  @override
  String get alertsTitle => 'Alertes';

  @override
  String get markAllRead => 'Tout lire';

  @override
  String get dailyReminder => 'Rappel quotidien';

  @override
  String get dailyReminderSub =>
      'Chaque soir à 20:00 pour saisir vos opérations';

  @override
  String get alertWhenReaches => 'Alerter quand une catégorie atteint';

  @override
  String get noAlerts => 'Aucune alerte pour le moment.';

  @override
  String get unread => 'Non lue';

  @override
  String get exportTxTitle => 'Transactions';

  @override
  String get exportTxSub =>
      'Toutes les opérations : date, catégorie, sous-catégorie, montant, note';

  @override
  String get exportBudgetTitle => 'Budget prévu / réalisé';

  @override
  String get exportBudgetSub =>
      'Plafonds, dépenses réelles et écarts par catégorie (Excel)';

  @override
  String get exportStatsTitle => 'Statistiques mensuelles';

  @override
  String get exportStatsSub => 'Graphiques, répartition et bilan du mois';

  @override
  String get exportStatsFile => 'statistiques';

  @override
  String linesCopied(String file, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes copiées',
      one: '1 ligne copiée',
    );
    return '$file · $_temp0';
  }

  @override
  String get exportTitle => 'Export & archives';

  @override
  String get period => 'Période';

  @override
  String get whatToExport => 'Que voulez-vous exporter ?';

  @override
  String exportAs(String format) {
    return 'Exporter en $format';
  }

  @override
  String fileReady(String detail) {
    return 'Fichier prêt : $detail';
  }

  @override
  String get archivedMonths => 'Mois archivés';

  @override
  String get readOnly => 'Consultation seule';

  @override
  String get allBudgetsKept => 'Tous les budgets respectés';

  @override
  String budgetsKept(int respected, int capped) {
    return '$respected budgets sur $capped respectés';
  }

  @override
  String get archiveNote =>
      'Chaque mois est archivé automatiquement à sa clôture et reste consultable à tout moment.';

  @override
  String catCreatedSnack(String name) {
    return 'Catégorie « $name » créée';
  }

  @override
  String get myCategories => 'Mes catégories';

  @override
  String get myCategoriesIntro =>
      'Ajoutez vos propres catégories : tontine, scolarité, famille… Elles apparaissent dans la saisie, les budgets et les statistiques.';

  @override
  String myCategoriesCount(int count) {
    return 'Mes catégories ($count)';
  }

  @override
  String get noCustomYet =>
      'Aucune pour le moment. Touchez « Nouvelle catégorie » pour commencer.';

  @override
  String get archivedGroup => 'Archivées · gardées dans l’historique';

  @override
  String get baseCategories => 'Catégories de base · communes à tous';

  @override
  String opsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations',
      one: '1 opération',
      zero: 'aucune opération',
    );
    return '$_temp0';
  }

  @override
  String get activeNameTaken => 'Une catégorie active porte déjà ce nom.';

  @override
  String catRestoredSnack(String name) {
    return '« $name » est de nouveau proposée';
  }

  @override
  String catArchivedSnack(String name) {
    return '« $name » archivée. Ses opérations restent dans l’historique.';
  }

  @override
  String renameNamed(String name) {
    return 'Renommer $name';
  }

  @override
  String catSavedSnack(String name) {
    return 'Catégorie « $name » enregistrée';
  }

  @override
  String get restore => 'Restaurer';

  @override
  String get archive => 'Archiver';

  @override
  String get authGoogleNoIdentity =>
      'Google n’a pas renvoyé d’identité. Réessayez.';

  @override
  String authGoogleFailed(String code) {
    return 'Connexion Google impossible ($code). Réessayez.';
  }

  @override
  String get authInvalidEmail => 'Cette adresse e-mail n’est pas valide.';

  @override
  String get authUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get authWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authEmailInUse =>
      'Un compte existe déjà avec cet e-mail. Connectez-vous.';

  @override
  String get authWeakPassword =>
      'Mot de passe trop faible : au moins 6 caractères.';

  @override
  String get authOtherMethod =>
      'Cet e-mail est déjà utilisé avec une autre méthode de connexion.';

  @override
  String get authTooMany =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get authNetwork =>
      'Pas de connexion Internet. La première connexion nécessite le réseau.';

  @override
  String get authNotEnabled => 'Cette méthode de connexion n’est pas activée.';

  @override
  String authUnknown(String code) {
    return 'Connexion impossible ($code). Réessayez.';
  }

  @override
  String get tagline => 'Votre argent, enfin clair.';

  @override
  String get continueGoogle => 'Continuer avec Google';

  @override
  String get continueEmail => 'Continuer avec l’e-mail';

  @override
  String get haveAccount => 'Déjà un compte ?';

  @override
  String get signIn => 'Se connecter';

  @override
  String get fillSignUp =>
      'Renseignez votre nom, votre e-mail et un mot de passe.';

  @override
  String get fillSignIn => 'Renseignez votre e-mail et votre mot de passe.';

  @override
  String get passwordTooShort =>
      'Mot de passe trop court : au moins 6 caractères.';

  @override
  String get emailFirst =>
      'Saisissez d’abord votre e-mail, puis touchez « Oublié ? ».';

  @override
  String resetSent(String email) {
    return 'Lien de réinitialisation envoyé à $email';
  }

  @override
  String get createYourAccount => 'Créez votre compte';

  @override
  String get welcomeBack => 'Bon retour !';

  @override
  String get signUpSub => 'C’est gratuit et prend moins d’une minute.';

  @override
  String get signInSub => 'Connectez-vous pour retrouver votre budget.';

  @override
  String get yourName => 'Votre nom';

  @override
  String get nameHint => 'ex. Awa Koné';

  @override
  String get email => 'E-mail';

  @override
  String get emailHint => 'ex. awa@exemple.ci';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgot => 'Oublié ?';

  @override
  String get passwordHintNew => 'Au moins 6 caractères';

  @override
  String get passwordHint => 'Votre mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get createAnAccount => 'Créer un compte';

  @override
  String get ob1Title => 'Votre argent, enfin clair';

  @override
  String get ob1Body =>
      'D’un coup d’œil, voyez combien vous avez gagné, dépensé, et surtout combien il vous reste pour finir le mois.';

  @override
  String get ob1Art =>
      'Un portefeuille avec des billets et des pièces, et la jauge de ce qu’il vous reste';

  @override
  String get ob2Title => 'Une dépense, 3 touches';

  @override
  String get ob2Body =>
      'Notez chaque dépense au moment où vous la faites : taxi, marché, recharge… En quelques secondes.';

  @override
  String get ob2Art =>
      'Un téléphone avec le bouton plus, le montant et les catégories taxi, marché et recharge';

  @override
  String get ob3Title => 'Fixez vos limites, on veille';

  @override
  String get ob3Body =>
      'Donnez un montant à chaque catégorie. L’app vous prévient à 70 %, 90 % et 100 %, avant qu’il ne soit trop tard.';

  @override
  String get ob3Art =>
      'Une jauge avec les seuils 70, 90 et 100 pour cent, et une cloche d’alerte';

  @override
  String get ob4Title => 'Mettez de côté pour vos projets';

  @override
  String get ob4Body =>
      'Créez un objectif, l’app calcule combien épargner chaque mois. Votre compte démarre vide : tout ce que vous verrez sera à vous.';

  @override
  String get ob4Art =>
      'Une pièce tombe dans un bocal d’épargne, entouré de projets : maison, études, sécurité, voiture';

  @override
  String get previousStep => 'Étape précédente';

  @override
  String get skip => 'Passer';

  @override
  String get createFreeAccount => 'Créer mon compte gratuit';

  @override
  String get iHaveAccount => 'J’ai déjà un compte';

  @override
  String get next => 'Suivant';

  @override
  String get offlineNote =>
      'Pas de réseau ? Notez quand même : tout se synchronise dès le retour d’Internet.';

  @override
  String stepOfUpper(int n, int total) {
    return 'ÉTAPE $n SUR $total';
  }

  @override
  String stepOf(int n, int total) {
    return 'Étape $n sur $total';
  }

  @override
  String get currency => 'Devise';

  @override
  String get currencyTitle => 'Choisir la devise';

  @override
  String get currencySub =>
      'Une seule devise par compte. Les montants ne sont pas convertis.';

  @override
  String get currencySearch => 'Rechercher : euro, XOF, dollar…';

  @override
  String get currencyNoResult => 'Aucune devise ne correspond.';

  @override
  String currencyConfirmTitle(String name) {
    return 'Passer en $name ?';
  }

  @override
  String currencyConfirmBody(String before, String after) {
    return 'Les montants déjà saisis ne sont pas convertis : $before deviendra $after. Changez de devise seulement si vous vous êtes trompé ou si vous recommencez votre suivi.';
  }

  @override
  String get change => 'Changer';

  @override
  String currencyChangedSnack(String name) {
    return 'Devise : $name';
  }

  @override
  String get language => 'Langue';

  @override
  String get languageTitle => 'Choisir la langue';

  @override
  String get languageDevice => 'Langue du téléphone';

  @override
  String languageDeviceSub(String name) {
    return 'Actuellement : $name';
  }

  @override
  String languageAuto(String name) {
    return 'Automatique · $name';
  }

  @override
  String get langFr => 'Français';

  @override
  String get langEn => 'English';

  @override
  String comingSoon(String what) {
    return '$what : bientôt disponible';
  }

  @override
  String get profileTitle => 'Profil & paramètres';

  @override
  String get editProfile => 'Modification du profil';

  @override
  String get edit => 'Modifier';

  @override
  String get dataSynced => 'Données synchronisées';

  @override
  String get syncPending => 'Synchro en attente';

  @override
  String get syncConnecting => 'Connexion au cloud en cours…';

  @override
  String get upToDateNow => 'À jour · à l’instant';

  @override
  String upToDateMinutes(int minutes) {
    return 'À jour · il y a $minutes min';
  }

  @override
  String upToDateAt(String date, String time) {
    return 'À jour · le $date à $time';
  }

  @override
  String pendingOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations saisies hors ligne',
      one: '1 opération saisie hors ligne',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Synchroniser';

  @override
  String get preferences => 'Préférences';

  @override
  String customCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories personnelles',
      one: '1 catégorie personnelle',
      zero: 'Créer vos propres catégories',
    );
    return '$_temp0';
  }

  @override
  String get monthStart => 'Début du mois budgétaire';

  @override
  String get monthStartSub => 'Le 1er de chaque mois';

  @override
  String get monthStartShort => 'Début du mois';

  @override
  String get dailyReminderAt => 'Tous les jours à 20:00';

  @override
  String get budgetAlerts => 'Alertes de budget';

  @override
  String get disabled => 'Désactivées';

  @override
  String alertsAtThresholds(String list) {
    return 'À $list % d’une catégorie';
  }

  @override
  String get monthEndReport => 'Bilan de fin de mois';

  @override
  String get monthEndReportSub => 'Envoyé le 1er du mois suivant';

  @override
  String get data => 'Données';

  @override
  String get autoBackup => 'Sauvegarde automatique';

  @override
  String get autoBackupSub => 'Copie chiffrée dans le cloud';

  @override
  String get offlineMode => 'Mode hors connexion';

  @override
  String get offlineModeSub => 'Saisie et consultation sans Internet';

  @override
  String get offlineAlwaysOn =>
      'Toujours actif : vos saisies hors ligne sont envoyées dès le retour du réseau.';

  @override
  String get exportSub => 'CSV, Excel, PDF · mois archivés';

  @override
  String get security => 'Sécurité';

  @override
  String get appLock => 'Verrouillage de l’app';

  @override
  String get appLockSub => 'Empreinte ou code PIN à l’ouverture';

  @override
  String get hideOnStart => 'Masquer les montants à l’ouverture';

  @override
  String get hideOnStartSub => 'Comme le bouton œil de l’accueil';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get changePasswordSub => 'Recevoir un lien par e-mail';

  @override
  String get passwordChangeShort => 'Changement de mot de passe';

  @override
  String linkSent(String email) {
    return 'Lien envoyé à $email';
  }

  @override
  String get signOut => 'Se déconnecter';

  @override
  String versionSuffix(String version) {
    return ' · version $version';
  }

  @override
  String copyright(String year) {
    return '© $year Obité Franck · Développeur mobile Flutter';
  }

  @override
  String amountTooHigh(String max) {
    return 'Montant trop élevé : $max au maximum.';
  }

  @override
  String depositConfirmTitle(String amount) {
    return 'Verser $amount ?';
  }

  @override
  String depositConfirmBody(String amount, String goal) {
    return '$amount seront mis de côté pour « $goal » et comptés dans la catégorie Épargne de ce mois.';
  }

  @override
  String get deposit => 'Verser';

  @override
  String depositDoneSnack(String amount, String goal) {
    return '$amount versés sur « $goal »';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get depositUndoneSnack => 'Versement annulé';

  @override
  String get goalActionsHint => 'Touchez pour gérer l’objectif';

  @override
  String get depositAmount => 'Verser un montant';

  @override
  String get depositAmountSub => 'Le montant exact de votre choix';

  @override
  String depositTo(String goal) {
    return 'Verser sur « $goal »';
  }

  @override
  String get withdrawAmount => 'Retirer un montant';

  @override
  String get withdrawAmountSub =>
      'Argent utilisé, ou correction du total épargné';

  @override
  String withdrawFrom(String goal) {
    return 'Retirer de « $goal »';
  }

  @override
  String get withdrawMessage =>
      'Le total épargné diminue. Vos versements restent dans l’historique : pour annuler un versement fait par erreur, supprimez-le plutôt dans l’Historique.';

  @override
  String get withdraw => 'Retirer';

  @override
  String withdrawDoneSnack(String amount, String goal) {
    return '$amount retirés de « $goal »';
  }

  @override
  String get editGoal => 'Modifier l’objectif';

  @override
  String get editGoalSub => 'Nom, montant à atteindre, rythme, icône';

  @override
  String get deleteGoal => 'Supprimer l’objectif';

  @override
  String get deleteGoalSub => 'Les versements restent dans l’historique';

  @override
  String deleteGoalTitle(String goal) {
    return 'Supprimer « $goal » ?';
  }

  @override
  String get deleteGoalBody =>
      'L’objectif disparaît. Ses versements restent dans l’historique et dans la catégorie Épargne.';

  @override
  String get delete => 'Supprimer';

  @override
  String goalDeletedSnack(String goal) {
    return 'Objectif « $goal » supprimé';
  }

  @override
  String goalSavedSnack(String goal) {
    return 'Objectif « $goal » enregistré';
  }

  @override
  String get txDetails => 'Détail de l’opération';

  @override
  String txDepositTo(String goal) {
    return 'Versement sur l’objectif « $goal »';
  }

  @override
  String txNote(String note) {
    return 'Note : $note';
  }

  @override
  String get deleteTx => 'Supprimer l’opération';

  @override
  String get deleteTxTitle => 'Supprimer cette opération ?';

  @override
  String deleteTxBody(String label, String amount) {
    return '« $label » ($amount) sera retirée de vos comptes, de vos budgets et de vos statistiques.';
  }

  @override
  String deleteTxGoalBody(String goal, String amount) {
    return 'Le total épargné de « $goal » diminuera aussi de $amount.';
  }

  @override
  String get txDeletedSnack => 'Opération supprimée';

  @override
  String get orSeparator => 'ou';

  @override
  String get editTx => 'Modifier l’opération';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get txUpdatedSnack => 'Opération modifiée';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get loginSub => 'Ravi de vous revoir !';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String statusSavingLeft(String amount, String percent) {
    return 'Encore $amount à mettre de côté · $percent';
  }

  @override
  String get statusSavingDone => 'Objectif d’épargne atteint · bravo !';

  @override
  String statusSavingBeyond(String amount) {
    return 'Objectif dépassé de $amount · bravo !';
  }

  @override
  String hintSavingLeft(String amount) {
    return 'Encore $amount pour votre épargne du mois';
  }

  @override
  String get hintSavingDone => 'Épargne du mois atteinte, bravo !';

  @override
  String get txGoalLabel => 'Objectif d’épargne';

  @override
  String get optional => 'facultatif';

  @override
  String get txGoalHelp =>
      'Choisissez un objectif pour y ajouter ce montant, ou épargnez librement.';

  @override
  String get txGoalNoneYet =>
      'Vous n’avez pas encore d’objectif. Créez-en un si vous voulez, ou épargnez librement.';

  @override
  String get txGoalNone => 'Aucun';

  @override
  String get budgetRowAddHint => 'ajouter une opération dans cette catégorie';

  @override
  String get budgetRowHistoryHint => 'voir les opérations de cette catégorie';

  @override
  String get errSubcategoryNameEmpty => 'Donnez un nom à la sous-catégorie.';

  @override
  String get errSubcategoryExists => 'Cette sous-catégorie existe déjà.';

  @override
  String errSubcategoryLimit(int count) {
    return '$count sous-catégories au maximum par catégorie.';
  }

  @override
  String get subLabel => 'Sous-catégorie';

  @override
  String get subNone => 'Aucune';

  @override
  String get subNewShort => 'Nouvelle';

  @override
  String get subAddLink => 'Ajouter une sous-catégorie (facultatif)';

  @override
  String subNewTitle(String category) {
    return 'Nouvelle sous-catégorie · $category';
  }

  @override
  String get subRenameTitle => 'Renommer la sous-catégorie';

  @override
  String get subNameHint => 'ex. Travail, Église, Cours de violon';

  @override
  String get subAddConfirm => 'Ajouter';

  @override
  String subSheetTitle(String category) {
    return 'Sous-catégories · $category';
  }

  @override
  String get subSheetHelp =>
      'Facultatives, elles détaillent où part l’argent de la catégorie. Le budget reste celui de la catégorie.';

  @override
  String get subNoneYet => 'Aucune sous-catégorie pour l’instant.';

  @override
  String get subAdd => 'Ajouter une sous-catégorie';

  @override
  String get subArchived => 'Archivée';

  @override
  String subArchivedSnack(String name) {
    return '« $name » archivée';
  }

  @override
  String get subSectionTitle => 'Sous-catégories';

  @override
  String get subSectionHelp =>
      'Touchez une catégorie pour détailler ses opérations (ex. Transport › Travail, Église).';

  @override
  String subCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-catégories',
      one: '1 sous-catégorie',
      zero: 'Aucune sous-catégorie',
    );
    return '$_temp0';
  }

  @override
  String get subAll => 'Toutes';

  @override
  String get subWithout => 'Sans sous-catégorie';

  @override
  String subSplitTitle(String category) {
    return 'Répartition · $category';
  }

  @override
  String csvStatsSubShare(String category, String subcategory) {
    return 'part_${category}_$subcategory';
  }

  @override
  String get statsBySubcategory => 'Détail par sous-catégorie';

  @override
  String statsSubCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-catégories',
      one: '1 sous-catégorie',
    );
    return '$_temp0';
  }
}
