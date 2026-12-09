// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Masrouf';

  @override
  String get income => 'Revenu';

  @override
  String get expense => 'Dépense';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get undo => 'Annuler';

  @override
  String get amount => 'Montant';

  @override
  String get category => 'Catégorie';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get transactions => 'Transactions';

  @override
  String get addTransaction => 'Nouvelle transaction';

  @override
  String get editTransaction => 'Modifier';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get noTransactions => 'Aucune transaction ce mois-ci';

  @override
  String get amountInvalid =>
      'Entrez un montant supérieur à 0 (3 décimales max)';

  @override
  String get categoryRequired => 'Choisissez une catégorie';

  @override
  String get transactionDeleted => 'Transaction supprimée';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get recurring => 'Récurrents';

  @override
  String get addRecurring => 'Nouveau récurrent';

  @override
  String get dayOfMonth => 'Jour du mois';

  @override
  String recurringDay(int day) {
    return 'Le $day';
  }

  @override
  String get noRecurring => 'Aucun revenu ni facture récurrent';

  @override
  String get confirm => 'Confirmer';

  @override
  String get confirmed => 'Confirmé';

  @override
  String get upcomingBills => 'Factures restantes ce mois';

  @override
  String get budgets => 'Budgets';

  @override
  String get budgetLimit => 'Plafond mensuel';

  @override
  String get noBudget => 'Pas de plafond';

  @override
  String get copyLastMonth => 'Copier le mois dernier';

  @override
  String get nothingToCopy => 'Aucun budget le mois dernier';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent sur $limit';
  }

  @override
  String get safeToSpendToday => 'Disponible aujourd\'hui';

  @override
  String get spentThisMonth => 'Dépensé ce mois-ci';

  @override
  String get noBudgetSet => 'Aucun budget pour ce mois. Définir des limites';

  @override
  String get spendingByCategory => 'Dépenses par catégorie';

  @override
  String get latestTransactions => 'Dernières transactions';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get envelopes => 'Enveloppes';

  @override
  String get addEnvelope => 'Nouvelle enveloppe';

  @override
  String get editEnvelope => 'Modifier l\'enveloppe';

  @override
  String get noEnvelopes =>
      'Répartissez votre liquide en enveloppes : courses, transport, sorties.';

  @override
  String envelopeLeftOf(String left, String total) {
    return '$left restants sur $total';
  }

  @override
  String get envelopeName => 'Nom';

  @override
  String get envelopeNameHint => 'Courses, transport, sorties…';

  @override
  String get envelopeNameRequired => 'Donnez-lui un nom';

  @override
  String get envelopeCash => 'Liquide dedans';

  @override
  String get paidFrom => 'Payé avec';

  @override
  String get paidByCard => 'Carte ou banque';

  @override
  String billDueTomorrow(String name) {
    return '$name à payer demain';
  }

  @override
  String get billRemindersChannel => 'Rappels de factures';

  @override
  String get suggestedRecurring => 'Ça revient chaque mois ?';

  @override
  String get makeRecurring => 'Rendre récurrent';

  @override
  String get syncLocalOnly =>
      'Enregistré sur ce téléphone. La synchronisation démarre une fois connecté.';

  @override
  String syncPending(int count) {
    return 'En attente de synchronisation : $count';
  }

  @override
  String get syncDone => 'Tout est synchronisé';

  @override
  String get catFood => 'Alimentation';

  @override
  String get catCoffee => 'Café';

  @override
  String get catTransport => 'Transport';

  @override
  String get catLouageTaxi => 'Louage et taxi';

  @override
  String get catFuel => 'Carburant';

  @override
  String get catRent => 'Loyer';

  @override
  String get catBills => 'Factures STEG et SONEDE';

  @override
  String get catPhoneRecharge => 'Recharge téléphone';

  @override
  String get catInternet => 'Internet';

  @override
  String get catFamily => 'Famille';

  @override
  String get catGoingOut => 'Sorties';

  @override
  String get catHealth => 'Santé et pharmacie';

  @override
  String get catEducation => 'Études';

  @override
  String get catClothes => 'Vêtements';

  @override
  String get catOccasions => 'Fêtes et occasions';

  @override
  String get catOtherExpense => 'Autres dépenses';

  @override
  String get catSalary => 'Salaire';

  @override
  String get catFreelance => 'Freelance';

  @override
  String get catFamilySupport => 'Aide familiale';

  @override
  String get catOtherIncome => 'Autres revenus';

  @override
  String get logIn => 'Se connecter';

  @override
  String get signUp => 'Créer un compte';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get yourName => 'Votre prénom';

  @override
  String get yourNameRequired => 'Entrez votre prénom';

  @override
  String get email => 'E-mail';

  @override
  String get emailInvalid => 'Entrez un e-mail valide';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRequired => 'Entrez votre mot de passe';

  @override
  String get passwordRule =>
      '8 caractères minimum, avec des lettres et des chiffres';

  @override
  String get noAccount => 'Pas de compte ? Créer un compte';

  @override
  String get haveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get loginFailed => 'E-mail ou mot de passe incorrect';

  @override
  String get signUpFailed =>
      'Impossible de créer le compte. Cet e-mail est peut-être déjà utilisé.';

  @override
  String get checkEmail =>
      'Confirmez votre compte avec le lien reçu par e-mail, puis connectez-vous.';

  @override
  String get catHome => 'Logement';

  @override
  String get catShopping => 'Achats';

  @override
  String get catLeisure => 'Loisirs';

  @override
  String get catScholarship => 'Bourse';

  @override
  String get catGift => 'Cadeau';

  @override
  String get catOther => 'Autre';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get currency => 'Devise';

  @override
  String get monthlyIncome => 'Revenu mensuel';

  @override
  String get payday => 'Jour de paie';

  @override
  String get starterBudget => 'Budget de départ';

  @override
  String get start => 'Commencer';

  @override
  String get pet => 'Compagnon';

  @override
  String get petHealthy => 'En forme : budget respecté';

  @override
  String get petWorried => 'Inquiet : vous dépensez vite';

  @override
  String get petSick => 'Malade : budget dépassé';

  @override
  String petStreak(int days) {
    return 'Jours de suite : $days';
  }

  @override
  String get wrapped => 'Récap du mois';

  @override
  String get share => 'Partager';

  @override
  String get wrappedTopCategory => 'Catégorie principale';

  @override
  String get wrappedBiggest => 'Plus grosse dépense';

  @override
  String get wrappedSaved => 'Épargne du mois';

  @override
  String get wrappedOverspent => 'Dépassement du mois';

  @override
  String get wrappedQuietDays => 'Jours sans dépense';

  @override
  String get wrappedEntries => 'Opérations notées';

  @override
  String get studentMode => 'Mode étudiant';

  @override
  String get allowanceAmount => 'Bourse ou argent de poche';

  @override
  String get studentApplied => 'Budget étudiant appliqué';

  @override
  String get canIAfford => 'Je peux me le permettre ?';

  @override
  String get price => 'Prix';

  @override
  String get affordYes => 'Oui';

  @override
  String get affordCareful => 'Prudence';

  @override
  String get affordNo => 'Non';

  @override
  String affordShort(String left) {
    return 'Il ne reste que $left ce mois-ci après les factures.';
  }

  @override
  String affordOverBudget(String over) {
    return 'Vous dépasseriez votre budget du mois de $over.';
  }

  @override
  String affordEnvelope(String name, String left) {
    return 'Votre enveloppe $name le couvre (reste $left).';
  }

  @override
  String affordOverToday(String perDay) {
    return 'Plus que le disponible du jour : il resterait $perDay pour aujourd\'hui.';
  }

  @override
  String affordFits(String perDay) {
    return 'Ça rentre dans le disponible du jour : il resterait $perDay pour aujourd\'hui.';
  }

  @override
  String get seasonRamadan => 'Ramadan';

  @override
  String get seasonEidAdha => 'Aïd el-Kébir';

  @override
  String get seasonBackToSchool => 'Rentrée scolaire';

  @override
  String get seasonSummer => 'Été';

  @override
  String seasonIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Commence dans $days jours',
      one: 'Commence demain',
      zero: 'Commence aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String seasonSaveHint(String extra, String monthly) {
    return 'L\'an dernier : $extra de plus que d\'habitude. Mettez de côté $monthly par mois.';
  }

  @override
  String get scanReceipt => 'Scanner un ticket';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get receiptUnreadable =>
      'Total introuvable sur ce ticket. Saisissez la transaction à la main.';

  @override
  String get sharedBudgets => 'Budgets partagés';

  @override
  String get addSharedBudget => 'Nouveau budget partagé';

  @override
  String get noSharedBudgets =>
      'Partagez les dépenses avec un conjoint, des colocataires ou la famille.';

  @override
  String get sharedMembers =>
      'Membres (e-mails ou noms, séparés par des virgules)';

  @override
  String get sharedMembersRequired => 'Ajoutez au moins deux personnes';

  @override
  String get addSharedExpense => 'Nouvelle dépense partagée';

  @override
  String get paidBy => 'Payé par';

  @override
  String get splitBetween => 'Partager entre';

  @override
  String get whoOwesWhom => 'Qui doit quoi';

  @override
  String get allSettled => 'Tout est réglé';

  @override
  String owesTo(String from, String to, String amount) {
    return '$from doit $amount à $to';
  }

  @override
  String get navHome => 'Accueil';

  @override
  String get navMore => 'Plus';

  @override
  String get monthSection => 'Ce mois';

  @override
  String get tools => 'Outils';

  @override
  String get qaAdd => 'Ajouter';

  @override
  String get qaScan => 'Scanner';

  @override
  String get qaAfford => 'Je peux ?';

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String get yourCash => 'Votre liquide';

  @override
  String get noBudgetShort => 'Pas encore de budget';

  @override
  String billsDue(String amount) {
    return 'Factures à venir : $amount';
  }

  @override
  String get leftToSpend => 'Reste à dépenser';

  @override
  String get lastSixMonths => '6 derniers mois';
}
