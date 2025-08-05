import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:projectco/question_data_model.dart';
import 'package:projectco/question_widget.dart';


// Stateful widget for the diagnosis page
class DiagnosisPage extends StatefulWidget {
  @override
  _DiagnosisPageState createState() => _DiagnosisPageState();
}

class _DiagnosisPageState extends State<DiagnosisPage> {
  // Initial list with the first question
  List<QuestionData> questions = [
    QuestionData(
      questionText: 'What is the nature of the pain?',
      options: [
        'Pressing pain',
        'Stabbing pain',
        'Heartburn',
        'Pain with breathing',
        'Localized pain',
        'Anxiety / Panic',
        'Numbness / Dizziness'
      ],
    ),
  ];

  // Function to determine the next question based on the current question and answer
  QuestionData? getNextQuestion(String currentQuestion, String selectedAnswer) {
    if (currentQuestion == 'What is the nature of the pain?') {
      if (selectedAnswer == 'Pressing pain') {
        return QuestionData(
          questionText: 'When did the pain start?',
          options: ['After exertion', 'While resting', 'More than 30 minutes'],
        );
      } else if (selectedAnswer == 'Heartburn') {
        return QuestionData(
          questionText: 'When does the pain occur?',
          options: ['After eating', 'When lying down'],
        );
      } else if (selectedAnswer == 'Stabbing pain') {
        return QuestionData(
          questionText: 'How did the pain start?',
          options: ['Sudden with shortness of breath', 'With cough or fever'],
        );
      } else if (selectedAnswer == 'Pain with breathing') {
        return QuestionData(
          questionText: 'What are the associated symptoms?',
          options: ['Fever and cough', 'Coughing up blood', 'Superficial pain'],
        );
      } else if (selectedAnswer == 'Localized pain') {
        return QuestionData(
          questionText: 'When do you feel the pain?',
          options: ['During movement', 'When pressing', 'After exercise'],
        );
      } else if (selectedAnswer == 'Anxiety / Panic') {
        return QuestionData(
          questionText: 'How long do the symptoms last?',
          options: ['Short episodes', 'Continuous'],
        );
      } else if (selectedAnswer == 'Numbness / Dizziness') {
        return QuestionData(
          questionText: 'Is the pain accompanied by chest pain?',
          options: ['Yes', 'No'],
        );
      }
    } else if (currentQuestion == 'When did the pain start?') {
      if (selectedAnswer == 'After exertion') {
        return QuestionData(
          questionText: 'Does the pain disappear with rest?',
          options: ['Yes', 'No'],
        );
      } else if (selectedAnswer == 'While resting') {
        return QuestionData(
          questionText: 'Is there sweating or nausea?',
          options: ['Yes', 'No'],
        );
      } else if (selectedAnswer == 'More than 30 minutes') {
        return QuestionData(
          questionText: 'Does pain improve when bending forward?',
          options: ['Yes', 'No'],
        );
      }
    } else if (currentQuestion == 'When does the pain occur?') {
      return QuestionData(
        questionText: 'Do antacids relieve the pain?',
        options: ['Yes', 'No'],
      );
    } else if (currentQuestion == 'How did the pain start?') {
      if (selectedAnswer == 'With cough or fever') {
        return QuestionData(
          questionText: 'Is the cough with phlegm?',
          options: ['Yes', 'No'],
        );
      }
    } else if (currentQuestion == 'How long do the symptoms last?') {
      if (selectedAnswer == 'Short episodes') {
        return QuestionData(
          questionText: 'Does pain occur during stress?',
          options: ['Yes', 'No'],
        );
      } else {
        return QuestionData(
          questionText: 'Do you feel heart palpitations?',
          options: ['Yes', 'No'],
        );
      }
    } else if (currentQuestion == 'Is the pain accompanied by chest pain?') {
      if (selectedAnswer == 'Yes') {
        return QuestionData(
          questionText: 'What is the intensity of pain/dizziness?',
          options: ['Severe', 'Mild'],
        );
      } else {
        return QuestionData(
          questionText: 'Do you feel tingling in the limbs?',
          options: ['Yes', 'No'],
        );
      }
    }
    return null; // No next question means the path ends
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chest Pain Diagnosis'.tr()),
        actions: [
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'en') {
                context.setLocale(Locale('en'));
              } else if (value == 'ar') {
                context.setLocale(Locale('ar'));
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'en',
                child: Text('English'),
              ),
              PopupMenuItem<String>(
                value: 'ar',
                child: Text('العربية'),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // List of questions
            Expanded(
              child: ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  return QuestionWidget(
                    questionData: questions[index],
                    onAnswerChanged: (newAnswer) {
                      setState(() {
                        questions[index].selectedAnswer = newAnswer;
                        // Remove all subsequent questions if answer changes
                        if (index < questions.length - 1) {
                          questions = questions.sublist(0, index + 1);
                        }
                        // Add next question if there is one
                        if (newAnswer.isNotEmpty) {
                          QuestionData? nextQuestion = getNextQuestion(
                              questions[index].questionText, newAnswer);
                          if (nextQuestion != null) {
                            questions.add(nextQuestion);
                          }
                        }
                      });
                    },
                    onCertaintyChanged: (newCertainty) {
                      setState(() {
                        questions[index].certainty = newCertainty;
                      });
                    },
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            // Show Finish button when the last question is answered and no next question exists
            if (questions.isNotEmpty &&
                questions.last.selectedAnswer.isNotEmpty &&
                getNextQuestion(questions.last.questionText,
                        questions.last.selectedAnswer) ==
                    null)
              ElevatedButton(
                onPressed: () {
                  // Collect answers
                  Map<String, dynamic> answers = {};
                  for (int i = 0; i < questions.length; i++) {
                    answers['question_$i'] = questions[i].selectedAnswer;
                    answers['cf_question_$i'] = questions[i].certainty;
                  }
                  // Show summary dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Answer Summary'.tr()),
                      content: Text(answers.toString()),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('OK'.tr()),
                        ),
                      ],
                    ),
                  );
                },
                child: Text('Finish'.tr()),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
