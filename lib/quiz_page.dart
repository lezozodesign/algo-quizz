
import 'dart:ui'; 
import 'package:flutter/material.dart';
import 'package:quizapp/models/quiz.dart';
import 'package:quizapp/quiz_detail_page.dart';

import 'services/api_service.dart'; 

class QuizPage extends StatefulWidget {
  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final ApiService apiService = ApiService();
  List<Quiz> quizzes = [];
  bool isLoading = true;
  String errorMessage = "";

  UserStats? userStats; 

  @override
  void initState() {
    super.initState();
    loadQuizzesAndStats(); 
  }


  Future<void> loadQuizzesAndStats() async {

    if (quizzes.isEmpty) { 
      setState(() {
        isLoading = true;
        errorMessage = "";
      });
    }

    try {
      final quizData = await apiService.fetchQuizzes();
      final stats = await apiService.fetchUserStats(); // 💡 Récupération des stats

      setState(() {
        quizzes = quizData;
        userStats = stats;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Erreur lors du chargement: $e";
        isLoading = false;
      });
    }
  }
  

  Widget _buildUserInfoCard() {

    if (userStats == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: LinearProgressIndicator(color: Colors.white),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 27, 19, 19).withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color.fromARGB(255, 10, 6, 6).withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Bienvenue, ${userStats!.nickname} ", // 💡 Affichage du pseudo
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Icon(Icons.account_circle, color: Colors.white, size: 30),
            ],
          ),
          SizedBox(height: 10),
          Divider(color: Colors.white54),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    userStats!.totalScore.toString(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.amberAccent,
                    ),
                  ),
                  Text(
                    "Points Cumulés", // 💡 Affichage des points
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
              Container(
                height: 40,
                width: 1.5,
                color: Colors.white54,
              ),
              Column(
                children: [
                  Text(
                    userStats!.themesCompleted.toString(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.lightGreenAccent,
                    ),
                  ),
                  Text(
                    "Thèmes Parcourus", // 💡 Affichage des thèmes
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // fond en dégradé comme la page login
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color.fromARGB(255, 29, 13, 58), const Color.fromARGB(255, 63, 181, 116)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [

              _buildUserInfoCard(), 

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: Text(
                  "Choisis ton Quiz",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 4,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: isLoading
                    ? Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : errorMessage.isNotEmpty
                        ? Center(
                            child: Text(
                              errorMessage,
                              style: TextStyle(
                                  color: Colors.redAccent, fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(12),
                            itemCount: quizzes.length,
                            itemBuilder: (context, index) {
                              final quiz = quizzes[index];
                              return GestureDetector(
                                onTap: () async {
                                  // Utilisation de await pour attendre le retour du QuizDetailPage
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          QuizDetailPage(quiz: quiz),
                                    ),
                                  );
                                  //  Recharger les stats lorsque l'utilisateur revient
                                  loadQuizzesAndStats(); 
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                        sigmaX: 10, sigmaY: 10),
                                    child: Container(
                                      margin: EdgeInsets.symmetric(vertical: 10),
                                      padding: EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor:
                                                Colors.white.withOpacity(0.3),
                                            child: Icon(
                                              Icons.quiz,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                          ),
                                          SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  quiz.title,
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                SizedBox(height: 5),
                                                Text(
                                                  quiz.description,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white70,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(Icons.arrow_forward_ios,
                                              color: Colors.white70),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}