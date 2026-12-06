import '../model/budget_challenge.dart';
import '../model/transaction.dart';

class BudgetChallengeService {
  final List<BudgetChallenge> challenges = [];
  final List<Transaction> transactions = [];

  // Add challenge
  void addChallenge({required BudgetChallenge challenge}) {
    if (challenge.id != null &&
        _findChallengeOrNull(challenge.id) != null) {
      throw Exception('Challenge already exists!');
    }
    if (challenge.name.trim().isEmpty) {
      throw Exception('Challenge name cannot be empty!');
    }
    if (challenge.spendLimit <= 0) {
      throw Exception('Spend limit must be greater than zero!');
    }
    if (challenge.endDate.isBefore(challenge.startDate)) {
      throw Exception('End date cannot be before start date!');
    }
    challenges.add(challenge);
  }

  // Remove challenge
  void removeChallenge({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }
    challenges.remove(challenge);
  }

  // Update challenge
  void updateChallenge({required BudgetChallenge newChallenge}) {
    BudgetChallenge? oldChallenge =
        _findChallengeOrNull(newChallenge.id);

    if (oldChallenge == null) {
      throw Exception('Challenge not found!');
    }
    if (newChallenge.name.trim().isEmpty) {
      throw Exception('Challenge name cannot be empty!');
    }
    if (newChallenge.spendLimit <= 0) {
      throw Exception('Spend limit must be greater than zero!');
    }
    if (newChallenge.endDate.isBefore(newChallenge.startDate)) {
      throw Exception('Invalid challenge dates!');
    }

    oldChallenge.name = newChallenge.name.trim();
    oldChallenge.spendLimit = newChallenge.spendLimit;
    oldChallenge.categoryId = newChallenge.categoryId;
    oldChallenge.startDate = newChallenge.startDate;
    oldChallenge.endDate = newChallenge.endDate;

    // Status is calculated by getStatus()
  }

  // View all challenges
  List<BudgetChallenge> viewAllChallenges() {
    return List.unmodifiable(challenges);
  }

  // Get challenge period
  Duration getChallengePeriod({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }
    return challenge.endDate.difference(challenge.startDate);
  }

  // Get spending limit
  double getChallengeAmount({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }
    return challenge.spendLimit;
  }

  // Calculate total spending
  double getSpendAmount({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }
    double total = 0;

    for (Transaction transaction in transactions) {
      if (transaction.transactionType == TransactionType.expense &&
          transaction.category.id == challenge.categoryId.id &&
          !transaction.createdAt.isBefore(challenge.startDate) &&
          !transaction.createdAt.isAfter(challenge.endDate)) {
        total += transaction.amount;
      }
    }
    return total;
  }

  // Calculate remaining budget
  double getRemainingBudget({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }

    double spent = getSpendAmount(challengeId: challengeId);

    return challenge.spendLimit - spent;
  }

  // Get challenge status
  ChallengeStatus getStatus({required int challengeId}) {
    BudgetChallenge? challenge = _findChallengeOrNull(challengeId);

    if (challenge == null) {
      throw Exception('Challenge not found!');
    }

    double spent = getSpendAmount(challengeId: challengeId);

    if (spent > challenge.spendLimit) {
      challenge.status = ChallengeStatus.overspending;
    } else if (DateTime.now().isAfter(challenge.endDate)) {
      challenge.status = ChallengeStatus.completed;
    } else {
      challenge.status = ChallengeStatus.underspending;
    }
    return challenge.status;
  }

  // Helper: Find challenge
  BudgetChallenge? _findChallengeOrNull(int? challengeId) {
    for (BudgetChallenge challenge in challenges) {
      if (challenge.id == challengeId) {
        return challenge;
      }
    }
    return null;
  }
}