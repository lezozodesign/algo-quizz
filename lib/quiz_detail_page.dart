
import 'package:flutter/material.dart';
import 'models/quiz.dart';
import 'services/api_service.dart'; // Import de l'ApiService

class QuizDetailPage extends StatefulWidget {
  final Quiz quiz;

  QuizDetailPage({required this.quiz});

  @override
  _QuizDetailPageState createState() => _QuizDetailPageState();
}

class _QuizDetailPageState extends State<QuizDetailPage> {
  //  Instanciation de l'ApiService
  final ApiService apiService = ApiService();

  int score = 0;
  int currentQuestion = 0;
  bool answered = false;

  //  NOUVEAU: Enregistrement du score du quiz et retour
  void _saveScoreAndExit() async {
    // Mise à jour des statistiques locales
    try {
      await apiService.updateLocalStats(score);
      print("Score $score et thème terminé mis à jour.");
    } catch (e) {
      print("Erreur lors de la mise à jour des stats: $e");
    }
    
    // Fermer le dialogue et revenir à la page précédente (QuizPage)
    if (mounted) {
      Navigator.pop(context); // Ferme le AlertDialog
      Navigator.pop(context); // Retour à la QuizPage
    }
  }

  void checkAnswer(bool isCorrect) {
    if (answered) return; // empêcher plusieurs clics sur la même question

    setState(() {
      answered = true;
      if (isCorrect) {
        score += 5;
      }

      // Affiche résultat immédiat
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCorrect ? "Bonne réponse (+5)" : "Mauvaise réponse (+0)",
            style: TextStyle(fontSize: 16),
          ),
          duration: Duration(seconds: 1),
        ),
      );

      // Attendre un peu puis passer à la question suivante
      Future.delayed(Duration(seconds: 1), () {
        if (currentQuestion < widget.quiz.questions.length - 1) {
          setState(() {
            currentQuestion++;
            answered = false;
          });
        } else {
          // Fin du quiz -> Résultat
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              title: Text("Résultat du thème"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events,
                      size: 50, color: const Color.fromARGB(255, 11, 7, 17)),
                  SizedBox(height: 10),
                  Text(
                    "Score obtenu : $score / ${widget.quiz.questions.length * 5}",
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    score >= (widget.quiz.questions.length * 5 * 0.75) 
                        ? "Excellent"
                        : score >= (widget.quiz.questions.length * 5 * 0.5)
                            ? "Très bien"
                            : "Continue à t'entraîner",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: Text("Retour"),
                  onPressed: _saveScoreAndExit, //  Appel à la fonction de sauvegarde
                ),
              ],
            ),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.quiz.questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title
            , style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),),
        backgroundColor: const Color.fromARGB(255, 14, 9, 24),
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progression
            LinearProgressIndicator(
              value: (currentQuestion + 1) / widget.quiz.questions.length,
              color: const Color.fromARGB(255, 17, 14, 24),
              backgroundColor: Colors.deepPurple.shade100,
              minHeight: 8,
            ),
            SizedBox(height: 20),

            // Question
            Text(
              "Question ${currentQuestion + 1}/${widget.quiz.questions.length}",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 10),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  question.questionText,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 12, 10, 19)),
                ),
              ),
            ),
            SizedBox(height: 20),

            // Réponses
            Expanded(
              child: ListView(
                children: question.answers.map((answer) {
                  return Card(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      title: Text(answer.answerText),
                      trailing: Icon(Icons.check_circle_outline,
                          color: const Color.fromARGB(255, 22, 16, 34)),
                      onTap: () => checkAnswer(answer.isCorrect),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}