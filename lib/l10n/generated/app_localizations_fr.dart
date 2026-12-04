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
  String get catFood => 'Alimentation';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHome => 'Logement';

  @override
  String get catBills => 'Factures';

  @override
  String get catHealth => 'Santé';

  @override
  String get catShopping => 'Achats';

  @override
  String get catLeisure => 'Loisirs';

  @override
  String get catSalary => 'Salaire';

  @override
  String get catScholarship => 'Bourse';

  @override
  String get catGift => 'Cadeau';

  @override
  String get catOther => 'Autre';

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
  String get wrappedQuietDays => 'Jours sans dépense';

  @override
  String get wrappedEntries => 'Opérations notées';

  @override
  String get studentMode => 'Mode étudiant';

  @override
  String get allowanceAmount => 'Bourse ou argent de poche';

  @override
  String get studentApplied => 'Budget étudiant appliqué';
}
