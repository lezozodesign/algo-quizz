import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_service.dart';
import 'quiz_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final ApiService apiService = ApiService();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController confirmEmailController = TextEditingController();

  bool isLoading = false;
  String errorMessage = "";

  // --- Connexion / Inscription avec vérification des 2 emails ---
  Future<void> loginUser() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    String email = emailController.text.trim();
    String confirmEmail = confirmEmailController.text.trim();

    if (email.isEmpty || confirmEmail.isEmpty) {
      setState(() {
        errorMessage = "Veuillez entrer et confirmer votre email.";
        isLoading = false;
      });
      return;
    }

    if (email != confirmEmail) {
      setState(() {
        errorMessage = "Les deux emails ne correspondent pas.";
        isLoading = false;
      });
      return;
    }

    try {
      bool success = await apiService.login(email);

      if (success) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("user_email", email);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => QuizPage()),
        );
      } else {
        setState(() {
          errorMessage = "Échec de connexion, email invalide.";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Erreur: $e. Veuillez réessayer.";
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    confirmEmailController.dispose();
    super.dispose();
  }

  // --- Champ de texte personnalisé ---
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(color: Colors.white70),
        prefixIcon: Icon(prefixIcon, color: Colors.white70),
        suffixIcon: Icon(Icons.alternate_email, color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.white),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
      keyboardType: keyboardType,
    );
  }

  // --- Info compte Démo ---
  Widget _buildDemoAccountInfo() {
    return Container(
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.only(top: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Compte Démo",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Email: demo@example.com",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        // Fond dégradé
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 29, 16, 59),
              const Color.fromARGB(255, 5, 6, 19),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 400,
                minHeight: 400,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 40,
                      horizontal: 25,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Titre
                        Text(
                          "Bienvenue",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Entrez votre email deux fois pour continuer",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 30),

                        // Champ Email
                        _buildTextField(
                          controller: emailController,
                          labelText: "Email",
                          prefixIcon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 20),

                        // Champ Confirmation Email
                        _buildTextField(
                          controller: confirmEmailController,
                          labelText: "Confirmez l'Email",
                          prefixIcon: Icons.mark_email_read,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 30),

                        // Bouton
                        isLoading
                            ? CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                              )
                            : SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF5A4FCF),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    padding:
                                        EdgeInsets.symmetric(vertical: 16),
                                  ),
                                  onPressed: loginUser,
                                  child: Text(
                                    "Commencer le Quiz",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                        SizedBox(height: 20),

                        // Message d'erreur
                        if (errorMessage.isNotEmpty) ...[
                          Text(
                            errorMessage,
                            style: TextStyle(
                                color: Colors.redAccent, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        ],

                        // Infos Démo
                        _buildDemoAccountInfo(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
