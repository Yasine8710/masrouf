import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
/// import 'generated/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// App name, not translated
  ///
  /// In fr, this message translates to:
  /// **'Masrouf'**
  String get appTitle;

  /// No description provided for @income.
  ///
  /// In fr, this message translates to:
  /// **'Revenu'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In fr, this message translates to:
  /// **'Dépense'**
  String get expense;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @amount.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @transactions.
  ///
  /// In fr, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @addTransaction.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle transaction'**
  String get addTransaction;

  /// No description provided for @editTransaction.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editTransaction;

  /// No description provided for @today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// No description provided for @noTransactions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune transaction ce mois-ci'**
  String get noTransactions;

  /// No description provided for @amountInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un montant supérieur à 0 (3 décimales max)'**
  String get amountInvalid;

  /// No description provided for @categoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie'**
  String get categoryRequired;

  /// No description provided for @transactionDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Transaction supprimée'**
  String get transactionDeleted;

  /// No description provided for @previousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get nextMonth;

  /// No description provided for @recurring.
  ///
  /// In fr, this message translates to:
  /// **'Récurrents'**
  String get recurring;

  /// No description provided for @addRecurring.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau récurrent'**
  String get addRecurring;

  /// No description provided for @dayOfMonth.
  ///
  /// In fr, this message translates to:
  /// **'Jour du mois'**
  String get dayOfMonth;

  /// No description provided for @recurringDay.
  ///
  /// In fr, this message translates to:
  /// **'Le {day}'**
  String recurringDay(int day);

  /// No description provided for @noRecurring.
  ///
  /// In fr, this message translates to:
  /// **'Aucun revenu ni facture récurrent'**
  String get noRecurring;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @confirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get confirmed;

  /// No description provided for @upcomingBills.
  ///
  /// In fr, this message translates to:
  /// **'Factures restantes ce mois'**
  String get upcomingBills;

  /// No description provided for @budgets.
  ///
  /// In fr, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @budgetLimit.
  ///
  /// In fr, this message translates to:
  /// **'Plafond mensuel'**
  String get budgetLimit;

  /// No description provided for @noBudget.
  ///
  /// In fr, this message translates to:
  /// **'Pas de plafond'**
  String get noBudget;

  /// No description provided for @copyLastMonth.
  ///
  /// In fr, this message translates to:
  /// **'Copier le mois dernier'**
  String get copyLastMonth;

  /// No description provided for @nothingToCopy.
  ///
  /// In fr, this message translates to:
  /// **'Aucun budget le mois dernier'**
  String get nothingToCopy;

  /// No description provided for @budgetSpentOf.
  ///
  /// In fr, this message translates to:
  /// **'{spent} sur {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @safeToSpendToday.
  ///
  /// In fr, this message translates to:
  /// **'Disponible aujourd\'hui'**
  String get safeToSpendToday;

  /// No description provided for @spentThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Dépensé ce mois-ci'**
  String get spentThisMonth;

  /// No description provided for @noBudgetSet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun budget pour ce mois. Définir des limites'**
  String get noBudgetSet;

  /// No description provided for @spendingByCategory.
  ///
  /// In fr, this message translates to:
  /// **'Dépenses par catégorie'**
  String get spendingByCategory;

  /// No description provided for @latestTransactions.
  ///
  /// In fr, this message translates to:
  /// **'Dernières transactions'**
  String get latestTransactions;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// No description provided for @envelopes.
  ///
  /// In fr, this message translates to:
  /// **'Enveloppes'**
  String get envelopes;

  /// No description provided for @addEnvelope.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle enveloppe'**
  String get addEnvelope;

  /// No description provided for @editEnvelope.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'enveloppe'**
  String get editEnvelope;

  /// No description provided for @noEnvelopes.
  ///
  /// In fr, this message translates to:
  /// **'Répartissez votre liquide en enveloppes : courses, transport, sorties.'**
  String get noEnvelopes;

  /// No description provided for @envelopeLeftOf.
  ///
  /// In fr, this message translates to:
  /// **'{left} restants sur {total}'**
  String envelopeLeftOf(String left, String total);

  /// No description provided for @envelopeName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get envelopeName;

  /// No description provided for @envelopeNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Courses, transport, sorties…'**
  String get envelopeNameHint;

  /// No description provided for @envelopeNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Donnez-lui un nom'**
  String get envelopeNameRequired;

  /// No description provided for @envelopeCash.
  ///
  /// In fr, this message translates to:
  /// **'Liquide dedans'**
  String get envelopeCash;

  /// No description provided for @paidFrom.
  ///
  /// In fr, this message translates to:
  /// **'Payé avec'**
  String get paidFrom;

  /// No description provided for @paidByCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte ou banque'**
  String get paidByCard;

  /// No description provided for @billDueTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'{name} à payer demain'**
  String billDueTomorrow(String name);

  /// No description provided for @billRemindersChannel.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de factures'**
  String get billRemindersChannel;

  /// No description provided for @suggestedRecurring.
  ///
  /// In fr, this message translates to:
  /// **'Ça revient chaque mois ?'**
  String get suggestedRecurring;

  /// No description provided for @makeRecurring.
  ///
  /// In fr, this message translates to:
  /// **'Rendre récurrent'**
  String get makeRecurring;

  /// No description provided for @syncLocalOnly.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré sur ce téléphone. La synchronisation démarre une fois connecté.'**
  String get syncLocalOnly;

  /// No description provided for @syncPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchronisation : {count}'**
  String syncPending(int count);

  /// No description provided for @syncDone.
  ///
  /// In fr, this message translates to:
  /// **'Tout est synchronisé'**
  String get syncDone;

  /// No description provided for @catFood.
  ///
  /// In fr, this message translates to:
  /// **'Alimentation'**
  String get catFood;

  /// No description provided for @catCoffee.
  ///
  /// In fr, this message translates to:
  /// **'Café'**
  String get catCoffee;

  /// No description provided for @catTransport.
  ///
  /// In fr, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catLouageTaxi.
  ///
  /// In fr, this message translates to:
  /// **'Louage et taxi'**
  String get catLouageTaxi;

  /// No description provided for @catFuel.
  ///
  /// In fr, this message translates to:
  /// **'Carburant'**
  String get catFuel;

  /// No description provided for @catRent.
  ///
  /// In fr, this message translates to:
  /// **'Loyer'**
  String get catRent;

  /// No description provided for @catBills.
  ///
  /// In fr, this message translates to:
  /// **'Factures STEG et SONEDE'**
  String get catBills;

  /// No description provided for @catPhoneRecharge.
  ///
  /// In fr, this message translates to:
  /// **'Recharge téléphone'**
  String get catPhoneRecharge;

  /// No description provided for @catInternet.
  ///
  /// In fr, this message translates to:
  /// **'Internet'**
  String get catInternet;

  /// No description provided for @catFamily.
  ///
  /// In fr, this message translates to:
  /// **'Famille'**
  String get catFamily;

  /// No description provided for @catGoingOut.
  ///
  /// In fr, this message translates to:
  /// **'Sorties'**
  String get catGoingOut;

  /// No description provided for @catHealth.
  ///
  /// In fr, this message translates to:
  /// **'Santé et pharmacie'**
  String get catHealth;

  /// No description provided for @catEducation.
  ///
  /// In fr, this message translates to:
  /// **'Études'**
  String get catEducation;

  /// No description provided for @catClothes.
  ///
  /// In fr, this message translates to:
  /// **'Vêtements'**
  String get catClothes;

  /// No description provided for @catOccasions.
  ///
  /// In fr, this message translates to:
  /// **'Fêtes et occasions'**
  String get catOccasions;

  /// No description provided for @catOtherExpense.
  ///
  /// In fr, this message translates to:
  /// **'Autres dépenses'**
  String get catOtherExpense;

  /// No description provided for @catSalary.
  ///
  /// In fr, this message translates to:
  /// **'Salaire'**
  String get catSalary;

  /// No description provided for @catFreelance.
  ///
  /// In fr, this message translates to:
  /// **'Freelance'**
  String get catFreelance;

  /// No description provided for @catFamilySupport.
  ///
  /// In fr, this message translates to:
  /// **'Aide familiale'**
  String get catFamilySupport;

  /// No description provided for @catOtherIncome.
  ///
  /// In fr, this message translates to:
  /// **'Autres revenus'**
  String get catOtherIncome;

  /// No description provided for @logIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @yourName.
  ///
  /// In fr, this message translates to:
  /// **'Votre prénom'**
  String get yourName;

  /// No description provided for @yourNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre prénom'**
  String get yourNameRequired;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un e-mail valide'**
  String get emailInvalid;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe'**
  String get passwordRequired;

  /// No description provided for @passwordRule.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum, avec des lettres et des chiffres'**
  String get passwordRule;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte ? Créer un compte'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get haveAccount;

  /// No description provided for @loginFailed.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect'**
  String get loginFailed;

  /// No description provided for @signUpFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer le compte. Cet e-mail est peut-être déjà utilisé.'**
  String get signUpFailed;

  /// No description provided for @checkEmail.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre compte avec le lien reçu par e-mail, puis connectez-vous.'**
  String get checkEmail;

  /// No description provided for @catHome.
  ///
  /// In fr, this message translates to:
  /// **'Logement'**
  String get catHome;

  /// No description provided for @catShopping.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get catShopping;

  /// No description provided for @catLeisure.
  ///
  /// In fr, this message translates to:
  /// **'Loisirs'**
  String get catLeisure;

  /// No description provided for @catScholarship.
  ///
  /// In fr, this message translates to:
  /// **'Bourse'**
  String get catScholarship;

  /// No description provided for @catGift.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau'**
  String get catGift;

  /// No description provided for @catOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get catOther;

  /// No description provided for @welcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcome;

  /// No description provided for @currency.
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get currency;

  /// No description provided for @monthlyIncome.
  ///
  /// In fr, this message translates to:
  /// **'Revenu mensuel'**
  String get monthlyIncome;

  /// No description provided for @payday.
  ///
  /// In fr, this message translates to:
  /// **'Jour de paie'**
  String get payday;

  /// No description provided for @starterBudget.
  ///
  /// In fr, this message translates to:
  /// **'Budget de départ'**
  String get starterBudget;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get start;

  /// No description provided for @pet.
  ///
  /// In fr, this message translates to:
  /// **'Compagnon'**
  String get pet;

  /// No description provided for @petHealthy.
  ///
  /// In fr, this message translates to:
  /// **'En forme : budget respecté'**
  String get petHealthy;

  /// No description provided for @petWorried.
  ///
  /// In fr, this message translates to:
  /// **'Inquiet : vous dépensez vite'**
  String get petWorried;

  /// No description provided for @petSick.
  ///
  /// In fr, this message translates to:
  /// **'Malade : budget dépassé'**
  String get petSick;

  /// No description provided for @petStreak.
  ///
  /// In fr, this message translates to:
  /// **'Jours de suite : {days}'**
  String petStreak(int days);

  /// No description provided for @wrapped.
  ///
  /// In fr, this message translates to:
  /// **'Récap du mois'**
  String get wrapped;

  /// No description provided for @share.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get share;

  /// No description provided for @wrappedTopCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie principale'**
  String get wrappedTopCategory;

  /// No description provided for @wrappedBiggest.
  ///
  /// In fr, this message translates to:
  /// **'Plus grosse dépense'**
  String get wrappedBiggest;

  /// No description provided for @wrappedSaved.
  ///
  /// In fr, this message translates to:
  /// **'Épargne du mois'**
  String get wrappedSaved;

  /// No description provided for @wrappedOverspent.
  ///
  /// In fr, this message translates to:
  /// **'Dépassement du mois'**
  String get wrappedOverspent;

  /// No description provided for @wrappedQuietDays.
  ///
  /// In fr, this message translates to:
  /// **'Jours sans dépense'**
  String get wrappedQuietDays;

  /// No description provided for @wrappedEntries.
  ///
  /// In fr, this message translates to:
  /// **'Opérations notées'**
  String get wrappedEntries;

  /// No description provided for @studentMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode étudiant'**
  String get studentMode;

  /// No description provided for @allowanceAmount.
  ///
  /// In fr, this message translates to:
  /// **'Bourse ou argent de poche'**
  String get allowanceAmount;

  /// No description provided for @studentApplied.
  ///
  /// In fr, this message translates to:
  /// **'Budget étudiant appliqué'**
  String get studentApplied;

  /// No description provided for @canIAfford.
  ///
  /// In fr, this message translates to:
  /// **'Je peux me le permettre ?'**
  String get canIAfford;

  /// No description provided for @price.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get price;

  /// No description provided for @affordYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get affordYes;

  /// No description provided for @affordCareful.
  ///
  /// In fr, this message translates to:
  /// **'Prudence'**
  String get affordCareful;

  /// No description provided for @affordNo.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get affordNo;

  /// No description provided for @affordShort.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste que {left} ce mois-ci après les factures.'**
  String affordShort(String left);

  /// No description provided for @affordOverBudget.
  ///
  /// In fr, this message translates to:
  /// **'Vous dépasseriez votre budget du mois de {over}.'**
  String affordOverBudget(String over);

  /// No description provided for @affordEnvelope.
  ///
  /// In fr, this message translates to:
  /// **'Votre enveloppe {name} le couvre (reste {left}).'**
  String affordEnvelope(String name, String left);

  /// No description provided for @affordOverToday.
  ///
  /// In fr, this message translates to:
  /// **'Plus que le disponible du jour : il resterait {perDay} pour aujourd\'hui.'**
  String affordOverToday(String perDay);

  /// No description provided for @affordFits.
  ///
  /// In fr, this message translates to:
  /// **'Ça rentre dans le disponible du jour : il resterait {perDay} pour aujourd\'hui.'**
  String affordFits(String perDay);

  /// No description provided for @seasonRamadan.
  ///
  /// In fr, this message translates to:
  /// **'Ramadan'**
  String get seasonRamadan;

  /// No description provided for @seasonEidAdha.
  ///
  /// In fr, this message translates to:
  /// **'Aïd el-Kébir'**
  String get seasonEidAdha;

  /// No description provided for @seasonBackToSchool.
  ///
  /// In fr, this message translates to:
  /// **'Rentrée scolaire'**
  String get seasonBackToSchool;

  /// No description provided for @seasonSummer.
  ///
  /// In fr, this message translates to:
  /// **'Été'**
  String get seasonSummer;

  /// No description provided for @seasonIn.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =0{Commence aujourd\'hui} =1{Commence demain} other{Commence dans {days} jours}}'**
  String seasonIn(int days);

  /// No description provided for @seasonSaveHint.
  ///
  /// In fr, this message translates to:
  /// **'L\'an dernier : {extra} de plus que d\'habitude. Mettez de côté {monthly} par mois.'**
  String seasonSaveHint(String extra, String monthly);

  /// No description provided for @scanReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un ticket'**
  String get scanReceipt;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get chooseFromGallery;

  /// No description provided for @receiptUnreadable.
  ///
  /// In fr, this message translates to:
  /// **'Total introuvable sur ce ticket. Saisissez la transaction à la main.'**
  String get receiptUnreadable;

  /// No description provided for @sharedBudgets.
  ///
  /// In fr, this message translates to:
  /// **'Budgets partagés'**
  String get sharedBudgets;

  /// No description provided for @addSharedBudget.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau budget partagé'**
  String get addSharedBudget;

  /// No description provided for @noSharedBudgets.
  ///
  /// In fr, this message translates to:
  /// **'Partagez les dépenses avec un conjoint, des colocataires ou la famille.'**
  String get noSharedBudgets;

  /// No description provided for @sharedMembers.
  ///
  /// In fr, this message translates to:
  /// **'Membres (e-mails ou noms, séparés par des virgules)'**
  String get sharedMembers;

  /// No description provided for @sharedMembersRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins deux personnes'**
  String get sharedMembersRequired;

  /// No description provided for @addSharedExpense.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle dépense partagée'**
  String get addSharedExpense;

  /// No description provided for @paidBy.
  ///
  /// In fr, this message translates to:
  /// **'Payé par'**
  String get paidBy;

  /// No description provided for @splitBetween.
  ///
  /// In fr, this message translates to:
  /// **'Partager entre'**
  String get splitBetween;

  /// No description provided for @whoOwesWhom.
  ///
  /// In fr, this message translates to:
  /// **'Qui doit quoi'**
  String get whoOwesWhom;

  /// No description provided for @allSettled.
  ///
  /// In fr, this message translates to:
  /// **'Tout est réglé'**
  String get allSettled;

  /// No description provided for @owesTo.
  ///
  /// In fr, this message translates to:
  /// **'{from} doit {amount} à {to}'**
  String owesTo(String from, String to, String amount);

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get navMore;

  /// No description provided for @monthSection.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois'**
  String get monthSection;

  /// No description provided for @tools.
  ///
  /// In fr, this message translates to:
  /// **'Outils'**
  String get tools;

  /// No description provided for @qaAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get qaAdd;

  /// No description provided for @qaScan.
  ///
  /// In fr, this message translates to:
  /// **'Scanner'**
  String get qaScan;

  /// No description provided for @qaAfford.
  ///
  /// In fr, this message translates to:
  /// **'Je peux ?'**
  String get qaAfford;

  /// No description provided for @daysLeft.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{1 jour restant} other{{days} jours restants}}'**
  String daysLeft(int days);

  /// No description provided for @yourCash.
  ///
  /// In fr, this message translates to:
  /// **'Votre liquide'**
  String get yourCash;

  /// No description provided for @noBudgetShort.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de budget'**
  String get noBudgetShort;

  /// No description provided for @billsDue.
  ///
  /// In fr, this message translates to:
  /// **'Factures à venir : {amount}'**
  String billsDue(String amount);

  /// No description provided for @leftToSpend.
  ///
  /// In fr, this message translates to:
  /// **'Reste à dépenser'**
  String get leftToSpend;

  /// No description provided for @lastSixMonths.
  ///
  /// In fr, this message translates to:
  /// **'6 derniers mois'**
  String get lastSixMonths;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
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
