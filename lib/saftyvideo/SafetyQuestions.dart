import 'package:flutter/material.dart';
import 'ThankYouPage.dart';

class SafetyQuestions extends StatefulWidget {
  @override
  _SafetyQuestionsState createState() => _SafetyQuestionsState();
}

class _SafetyQuestionsState extends State<SafetyQuestions> {
  Map<String, String> userAnswers = {};
  Map<String, String> correctAnswers = {
    'Q1': 'C',
    'Q2': 'B',
    'Q3': 'B'
  };

  void _submitAnswers() {
    bool allCorrect = true;
    correctAnswers.forEach((key, value) {
      if (userAnswers[key] != value) {
        allCorrect = false;
      }
    });

    if (allCorrect) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ThankYouPage()),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Incorrect Answers"),
          content: Text("Please review your answers and try again."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Safety Questions'),
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      _buildQuestion(
                        'Question 1: What is the most common safety hazard in a workshop?',
                        'Q1',
                        ['A. Electrical hazards', 'B. Chemical hazards', 'C. Tripping hazards', 'D. Fire hazards'],
                      ),
                      _buildQuestion(
                        'Question 2: What should you do if you see a spillage on the floor?',
                        'Q2',
                        ['A. Ignore it and walk away', 'B. Notify a supervisor and clean it up', 'C. Leave it for someone else to clean up', 'D. Walk around it carefully'],
                      ),
                      _buildQuestion(
                        'Question 3: What is the correct way to lift heavy objects?',
                        'Q3',
                        ['A. Bend your back and lift with your arms', 'B. Use your legs and keep your back straight', 'C. Lift with your arms only', 'D. Ask someone else to lift it for you'],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _submitAnswers,
                    child: Text('Submit'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(String questionText, String questionKey, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          questionText,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        ...options.map((option) => _buildOption(questionKey, option)).toList(),
        SizedBox(height: 20),
      ],
    );
  }

  Widget _buildOption(String questionKey, String optionText) {
    String option = optionText.substring(0, 1); // Extract option letter
    String text = optionText.substring(3); // Extract option text
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: () {
          setState(() {
            userAnswers[questionKey] = option;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
            color: userAnswers[questionKey] == null
                ? Colors.white
                : userAnswers[questionKey] == option
                    ? (userAnswers[questionKey] == correctAnswers[questionKey]
                        ? Colors.green
                        : Colors.red)
                    : Colors.white,
          ),
          child: Row(
            children: [
              Text(
                option,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
