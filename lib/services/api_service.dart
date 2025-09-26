
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz.dart';

// 💡 Nouveau modèle pour les stats utilisateur
class UserStats {
  final String nickname;
  final int totalScore;
  final int themesCompleted; // Nombre de thèmes parcourus

  UserStats({
    required this.nickname,
    required this.totalScore,
    required this.themesCompleted,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      nickname: json['nickname'] ?? 'Utilisateur',
      totalScore: json['total_score'] ?? 0,
      themesCompleted: json['themes_completed'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'total_score': totalScore,
        'themes_completed': themesCompleted,
      };
}

class ApiService {
  final String baseUrl = "http://127.0.0.1:8000/api"; // adapte avec ton IP locale

  // Sauvegarder le token après connexion
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
  }

  // Récupérer le token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // Supprimer le token (logout)
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  // Connexion (login)
  Future<bool> login(String email) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String token = data["token"];
      await saveToken(token);
      return true;
    } else {
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    final token = await getToken();
    if (token == null) return;

    await http.post(
      Uri.parse("$baseUrl/logout"),
      headers: {"Authorization": "Bearer $token"},
    );

    await clearToken();
  }

  // Récupérer les quizzes protégés
  Future<List<Quiz>> fetchQuizzes() async {
    final token = await getToken();
    if (token == null) throw Exception("Pas de token trouvé, reconnectez-vous");

    final response = await http.get(
      Uri.parse("$baseUrl/quizzes"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((quiz) => Quiz.fromJson(quiz)).toList();
    } else {
      throw Exception("Erreur de chargement des quizzes");
    }
  }

  // 💡 NOUVEAU: Récupérer les statistiques utilisateur (Simulé localement)
  Future<UserStats> fetchUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("user_email") ?? "demo@example.com";
    final pseudo = email.split('@').first; // Pseudo = partie avant l'@
    
    // Récupérer les stats stockées localement
    final statsJson = prefs.getString("user_stats_mock");

    if (statsJson != null) {
      final data = json.decode(statsJson);
      // Assurer que le pseudo correspond toujours à l'email
      return UserStats.fromJson({
        ...data, 
        'nickname': pseudo
      });
    }

    // Statistiques par défaut
    return UserStats(nickname: pseudo, totalScore: 0, themesCompleted: 0);
  }

  // 💡 NOUVEAU: Mettre à jour les statistiques de l'utilisateur (Simulé localement)
  Future<void> updateLocalStats(int scoreGained) async {
    final prefs = await SharedPreferences.getInstance();
    final currentStats = await fetchUserStats();

    final newStats = UserStats(
      nickname: currentStats.nickname,
      totalScore: currentStats.totalScore + scoreGained,
      themesCompleted: currentStats.themesCompleted + 1,
    );

    await prefs.setString("user_stats_mock", json.encode(newStats.toJson()));
  }
}