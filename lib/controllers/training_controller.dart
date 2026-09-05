import 'package:flutter/material.dart';
import '../models/training_model.dart';
import '../services/database_service.dart';

class TrainingController with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  // Quiz State
  final Map<int, int?> _selectedOptions = {}; // QuestionIndex -> SelectedOptionIndex
  int _currentQuestionIndex = 0;
  bool _isSubmitting = false;
  double _lastQuizScore = 0.0;

  bool get isSubmitting => _isSubmitting;
  double get lastQuizScore => _lastQuizScore;
  int get currentQuestionIndex => _currentQuestionIndex;

  int? getSelectedOption(int questionIndex) => _selectedOptions[questionIndex];

  void selectOption(int questionIndex, int optionIndex) {
    _selectedOptions[questionIndex] = optionIndex;
    notifyListeners();
  }

  void nextQuestion(int totalQuestions) {
    if (_currentQuestionIndex < totalQuestions - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void resetQuiz() {
    _selectedOptions.clear();
    _currentQuestionIndex = 0;
    _lastQuizScore = 0.0;
    _isSubmitting = false;
    notifyListeners();
  }

  Future<bool> submitQuiz({
    required String userId,
    required String userName,
    required String brandName,
    required String brandLogoUrl,
    required TrainingModuleModel module,
  }) async {
    if (module.questions.isEmpty) return false;

    _isSubmitting = true;
    notifyListeners();

    try {
      int correctAnswers = 0;
      final questions = module.questions;

      // 1. Calculate Quiz score
      for (int i = 0; i < questions.length; i++) {
        if (_selectedOptions[i] == questions[i].correctIndex) {
          correctAnswers++;
        }
      }

      _lastQuizScore = (correctAnswers / questions.length) * 100;
      bool isPassed = _lastQuizScore >= 80;

      // 2. If score >= 80%: Update progress to 100% (1.0)
      await _dbService.updateUserTrainingProgress(
        userId,
        module.id,
        isPassed ? 1.0 : (module.progressPercent > 0.5 ? module.progressPercent : 0.5),
        isPassed,
      );

      if (isPassed) {
        // 3. Unlock/Save certificate record
        final certId = "CERT_${userId.substring(0, 5)}_${module.id}";
        final now = DateTime.now();
        final formattedDate = "${now.day}/${now.month}/${now.year}";

        final certificate = CertificateModel(
          certificateId: certId,
          userId: userId,
          userName: userName,
          moduleName: module.title,
          brandName: brandName,
          completedDate: formattedDate,
          brandLogoUrl: brandLogoUrl,
        );

        await _dbService.saveCertificate(certificate);
      }

      _isSubmitting = false;
      notifyListeners();
      return isPassed;
    } catch (e) {
      _isSubmitting = false;
      notifyListeners();
      debugPrint("Quiz Submission Error: $e");
      return false;
    }
  }
}
