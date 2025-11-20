import 'question.dart';

class Quiz {
  final String id;
  final String title;
  final List<Question> questions;
  final int perQuestionSeconds;

  Quiz({
    required this.id,
    required this.title,
    required this.questions,
    this.perQuestionSeconds = 15,
  });
}

// Sample data
final sampleQuizzes = <Quiz>[
  Quiz(
    id: 'gk1',
    title: 'General Knowledge',
    perQuestionSeconds: 15,
    questions: [
      Question(
        text: 'Capital of France?',
        options: ['Berlin', 'Madrid', 'Paris', 'Rome'],
        correctIndex: 2,
      ),
      Question(
        text: '5 + 7 = ?',
        options: ['10', '12', '13', '11'],
        correctIndex: 1,
      ),
      Question(
        text: 'Which planet is known as the Red Planet?',
        options: ['Mars', 'Venus', 'Jupiter', 'Saturn'],
        correctIndex: 0,
      ),
      Question(
        text: 'Flutter is developed by?',
        options: ['Microsoft', 'Google', 'Apple', 'Facebook'],
        correctIndex: 1,
      ),
      Question(
        text: 'HTML stands for?',
        options: [
          'Hyperlinks and Text Markup Language',
          'HyperText Markup Language',
          'Home Tool Markup Language',
          'HyperText Markdown Language'
        ],
        correctIndex: 1,
      ),
    ],
  ),
];
