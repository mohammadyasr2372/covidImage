import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:projectco/question_data_model.dart';

// Stateful widget for each question
class QuestionWidget extends StatefulWidget {
  final QuestionData questionData;
  final Function(String) onAnswerChanged;
  final Function(double) onCertaintyChanged;

  QuestionWidget({
    required this.questionData,
    required this.onAnswerChanged,
    required this.onCertaintyChanged,
  });

  @override
  _QuestionWidgetState createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.questionData.questionText.tr(),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            // Radio buttons for options
            ...widget.questionData.options.map((option) => RadioListTile(
                  title: Text(option.tr()),
                  value: option,
                  groupValue: widget.questionData.selectedAnswer,
                  onChanged: (value) {
                    setState(() {
                      widget.questionData.selectedAnswer = value.toString();
                    });
                    widget.onAnswerChanged(value.toString());
                  },
                )),
            SizedBox(height: 10),
            // Certainty slider
            Text('Certainty Level:'.tr()),
            Slider(
              value: widget.questionData.certainty,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              label: widget.questionData.certainty.toStringAsFixed(1),
              onChanged: (value) {
                setState(() {
                  widget.questionData.certainty = value;
                });
                widget.onCertaintyChanged(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}