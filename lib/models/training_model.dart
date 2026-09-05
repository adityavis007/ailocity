class BrandModel {
  final String id;
  final String name;
  final String logoUrl;
  final String category;

  BrandModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'logoUrl': logoUrl,
      'category': category,
    };
  }

  factory BrandModel.fromMap(Map<String, dynamic> map, String docId) {
    return BrandModel(
      id: docId,
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'] ?? '',
      category: map['category'] ?? '',
    );
  }
}

class QuizQuestion {
  final String questionText;
  final List<String> options;
  final int correctIndex;

  QuizQuestion({
    required this.questionText,
    required this.options,
    required this.correctIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'questionText': questionText,
      'options': options,
      'correctIndex': correctIndex,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      questionText: map['questionText'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
    );
  }
}

class TrainingNote {
  final String title;
  final String content;

  TrainingNote({required this.title, required this.content});

  Map<String, dynamic> toMap() {
    return {'title': title, 'content': content};
  }

  factory TrainingNote.fromMap(Map<String, dynamic> map) {
    return TrainingNote(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
    );
  }
}

class TrainingModuleModel {
  final String id;
  final String brandId;
  final String title;
  final String duration;
  final double progressPercent;
  final String demoVideoUrl; // Dedicated field for top player
  final List<String> reelVideoUrls;
  final List<TrainingNote> notes;
  final List<QuizQuestion> questions;
  final String description;

  TrainingModuleModel({
    required this.id,
    required this.brandId,
    required this.title,
    required this.duration,
    this.progressPercent = 0.0,
    this.demoVideoUrl = "",
    required this.reelVideoUrls,
    required this.notes,
    required this.questions,
    this.description = "",
  });

  TrainingModuleModel copyWith({
    String? id,
    String? brandId,
    String? title,
    String? duration,
    double? progressPercent,
    String? demoVideoUrl,
    List<String>? reelVideoUrls,
    List<TrainingNote>? notes,
    List<QuizQuestion>? questions,
    String? description,
  }) {
    return TrainingModuleModel(
      id: id ?? this.id,
      brandId: brandId ?? this.brandId,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      progressPercent: progressPercent ?? this.progressPercent,
      demoVideoUrl: demoVideoUrl ?? this.demoVideoUrl,
      reelVideoUrls: reelVideoUrls ?? this.reelVideoUrls,
      notes: notes ?? this.notes,
      questions: questions ?? this.questions,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'brandId': brandId,
      'title': title,
      'duration': duration,
      'progressPercent': progressPercent,
      'demoVideoUrl': demoVideoUrl,
      'reelVideoUrls': reelVideoUrls,
      'notes': notes.map((n) => n.toMap()).toList(),
      'questions': questions.map((q) => q.toMap()).toList(),
      'description': description,
    };
  }

  factory TrainingModuleModel.fromMap(Map<String, dynamic> map, String docId) {
    return TrainingModuleModel(
      id: docId,
      brandId: map['brandId'] ?? '',
      title: map['title'] ?? '',
      duration: map['duration'] ?? '',
      progressPercent: (map['progressPercent'] as num?)?.toDouble() ?? 0.0,
      demoVideoUrl: map['demoVideoUrl'] ?? '',
      reelVideoUrls: List<String>.from(map['reelVideoUrls'] ?? []),
      notes: (map['notes'] as List? ?? [])
          .map((n) => TrainingNote.fromMap(Map<String, dynamic>.from(n)))
          .toList(),
      questions: (map['questions'] as List? ?? [])
          .map((q) => QuizQuestion.fromMap(Map<String, dynamic>.from(q)))
          .toList(),
      description: map['description'] ?? '',
    );
  }
}

class UserProgressModel {
  final String userId;
  final String moduleId;
  final double completionPercent;
  final bool isCompleted;
  final String certificateUrl;

  UserProgressModel({
    required this.userId,
    required this.moduleId,
    required this.completionPercent,
    required this.isCompleted,
    required this.certificateUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'moduleId': moduleId,
      'completionPercent': completionPercent,
      'isCompleted': isCompleted,
      'certificateUrl': certificateUrl,
    };
  }

  factory UserProgressModel.fromMap(Map<String, dynamic> map) {
    return UserProgressModel(
      userId: map['userId'] ?? '',
      moduleId: map['moduleId'] ?? '',
      completionPercent: (map['completionPercent'] as num?)?.toDouble() ?? 0.0,
      isCompleted: map['isCompleted'] ?? false,
      certificateUrl: map['certificateUrl'] ?? '',
    );
  }
}

class CertificateModel {
  final String certificateId;
  final String userId;
  final String userName;
  final String moduleName;
  final String brandName;
  final String completedDate;
  final String brandLogoUrl;

  CertificateModel({
    required this.certificateId,
    required this.userId,
    required this.userName,
    required this.moduleName,
    required this.brandName,
    required this.completedDate,
    required this.brandLogoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'certificateId': certificateId,
      'userId': userId,
      'userName': userName,
      'moduleName': moduleName,
      'brandName': brandName,
      'completedDate': completedDate,
      'brandLogoUrl': brandLogoUrl,
    };
  }

  factory CertificateModel.fromMap(Map<String, dynamic> map, String docId) {
    return CertificateModel(
      certificateId: docId,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      moduleName: map['moduleName'] ?? '',
      brandName: map['brandName'] ?? '',
      completedDate: map['completedDate'] ?? '',
      brandLogoUrl: map['brandLogoUrl'] ?? '',
    );
  }
}
