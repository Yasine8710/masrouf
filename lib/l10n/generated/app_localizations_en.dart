// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Masrouf';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get amount => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get transactions => 'Transactions';

  @override
  String get addTransaction => 'New transaction';

  @override
  String get editTransaction => 'Edit';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noTransactions => 'No transactions this month';

  @override
  String get amountInvalid => 'Enter an amount above 0 (3 decimals max)';

  @override
  String get categoryRequired => 'Choose a category';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get recurring => 'Recurring';

  @override
  String get addRecurring => 'New recurring';

  @override
  String get dayOfMonth => 'Day of month';

  @override
  String recurringDay(int day) {
    return 'Day $day';
  }

  @override
  String get noRecurring => 'No recurring income or bills';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get upcomingBills => 'Bills still due this month';

  @override
  String get budgets => 'Budgets';

  @override
  String get budgetLimit => 'Monthly limit';

  @override
  String get noBudget => 'No limit';

  @override
  String get copyLastMonth => 'Copy last month';

  @override
  String get nothingToCopy => 'No budgets last month';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String get safeToSpendToday => 'Safe to spend today';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String get noBudgetSet => 'No budget this month. Set limits';

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get latestTransactions => 'Latest transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get envelopes => 'Envelopes';

  @override
  String get addEnvelope => 'New envelope';

  @override
  String get editEnvelope => 'Edit envelope';

  @override
  String get noEnvelopes =>
      'Split your cash into envelopes: food, transport, going out.';

  @override
  String envelopeLeftOf(String left, String total) {
    return '$left left of $total';
  }

  @override
  String get envelopeName => 'Name';

  @override
  String get envelopeNameHint => 'Food, transport, going out…';

  @override
  String get envelopeNameRequired => 'Give it a name';

  @override
  String get envelopeCash => 'Cash in it';

  @override
  String get paidFrom => 'Paid from';

  @override
  String get paidByCard => 'Card or bank';

  @override
  String billDueTomorrow(String name) {
    return '$name due tomorrow';
  }

  @override
  String get billRemindersChannel => 'Bill reminders';

  @override
  String get suggestedRecurring => 'Comes back every month?';

  @override
  String get makeRecurring => 'Make recurring';

  @override
  String get syncLocalOnly =>
      'Saved on this phone. Syncing starts once you sign in.';

  @override
  String syncPending(int count) {
    return 'Waiting to sync: $count';
  }

  @override
  String get syncDone => 'All synced';

  @override
  String get catFood => 'Food';

  @override
  String get catCoffee => 'Coffee';

  @override
  String get catTransport => 'Transport';

  @override
  String get catLouageTaxi => 'Louage and taxi';

  @override
  String get catFuel => 'Fuel';

  @override
  String get catRent => 'Rent';

  @override
  String get catBills => 'Bills (STEG, SONEDE)';

  @override
  String get catPhoneRecharge => 'Phone top-up';

  @override
  String get catInternet => 'Internet';

  @override
  String get catFamily => 'Family';

  @override
  String get catGoingOut => 'Going out';

  @override
  String get catHealth => 'Health';

  @override
  String get catEducation => 'Education';

  @override
  String get catClothes => 'Clothes';

  @override
  String get catOccasions => 'Occasions and Eid';

  @override
  String get catOtherExpense => 'Other expenses';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance';

  @override
  String get catFamilySupport => 'Family support';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signOut => 'Log out';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameRequired => 'Enter your name';

  @override
  String get email => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordRule => 'At least 8 characters, with letters and digits';

  @override
  String get noAccount => 'No account? Sign up';

  @override
  String get haveAccount => 'Have an account? Log in';

  @override
  String get loginFailed => 'Wrong email or password';

  @override
  String get signUpFailed =>
      'Couldn\'t create the account. This email may already be in use.';

  @override
  String get checkEmail =>
      'Confirm your account with the link we emailed you, then log in.';

  @override
  String get catHome => 'Housing';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catLeisure => 'Leisure';

  @override
  String get catScholarship => 'Scholarship';

  @override
  String get catGift => 'Gift';

  @override
  String get catOther => 'Other';

  @override
  String get welcome => 'Welcome';

  @override
  String get currency => 'Currency';

  @override
  String get monthlyIncome => 'Monthly income';

  @override
  String get payday => 'Payday';

  @override
  String get starterBudget => 'Starter budget';

  @override
  String get start => 'Start';

  @override
  String get pet => 'Companion';

  @override
  String get petHealthy => 'Healthy: on budget';

  @override
  String get petWorried => 'Worried: spending fast';

  @override
  String get petSick => 'Sick: over budget';

  @override
  String petStreak(int days) {
    return 'Days in a row: $days';
  }

  @override
  String get wrapped => 'Month recap';

  @override
  String get share => 'Share';

  @override
  String get wrappedTopCategory => 'Top category';

  @override
  String get wrappedBiggest => 'Biggest spend';

  @override
  String get wrappedSaved => 'Saved this month';

  @override
  String get wrappedOverspent => 'Overspent this month';

  @override
  String get wrappedQuietDays => 'Days without spending';

  @override
  String get wrappedEntries => 'Entries logged';

  @override
  String get studentMode => 'Student mode';

  @override
  String get allowanceAmount => 'Scholarship or allowance';

  @override
  String get studentApplied => 'Student budget applied';

  @override
  String get canIAfford => 'Can I afford it?';

  @override
  String get price => 'Price';

  @override
  String get affordYes => 'Yes';

  @override
  String get affordCareful => 'Careful';

  @override
  String get affordNo => 'No';

  @override
  String affordShort(String left) {
    return 'Only $left left this month after bills.';
  }

  @override
  String affordOverBudget(String over) {
    return 'It puts you $over over this month\'s budget.';
  }

  @override
  String affordEnvelope(String name, String left) {
    return 'Your $name envelope covers it ($left left).';
  }

  @override
  String affordOverToday(String perDay) {
    return 'More than today\'s safe to spend: leaves $perDay for today.';
  }

  @override
  String affordFits(String perDay) {
    return 'Fits today\'s safe to spend: leaves $perDay for today.';
  }

  @override
  String get seasonRamadan => 'Ramadan';

  @override
  String get seasonEidAdha => 'Eid al-Adha';

  @override
  String get seasonBackToSchool => 'Back to school';

  @override
  String get seasonSummer => 'Summer';

  @override
  String seasonIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
      one: 'Starts tomorrow',
      zero: 'Starts today',
    );
    return '$_temp0';
  }

  @override
  String seasonSaveHint(String extra, String monthly) {
    return 'Last year: $extra more than usual. Put aside $monthly a month.';
  }

  @override
  String get scanReceipt => 'Scan a receipt';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get receiptUnreadable =>
      'Couldn\'t find a total on this receipt. Enter the transaction by hand.';

  @override
  String get sharedBudgets => 'Shared budgets';

  @override
  String get addSharedBudget => 'New shared budget';

  @override
  String get noSharedBudgets =>
      'Share costs with a partner, roommates or family.';

  @override
  String get sharedMembers => 'Members (emails or names, comma-separated)';

  @override
  String get sharedMembersRequired => 'Add at least two people';

  @override
  String get addSharedExpense => 'New shared expense';

  @override
  String get paidBy => 'Paid by';

  @override
  String get splitBetween => 'Split between';

  @override
  String get whoOwesWhom => 'Who owes whom';

  @override
  String get allSettled => 'All settled up';

  @override
  String owesTo(String from, String to, String amount) {
    return '$from owes $to $amount';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navMore => 'More';

  @override
  String get monthSection => 'This month';

  @override
  String get tools => 'Tools';

  @override
  String get qaAdd => 'Add';

  @override
  String get qaScan => 'Scan';

  @override
  String get qaAfford => 'Can I?';

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get yourCash => 'Your cash';

  @override
  String get noBudgetShort => 'No budget yet';

  @override
  String billsDue(String amount) {
    return 'Bills still due: $amount';
  }

  @override
  String get leftToSpend => 'Left to spend';

  @override
  String get lastSixMonths => 'Last 6 months';
}
