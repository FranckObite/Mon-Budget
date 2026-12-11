// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mon Budget';

  @override
  String get catAlim => 'Food & groceries';

  @override
  String get catAlimShort => 'Food';

  @override
  String get catTransport => 'Transport';

  @override
  String get catLogement => 'Housing & bills';

  @override
  String get catLogementShort => 'Housing';

  @override
  String get catSante => 'Health';

  @override
  String get catComm => 'Phone & internet';

  @override
  String get catCommShort => 'Phone';

  @override
  String get catCommChart => 'Phone & internet';

  @override
  String get catLoisirs => 'Leisure';

  @override
  String get catEpargne => 'Savings';

  @override
  String get catAutre => 'Other expenses';

  @override
  String get catAutreShort => 'Other';

  @override
  String get catSalaire => 'Salary';

  @override
  String get catCommerce => 'Business income';

  @override
  String get catCommerceShort => 'Business';

  @override
  String get catPresta => 'Services & freelance';

  @override
  String get catPrestaShort => 'Services';

  @override
  String get catComplem => 'Extra income';

  @override
  String get catComplemShort => 'Extra income';

  @override
  String get catAutrerec => 'Other income';

  @override
  String get iconCart => 'Shopping';

  @override
  String get iconCar => 'Vehicle';

  @override
  String get iconFuel => 'Fuel';

  @override
  String get iconHouse => 'Home';

  @override
  String get iconUsers => 'Family, savings club';

  @override
  String get iconSchool => 'School';

  @override
  String get iconHeart => 'Health';

  @override
  String get iconGift => 'Gift, party';

  @override
  String get iconShirt => 'Clothes';

  @override
  String get iconWifi => 'Internet';

  @override
  String get iconPlay => 'Leisure';

  @override
  String get iconLaptop => 'Equipment';

  @override
  String get iconBriefcase => 'Work';

  @override
  String get iconStore => 'Business';

  @override
  String get iconWrench => 'Repairs';

  @override
  String get iconMoney => 'Money';

  @override
  String get iconCoins => 'Savings';

  @override
  String get iconShield => 'Insurance';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorNavy => 'Navy';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorViolet => 'Purple';

  @override
  String get colorRose => 'Pink';

  @override
  String get colorAmber => 'Amber';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorSlate => 'Grey';

  @override
  String get tipLoisirs =>
      'Keep outings to 2 a week to hold Leisure within its budget.';

  @override
  String get tipAlim =>
      'Do your grocery shopping in one go at the start of the week.';

  @override
  String get tipTransport => 'Group your trips or prefer shared transport.';

  @override
  String get tipComm =>
      'Compare plans: a monthly plan costs less than top-ups.';

  @override
  String get tipSante => 'Keep a small Health reserve for the unexpected.';

  @override
  String get tipAutre =>
      'File these expenses under a real category to track them better.';

  @override
  String get errCategoryNameEmpty => 'Give the category a name.';

  @override
  String get errCategoryNameLong => 'Name too long: 24 characters max.';

  @override
  String get errCategoryExists => 'This category already exists.';

  @override
  String errCategoryLimit(int max) {
    return 'You have reached $max personal categories. Archive one first.';
  }

  @override
  String goalDepositLabel(String goal) {
    return 'Deposit · $goal';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String notifOverTitle(String name) {
    return '$name: budget exceeded (100%)';
  }

  @override
  String notifOverBody(String spent, String cap, String over) {
    return '$spent / $cap · $over over';
  }

  @override
  String notif90Title(String name) {
    return '$name: 90% reached';
  }

  @override
  String notif70Title(String name) {
    return '$name: 70% reached';
  }

  @override
  String notifLeftBody(String left, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$left left for $_temp0';
  }

  @override
  String notifLeftPerDayBody(String left, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$left left for $_temp0, i.e. $perDay/day';
  }

  @override
  String get notifReminderTitle => 'Reminder: today’s transactions';

  @override
  String get notifReminderBody =>
      'Have you logged your expenses? It takes 10 seconds.';

  @override
  String notifReportTitle(String ofMonth) {
    return 'Your $ofMonth report is ready';
  }

  @override
  String notifReportBody(String balance, int respected, int capped) {
    return 'Month balance $balance · $respected of $capped budgets kept';
  }

  @override
  String get sliceOther => 'Other';

  @override
  String get deltaVsPrevWeek => 'vs last week';

  @override
  String deltaVsDate(String date) {
    return 'vs $date';
  }

  @override
  String deltaVsYear(String year) {
    return 'vs $year';
  }

  @override
  String overBy(String amount) {
    return '$amount over';
  }

  @override
  String leftAmount(String amount) {
    return '$amount left';
  }

  @override
  String statsWeekCaption(String from, String to) {
    return 'Expenses from $from to $to';
  }

  @override
  String get statsWeekChart => 'Daily spending';

  @override
  String get statsWeekNone => 'No expenses this week.';

  @override
  String statsWeekWeekend(String share) {
    return 'The weekend accounts for $share of this week’s spending. ';
  }

  @override
  String statsTopItem(String name, String amount) {
    return '$name is your biggest item ($amount).';
  }

  @override
  String get statsMonthAllOk => 'All your budgets are on track so far.';

  @override
  String statsMonthOver(String name, String amount) {
    return '$name is already $amount over budget.';
  }

  @override
  String statsMonthTransportGood(String name, String share, String ofMonth) {
    return ' Good news: $name is $share lower than in $ofMonth at the same date.';
  }

  @override
  String statsMonthCaption(String ofMonth) {
    return '$ofMonth expenses (so far)';
  }

  @override
  String get statsMonthChart => 'Monthly spending';

  @override
  String statsOverIn(String months) {
    return 'Over in $months';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get statsYearNone => 'No expenses recorded this year yet.';

  @override
  String get statsYearFirst =>
      'First month of tracking: the yearly review will grow with each closed month.';

  @override
  String statsYearPeak(String month, String amount) {
    return 'Your biggest spending month was $month ($amount). A dedicated savings goal would smooth this peak next year.';
  }

  @override
  String statsYearCaption(String year) {
    return '$year expenses (to date)';
  }

  @override
  String get statsYearChart => 'By quarter';

  @override
  String quarterShort(String n) {
    return 'Q$n';
  }

  @override
  String csvTxHeader(String code) {
    return 'date;time;type;category;subcategory;label;amount_$code;note';
  }

  @override
  String get csvExpense => 'expense';

  @override
  String get csvIncome => 'income';

  @override
  String csvBudgetHeader(String code) {
    return 'category;planned_$code;actual_$code;difference_$code;rate';
  }

  @override
  String get csvTotal => 'Total';

  @override
  String get csvStatsHeader => 'indicator;value';

  @override
  String csvStatsIncome(String code) {
    return 'income_$code';
  }

  @override
  String csvStatsExpense(String code) {
    return 'expenses_$code';
  }

  @override
  String csvStatsBalance(String code) {
    return 'balance_$code';
  }

  @override
  String get csvStatsConsumption => 'budget_used';

  @override
  String csvStatsShare(String name) {
    return 'share_$name';
  }

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get pendingSync => 'Waiting to sync';

  @override
  String get navHome => 'Home';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navSavings => 'Savings';

  @override
  String get navStats => 'Stats';

  @override
  String get addTransaction => 'Add a transaction';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get catOpsNone => 'No transaction is filed under this category yet.';

  @override
  String catOpsFollow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Its $count transactions, budget and statistics will follow automatically.',
      one: 'Its transaction, budget and statistics will follow automatically.',
    );
    return '$_temp0';
  }

  @override
  String get catRenameTitle => 'Rename the category?';

  @override
  String get catSaveChangesTitle => 'Save the changes?';

  @override
  String get catRenameOpen => '“';

  @override
  String get catRenameMiddle => '” will become “';

  @override
  String get catRenameClose => '”.\n\n';

  @override
  String get catNewLook =>
      'The new icon and colour will be used everywhere.\n\n';

  @override
  String get rename => 'Rename';

  @override
  String get catEditFailed => 'This change can’t be made.';

  @override
  String get catNewTitle => 'New category';

  @override
  String get catEditTitle => 'Edit category';

  @override
  String get catNameLabel => 'Category name';

  @override
  String get catNameHint => 'e.g. Savings club, School fees, Family';

  @override
  String get catIconLabel => 'Icon';

  @override
  String get catColorLabel => 'Colour';

  @override
  String catPreview(String type) {
    return 'Preview · $type';
  }

  @override
  String get catCreate => 'Create category';

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpenses => 'Expenses';

  @override
  String get addIncomeHint => 'Add income';

  @override
  String get addExpenseHint => 'Add an expense';

  @override
  String get homeBalance => 'Available balance';

  @override
  String get homeBalanceSub => 'Income − expenses';

  @override
  String homeWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets to watch',
      one: '1 budget to watch',
    );
    return '$_temp0';
  }

  @override
  String categoryOver(String name) {
    return '$name over';
  }

  @override
  String get profileAndSettings => 'Profile and settings';

  @override
  String get hello => 'Hello,';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get alerts => 'Alerts and notifications';

  @override
  String alertsUnread(int count) {
    return 'Alerts and notifications, $count new';
  }

  @override
  String budgetLeftOf(String month) {
    return 'Budget left · $month';
  }

  @override
  String daysLeftBadge(String days) {
    return '${days}d left';
  }

  @override
  String get perDayBefore => 'about ';

  @override
  String get perDayAfter => ' a day';

  @override
  String consumed(String amount) {
    return ' used · $amount';
  }

  @override
  String planned(String amount) {
    return 'Planned $amount';
  }

  @override
  String budgetOf(String month) {
    return 'Budget · $month';
  }

  @override
  String get noBudget => 'No budget set';

  @override
  String get noBudgetBody =>
      'Set this month’s budget to know every day how much you have left to spend.';

  @override
  String get setMyBudget => 'Set my budget';

  @override
  String get latestTransactions => 'Latest transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get noTransactions => 'No transactions';

  @override
  String get validate => 'OK';

  @override
  String get txDateHelp => 'Transaction date';

  @override
  String savedExpenseSnack(String amount) {
    return 'Expense of $amount saved';
  }

  @override
  String savedIncomeSnack(String amount) {
    return 'Income of $amount saved';
  }

  @override
  String get hintIncome => 'Added to this month’s available balance';

  @override
  String hintAlreadyOver(String amount) {
    return 'Budget already $amount over';
  }

  @override
  String get hintReached => 'Category budget already reached';

  @override
  String hintWillExceed(String amount) {
    return 'Will go $amount over budget';
  }

  @override
  String hintAlert90(String amount) {
    return '90% alert · $amount left after';
  }

  @override
  String hintAlert70(String amount) {
    return '70% alert · $amount left after';
  }

  @override
  String hintLeftIn(String amount, String name) {
    return '$amount left in $name after';
  }

  @override
  String get newTransaction => 'New transaction';

  @override
  String get pickOtherDate => 'Pick another date';

  @override
  String get noteHint => 'Add a note (optional)';

  @override
  String get keyErase => 'Delete';

  @override
  String get keyThreeZeros => 'Three zeros';

  @override
  String get keyDecimal => 'Decimal point';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get saveIncome => 'Save income';

  @override
  String get savedOffline => 'Saved even offline, synced later';

  @override
  String get createCategory => 'Create a new category';

  @override
  String get newShort => 'New';

  @override
  String get allAllocated => 'Everything is allocated';

  @override
  String leftToAllocate(String amount) {
    return '$amount left to allocate';
  }

  @override
  String overAllocated(String amount) {
    return '$amount over';
  }

  @override
  String budgetMonthTitle(String ofMonth) {
    return '$ofMonth budget';
  }

  @override
  String get globalBudgetOfMonth => 'Total budget for the month';

  @override
  String decreaseGlobal(String amount) {
    return 'Decrease the total budget by $amount';
  }

  @override
  String increaseGlobal(String amount) {
    return 'Increase the total budget by $amount';
  }

  @override
  String get typeGlobal => 'Type the total budget';

  @override
  String monthIncomeUnbudgeted(String income, String rest) {
    return 'Income $income · unbudgeted $rest';
  }

  @override
  String get allocatedLabel => 'Allocated: ';

  @override
  String get capsTitle => 'Limits per category';

  @override
  String get tapToType => 'tap an amount to type it';

  @override
  String spentAmount(String amount) {
    return 'Spent $amount';
  }

  @override
  String decreaseCategory(String name) {
    return 'Decrease $name';
  }

  @override
  String increaseCategory(String name) {
    return 'Increase $name';
  }

  @override
  String typeCap(String name) {
    return 'Type the $name limit';
  }

  @override
  String get addCategory => 'Add a category';

  @override
  String get repeatMonthly => 'Repeat every month';

  @override
  String get repeatMonthlySub => 'The same limits will be used next month';

  @override
  String get saveBudget => 'Save budget';

  @override
  String budgetSavedSnack(String amount) {
    return 'Budget saved: $amount';
  }

  @override
  String get setMonthBudget => 'Set this month’s budget';

  @override
  String get prevMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get currentMonth => 'Current month';

  @override
  String get archivedMonth => 'Archived month · read only';

  @override
  String get setBudgetCardTitle => 'Set your budget for the month';

  @override
  String get setBudgetCardSub =>
      'Set your limits to get alerts at 70, 90 and 100%';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String get spent => 'Spent';

  @override
  String ofPlanned(String amount) {
    return 'of $amount planned';
  }

  @override
  String dayMarker(String share) {
    return 'Today’s marker: $share of the month gone';
  }

  @override
  String filterAll(int count) {
    return 'All ($count)';
  }

  @override
  String filterWatch(int count) {
    return 'To watch ($count)';
  }

  @override
  String get filterOk => 'On track';

  @override
  String get categoryHeader => 'Category · spent / planned';

  @override
  String inCurrency(String unit) {
    return 'in $unit';
  }

  @override
  String get noCategoryInFilter => 'No category in this filter.';

  @override
  String reportAvailable(String ofMonth) {
    return '$ofMonth report available';
  }

  @override
  String categoriesWithinBudget(int respected, int capped) {
    return '$respected of $capped categories within budget';
  }

  @override
  String ringLabel(String share) {
    return '$share of the monthly budget used';
  }

  @override
  String get statusFixedPaid => 'Fixed cost · paid';

  @override
  String statusOver(String amount) {
    return '$amount over · 100% alert';
  }

  @override
  String statusWarn90(String amount) {
    return '$amount left · 90% alert';
  }

  @override
  String statusWarn70(String amount) {
    return '$amount left · 70% alert';
  }

  @override
  String statusOk(String amount, String share) {
    return '$amount left · $share';
  }

  @override
  String ofAmount(String amount) {
    return 'of $amount';
  }

  @override
  String get createGoal => 'Create a goal';

  @override
  String get totalSaved => 'Total saved';

  @override
  String savedInMonth(String amount, String month) {
    return '$amount put aside in $month';
  }

  @override
  String get noSavingsCap => 'No Savings limit in this month’s budget';

  @override
  String savingsCapProgress(String saved, String cap) {
    return 'Savings category in the budget: $saved / $cap planned';
  }

  @override
  String tipMargin(String amount) {
    return 'You have $amount to spare this month. ';
  }

  @override
  String tipPutAside(String amount, String goal) {
    return 'Put $amount aside for “$goal”?';
  }

  @override
  String get later => 'Later';

  @override
  String saveAmount(String amount) {
    return 'Save $amount';
  }

  @override
  String get myGoals => 'My goals';

  @override
  String get noGoals => 'No goals yet';

  @override
  String get noGoalsBody =>
      'Emergency fund, school fees, equipment… Set an amount and track your progress.';

  @override
  String get goalReached => 'Goal reached, well done!';

  @override
  String goalPerMonthBy(String amount, String when) {
    return 'Put $amount/month aside to be ready by $when';
  }

  @override
  String goalStillToSave(String amount) {
    return '$amount still to save';
  }

  @override
  String goalAtMonthly(String amount, String when) {
    return 'At $amount/month: reached by $when';
  }

  @override
  String goalSavedOf(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String addToGoal(String amount, String goal) {
    return 'Add $amount to $goal';
  }

  @override
  String get goalNameMissing => 'Give your goal a name.';

  @override
  String get goalTargetMissing => 'Enter the amount to reach.';

  @override
  String goalCreatedSnack(String name) {
    return 'Goal “$name” created';
  }

  @override
  String get newGoal => 'New goal';

  @override
  String goalStyleLabel(String name) {
    return '$name icon';
  }

  @override
  String get goalStyleSecu => 'safety';

  @override
  String get goalStyleEcole => 'school';

  @override
  String get goalStylePc => 'computer';

  @override
  String get goalStyleMaison => 'home';

  @override
  String get goalStyleAuto => 'car';

  @override
  String get goalStyleSante => 'health';

  @override
  String get goalName => 'Goal name';

  @override
  String get goalNameHint => 'e.g. Emergency fund';

  @override
  String get goalTarget => 'Amount to reach';

  @override
  String exampleAmount(String amount) {
    return 'e.g. $amount';
  }

  @override
  String get planMonthly => 'Amount per month';

  @override
  String get planDated => 'Target date';

  @override
  String get monthlyOptional => 'I put aside each month (optional)';

  @override
  String get monthEarlier => 'One month earlier';

  @override
  String get monthLater => 'One month later';

  @override
  String inMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String get createTheGoal => 'Create goal';

  @override
  String get statistics => 'Statistics';

  @override
  String get exportAndArchives => 'Export and archives';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get incomeVsExpenses => 'Income vs expenses';

  @override
  String get periodBalance => 'Balance for the period';

  @override
  String get byCategory => 'Breakdown by category';

  @override
  String get noExpenseInPeriod => 'No expenses in this period.';

  @override
  String get budgetOverruns => 'Budget overruns';

  @override
  String get noBudgetAlert => 'No budget on alert, well done!';

  @override
  String get financialHistory => 'Financial history';

  @override
  String get financialHistorySub => 'All transactions, month by month';

  @override
  String tipScheduleSaving(String amount) {
    return 'Schedule $amount of savings on the 1st of each month.';
  }

  @override
  String get tipAllKept => 'All your budgets were kept: consider saving more.';

  @override
  String reportTitle(String ofMonth) {
    return '$ofMonth report';
  }

  @override
  String get exportReport => 'Export the report';

  @override
  String monthClosed(String month, String year) {
    return '$month $year · closed month';
  }

  @override
  String get positive => 'Positive';

  @override
  String get negative => 'Negative';

  @override
  String get youHadLeft => 'You had left';

  @override
  String get youOverspent => 'You overspent by';

  @override
  String shareOfIncome(String share) {
    return 'i.e. $share of your income for the month';
  }

  @override
  String get qEarned => 'How much did I earn?';

  @override
  String get qSpent => 'How much did I spend?';

  @override
  String get noBudgetThatMonth => 'No budget set that month';

  @override
  String shareOfPlanned(String share, String amount) {
    return '$share of the planned budget ($amount)';
  }

  @override
  String get qLeft => 'How much do I have left?';

  @override
  String ofWhichSaved(String amount) {
    return 'including $amount already saved';
  }

  @override
  String get qWhere => 'Where do I spend the most?';

  @override
  String get qBudget => 'Am I keeping to my budget?';

  @override
  String get noOverrunThatMonth => 'No overruns that month. Well done!';

  @override
  String get overrunsLabel => 'Overruns: ';

  @override
  String get listAnd => ' and ';

  @override
  String get qImprove => 'How can I improve?';

  @override
  String seeMyBudget(String ofMonth) {
    return 'See my $ofMonth budget';
  }

  @override
  String get monthReport => 'Monthly report';

  @override
  String get noReportYet => 'No report yet';

  @override
  String get noReportYetBody =>
      'Your first report will be ready on the 1st of next month, answering 6 questions about your month.';

  @override
  String get allCategories => 'All categories';

  @override
  String get history => 'History';

  @override
  String get exportCsv => 'Export transactions as CSV';

  @override
  String get searchHint => 'Search a transaction, a note…';

  @override
  String get filterEverything => 'All';

  @override
  String get category => 'Category';

  @override
  String get balance => 'Balance';

  @override
  String get noSearchResult => 'No transaction matches your search.';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get dailyReminderSub =>
      'Every evening at 8 pm to log your transactions';

  @override
  String get alertWhenReaches => 'Alert me when a category reaches';

  @override
  String get noAlerts => 'No alerts for now.';

  @override
  String get unread => 'Unread';

  @override
  String get exportTxTitle => 'Transactions';

  @override
  String get exportTxSub =>
      'All transactions: date, category, subcategory, amount, note';

  @override
  String get exportBudgetTitle => 'Planned vs actual budget';

  @override
  String get exportBudgetSub =>
      'Limits, actual spending and differences per category (Excel)';

  @override
  String get exportStatsTitle => 'Monthly statistics';

  @override
  String get exportStatsSub => 'Charts, breakdown and monthly report';

  @override
  String get exportStatsFile => 'statistics';

  @override
  String linesCopied(String file, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines copied',
      one: '1 line copied',
    );
    return '$file · $_temp0';
  }

  @override
  String get exportTitle => 'Export & archives';

  @override
  String get period => 'Period';

  @override
  String get whatToExport => 'What do you want to export?';

  @override
  String exportAs(String format) {
    return 'Export as $format';
  }

  @override
  String fileReady(String detail) {
    return 'File ready: $detail';
  }

  @override
  String get archivedMonths => 'Archived months';

  @override
  String get readOnly => 'Read only';

  @override
  String get allBudgetsKept => 'All budgets kept';

  @override
  String budgetsKept(int respected, int capped) {
    return '$respected of $capped budgets kept';
  }

  @override
  String get archiveNote =>
      'Each month is archived automatically when it closes and stays available at any time.';

  @override
  String catCreatedSnack(String name) {
    return 'Category “$name” created';
  }

  @override
  String get myCategories => 'My categories';

  @override
  String get myCategoriesIntro =>
      'Add your own categories: savings club, school fees, family… They show up when adding transactions, in budgets and in statistics.';

  @override
  String myCategoriesCount(int count) {
    return 'My categories ($count)';
  }

  @override
  String get noCustomYet => 'None yet. Tap “New category” to start.';

  @override
  String get archivedGroup => 'Archived · kept in history';

  @override
  String get baseCategories => 'Base categories · shared by everyone';

  @override
  String opsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: 'no transactions',
    );
    return '$_temp0';
  }

  @override
  String get activeNameTaken => 'An active category already has this name.';

  @override
  String catRestoredSnack(String name) {
    return '“$name” is offered again';
  }

  @override
  String catArchivedSnack(String name) {
    return '“$name” archived. Its transactions stay in the history.';
  }

  @override
  String renameNamed(String name) {
    return 'Rename $name';
  }

  @override
  String catSavedSnack(String name) {
    return 'Category “$name” saved';
  }

  @override
  String get restore => 'Restore';

  @override
  String get archive => 'Archive';

  @override
  String get authGoogleNoIdentity =>
      'Google returned no identity. Please try again.';

  @override
  String authGoogleFailed(String code) {
    return 'Google sign-in failed ($code). Please try again.';
  }

  @override
  String get authInvalidEmail => 'This e-mail address isn’t valid.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authWrongCredentials => 'Wrong e-mail or password.';

  @override
  String get authEmailInUse =>
      'An account already exists with this e-mail. Sign in instead.';

  @override
  String get authWeakPassword => 'Password too weak: at least 6 characters.';

  @override
  String get authOtherMethod =>
      'This e-mail is already used with another sign-in method.';

  @override
  String get authTooMany => 'Too many attempts. Try again in a few minutes.';

  @override
  String get authNetwork =>
      'No internet connection. The first sign-in needs the network.';

  @override
  String get authNotEnabled => 'This sign-in method isn’t enabled.';

  @override
  String authUnknown(String code) {
    return 'Sign-in failed ($code). Please try again.';
  }

  @override
  String get tagline => 'Your money, finally clear.';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get continueEmail => 'Continue with e-mail';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get signIn => 'Sign in';

  @override
  String get fillSignUp => 'Enter your name, your e-mail and a password.';

  @override
  String get fillSignIn => 'Enter your e-mail and your password.';

  @override
  String get passwordTooShort => 'Password too short: at least 6 characters.';

  @override
  String get emailFirst => 'Type your e-mail first, then tap “Forgot?”.';

  @override
  String resetSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get signUpSub => 'It’s free and takes less than a minute.';

  @override
  String get signInSub => 'Sign in to get back to your budget.';

  @override
  String get yourName => 'Your name';

  @override
  String get nameHint => 'e.g. Awa Koné';

  @override
  String get email => 'E-mail';

  @override
  String get emailHint => 'e.g. awa@example.com';

  @override
  String get password => 'Password';

  @override
  String get forgot => 'Forgot?';

  @override
  String get passwordHintNew => 'At least 6 characters';

  @override
  String get passwordHint => 'Your password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get createMyAccount => 'Create my account';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get ob1Title => 'Your money, finally clear';

  @override
  String get ob1Body =>
      'At a glance, see how much you earned, how much you spent, and above all how much you have left to get to the end of the month.';

  @override
  String get ob1Art =>
      'A wallet with notes and coins, and the gauge of what you have left';

  @override
  String get ob2Title => 'One expense, 3 taps';

  @override
  String get ob2Body =>
      'Log each expense as you make it: taxi, groceries, phone credit… In a few seconds.';

  @override
  String get ob2Art =>
      'A phone with the plus button, the amount and the taxi, groceries and phone credit categories';

  @override
  String get ob3Title => 'Set your limits, we keep watch';

  @override
  String get ob3Body =>
      'Give each category an amount. The app warns you at 70%, 90% and 100%, before it’s too late.';

  @override
  String get ob3Art =>
      'A gauge with the 70, 90 and 100 percent thresholds, and an alert bell';

  @override
  String get ob4Title => 'Save up for your plans';

  @override
  String get ob4Body =>
      'Create a goal and the app works out how much to save each month. Your account starts empty: everything you see will be yours.';

  @override
  String get ob4Art =>
      'A coin drops into a savings jar, surrounded by plans: home, studies, safety, car';

  @override
  String get previousStep => 'Previous step';

  @override
  String get skip => 'Skip';

  @override
  String get createFreeAccount => 'Create my free account';

  @override
  String get iHaveAccount => 'I already have an account';

  @override
  String get next => 'Next';

  @override
  String get offlineNote =>
      'No network? Log it anyway: everything syncs as soon as you’re back online.';

  @override
  String stepOfUpper(int n, int total) {
    return 'STEP $n OF $total';
  }

  @override
  String stepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get currency => 'Currency';

  @override
  String get currencyTitle => 'Choose a currency';

  @override
  String get currencySub =>
      'One currency per account. Amounts are not converted.';

  @override
  String get currencySearch => 'Search: euro, XOF, dollar…';

  @override
  String get currencyNoResult => 'No currency matches.';

  @override
  String currencyConfirmTitle(String name) {
    return 'Switch to $name?';
  }

  @override
  String currencyConfirmBody(String before, String after) {
    return 'Amounts already entered are not converted: $before will become $after. Only change the currency if you made a mistake or are starting over.';
  }

  @override
  String get change => 'Change';

  @override
  String currencyChangedSnack(String name) {
    return 'Currency: $name';
  }

  @override
  String get language => 'Language';

  @override
  String get languageTitle => 'Choose a language';

  @override
  String get languageDevice => 'Phone language';

  @override
  String languageDeviceSub(String name) {
    return 'Currently: $name';
  }

  @override
  String languageAuto(String name) {
    return 'Automatic · $name';
  }

  @override
  String get langFr => 'Français';

  @override
  String get langEn => 'English';

  @override
  String comingSoon(String what) {
    return '$what: coming soon';
  }

  @override
  String get profileTitle => 'Profile & settings';

  @override
  String get editProfile => 'Profile editing';

  @override
  String get edit => 'Edit';

  @override
  String get dataSynced => 'Data synced';

  @override
  String get syncPending => 'Sync pending';

  @override
  String get syncConnecting => 'Connecting to the cloud…';

  @override
  String get upToDateNow => 'Up to date · just now';

  @override
  String upToDateMinutes(int minutes) {
    return 'Up to date · $minutes min ago';
  }

  @override
  String upToDateAt(String date, String time) {
    return 'Up to date · $date at $time';
  }

  @override
  String pendingOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions entered offline',
      one: '1 transaction entered offline',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync';

  @override
  String get preferences => 'Preferences';

  @override
  String customCategoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personal categories',
      one: '1 personal category',
      zero: 'Create your own categories',
    );
    return '$_temp0';
  }

  @override
  String get monthStart => 'Budget month start';

  @override
  String get monthStartSub => 'The 1st of each month';

  @override
  String get monthStartShort => 'Month start';

  @override
  String get dailyReminderAt => 'Every day at 8 pm';

  @override
  String get budgetAlerts => 'Budget alerts';

  @override
  String get disabled => 'Off';

  @override
  String alertsAtThresholds(String list) {
    return 'At $list% of a category';
  }

  @override
  String get monthEndReport => 'Month-end report';

  @override
  String get monthEndReportSub => 'Sent on the 1st of the next month';

  @override
  String get data => 'Data';

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String get autoBackupSub => 'Encrypted copy in the cloud';

  @override
  String get offlineMode => 'Offline mode';

  @override
  String get offlineModeSub => 'Add and view without internet';

  @override
  String get offlineAlwaysOn =>
      'Always on: what you enter offline is sent as soon as the network is back.';

  @override
  String get exportSub => 'CSV, Excel, PDF · archived months';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSub => 'Fingerprint or PIN when opening';

  @override
  String get hideOnStart => 'Hide amounts when opening';

  @override
  String get hideOnStartSub => 'Like the eye button on Home';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordSub => 'Get a link by e-mail';

  @override
  String get passwordChangeShort => 'Password change';

  @override
  String linkSent(String email) {
    return 'Link sent to $email';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String versionSuffix(String version) {
    return ' · version $version';
  }

  @override
  String copyright(String year) {
    return '© $year Obité Franck · Flutter mobile developer';
  }

  @override
  String amountTooHigh(String max) {
    return 'Amount too high: $max at most.';
  }

  @override
  String depositConfirmTitle(String amount) {
    return 'Deposit $amount?';
  }

  @override
  String depositConfirmBody(String amount, String goal) {
    return '$amount will be set aside for “$goal” and counted in this month’s Savings category.';
  }

  @override
  String get deposit => 'Deposit';

  @override
  String depositDoneSnack(String amount, String goal) {
    return '$amount deposited to “$goal”';
  }

  @override
  String get undo => 'Undo';

  @override
  String get depositUndoneSnack => 'Deposit undone';

  @override
  String get goalActionsHint => 'Tap to manage the goal';

  @override
  String get depositAmount => 'Deposit an amount';

  @override
  String get depositAmountSub => 'The exact amount you choose';

  @override
  String depositTo(String goal) {
    return 'Deposit to “$goal”';
  }

  @override
  String get withdrawAmount => 'Withdraw an amount';

  @override
  String get withdrawAmountSub =>
      'Money used, or a correction of the saved total';

  @override
  String withdrawFrom(String goal) {
    return 'Withdraw from “$goal”';
  }

  @override
  String get withdrawMessage =>
      'The saved total goes down. Your deposits stay in the history: to cancel a deposit made by mistake, delete it in History instead.';

  @override
  String get withdraw => 'Withdraw';

  @override
  String withdrawDoneSnack(String amount, String goal) {
    return '$amount withdrawn from “$goal”';
  }

  @override
  String get editGoal => 'Edit goal';

  @override
  String get editGoalSub => 'Name, target amount, pace, icon';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get deleteGoalSub => 'Deposits stay in the history';

  @override
  String deleteGoalTitle(String goal) {
    return 'Delete “$goal”?';
  }

  @override
  String get deleteGoalBody =>
      'The goal disappears. Its deposits stay in the history and in the Savings category.';

  @override
  String get delete => 'Delete';

  @override
  String goalDeletedSnack(String goal) {
    return 'Goal “$goal” deleted';
  }

  @override
  String goalSavedSnack(String goal) {
    return 'Goal “$goal” saved';
  }

  @override
  String get txDetails => 'Transaction details';

  @override
  String txDepositTo(String goal) {
    return 'Deposit to the “$goal” goal';
  }

  @override
  String txNote(String note) {
    return 'Note: $note';
  }

  @override
  String get deleteTx => 'Delete transaction';

  @override
  String get deleteTxTitle => 'Delete this transaction?';

  @override
  String deleteTxBody(String label, String amount) {
    return '“$label” ($amount) will be removed from your accounts, budgets and statistics.';
  }

  @override
  String deleteTxGoalBody(String goal, String amount) {
    return 'The saved total of “$goal” will also go down by $amount.';
  }

  @override
  String get txDeletedSnack => 'Transaction deleted';

  @override
  String get orSeparator => 'or';

  @override
  String get editTx => 'Edit transaction';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get txUpdatedSnack => 'Transaction updated';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSub => 'Good to see you back!';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String statusSavingLeft(String amount, String percent) {
    return '$amount more to set aside · $percent';
  }

  @override
  String get statusSavingDone => 'Savings target reached · well done!';

  @override
  String statusSavingBeyond(String amount) {
    return 'Target beaten by $amount · well done!';
  }

  @override
  String hintSavingLeft(String amount) {
    return '$amount more for this month’s savings';
  }

  @override
  String get hintSavingDone => 'This month’s savings reached, well done!';

  @override
  String get txGoalLabel => 'Savings goal';

  @override
  String get optional => 'optional';

  @override
  String get txGoalHelp =>
      'Pick a goal to add this amount to it, or just save freely.';

  @override
  String get txGoalNoneYet =>
      'You have no goal yet. Create one if you like, or just save freely.';

  @override
  String get txGoalNone => 'None';

  @override
  String get budgetRowAddHint => 'add a transaction in this category';

  @override
  String get budgetRowHistoryHint => 'see this category’s transactions';

  @override
  String get errSubcategoryNameEmpty => 'Give the subcategory a name.';

  @override
  String get errSubcategoryExists => 'This subcategory already exists.';

  @override
  String errSubcategoryLimit(int count) {
    return 'At most $count subcategories per category.';
  }

  @override
  String get subLabel => 'Subcategory';

  @override
  String get subNone => 'None';

  @override
  String get subNewShort => 'New';

  @override
  String get subAddLink => 'Add a subcategory (optional)';

  @override
  String subNewTitle(String category) {
    return 'New subcategory · $category';
  }

  @override
  String get subRenameTitle => 'Rename the subcategory';

  @override
  String get subNameHint => 'e.g. Work, Church, Violin lessons';

  @override
  String get subAddConfirm => 'Add';

  @override
  String subSheetTitle(String category) {
    return 'Subcategories · $category';
  }

  @override
  String get subSheetHelp =>
      'Optional, they show where the category’s money goes. The budget stays the category’s.';

  @override
  String get subNoneYet => 'No subcategory yet.';

  @override
  String get subAdd => 'Add a subcategory';

  @override
  String get subArchived => 'Archived';

  @override
  String subArchivedSnack(String name) {
    return '“$name” archived';
  }

  @override
  String get subSectionTitle => 'Subcategories';

  @override
  String get subSectionHelp =>
      'Tap a category to break down its transactions (e.g. Transport › Work, Church).';

  @override
  String subCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
      zero: 'No subcategory',
    );
    return '$_temp0';
  }

  @override
  String get subAll => 'All';

  @override
  String get subWithout => 'No subcategory';

  @override
  String subSplitTitle(String category) {
    return 'Breakdown · $category';
  }

  @override
  String csvStatsSubShare(String category, String subcategory) {
    return 'share_${category}_$subcategory';
  }

  @override
  String get statsBySubcategory => 'By subcategory';

  @override
  String statsSubCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }
}
