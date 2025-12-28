import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question_model.dart';

class GameData {
  static late QuestionModel _data;
  static int _niveauActuel = 0; // 0=simple, 1=moyen, 2=osé, 3=très osé
  static int _tourActuel = 0;
  static final List<String> _historiqueChoix = [];
  static final Map<String, int> _choixParPersonne = {};
  static String _dernierePersonne = '';

  static final List<String> _niveaux = ['simple', 'moyen', 'osé', 'très osé'];

  static Future<void> loadData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/questions.json');
      final jsonData = json.decode(jsonString);
      _data = QuestionModel.fromJson(jsonData);
      print('✅ Données chargées: ${_data.verites.length} niveaux');
    } catch (e) {
      print('❌ Erreur de chargement: $e');
      _data = QuestionModel(verites: [], actions: []);
    }
  }

  // Progression automatique basée sur le nombre de tours
  static void _updateNiveau() {
    if (_tourActuel < 10) {
      _niveauActuel = 0; // Niveau 1-10: simple
    } else if (_tourActuel < 25) {
      _niveauActuel = 1; // Niveau 11-25: moyen
    } else if (_tourActuel < 50) {
      _niveauActuel = 2; // Niveau 26-50: osé
    } else {
      _niveauActuel = 3; // Niveau 51+: très osé
    }
  }

  // Vérifie si la personne peut choisir cette option
  static bool peutChoisirAction(String personne) {
    if (_dernierePersonne == personne) {
      // Vérifie l'historique des 2 derniers choix de cette personne
      final derniersChoix = _getDerniersChoixPersonne(personne);
      if (derniersChoix.length >= 2) {
        final derniers2 = derniersChoix.sublist(derniersChoix.length - 2);
        if (derniers2.every((choix) => choix == 'ACTION')) {
          return false; // A déjà choisi ACTION 2 fois d'affilée
        }
      }
    }
    return true;
  }

  static bool peutChoisirVerite(String personne) {
    if (_dernierePersonne == personne) {
      final derniersChoix = _getDerniersChoixPersonne(personne);
      if (derniersChoix.length >= 2) {
        final derniers2 = derniersChoix.sublist(derniersChoix.length - 2);
        if (derniers2.every((choix) => choix == 'VÉRITÉ')) {
          return false; // A déjà choisi VÉRITÉ 2 fois d'affilée
        }
      }
    }
    return true;
  }

  static List<String> _getDerniersChoixPersonne(String personne) {
    final choixPersonne = <String>[];
    for (int i = 0; i < _historiqueChoix.length; i += 2) {
      if (i + 1 < _historiqueChoix.length) {
        final nom = _historiqueChoix[i];
        final choix = _historiqueChoix[i + 1];
        if (nom == personne) {
          choixPersonne.add(choix);
        }
      }
    }
    return choixPersonne;
  }

  // Choisir une action
  static String choisirAction(String personne) {
    _tourActuel++;
    _updateNiveau();
    _historiqueChoix.add(personne);
    _historiqueChoix.add('ACTION');
    _dernierePersonne = personne;

    final niveau = _niveaux[_niveauActuel];
    final category = _data.actions.firstWhere(
          (cat) => cat.niveau == niveau,
      orElse: () => Category(niveau: '', questions: [], defis: []),
    );

    if (category.defis.isEmpty) {
      return _getActionParDefaut();
    }

    // Mélanger et prendre au hasard
    category.defis.shuffle();
    return category.defis.first;
  }

  // Choisir une vérité
  static String choisirVerite(String personne) {
    _tourActuel++;
    _updateNiveau();
    _historiqueChoix.add(personne);
    _historiqueChoix.add('VÉRITÉ');
    _dernierePersonne = personne;

    final niveau = _niveaux[_niveauActuel];
    final category = _data.verites.firstWhere(
          (cat) => cat.niveau == niveau,
      orElse: () => Category(niveau: '', questions: [], defis: []),
    );

    if (category.questions.isEmpty) {
      return _getVeriteParDefaut();
    }

    category.questions.shuffle();
    return category.questions.first;
  }

  // Données par défaut
  static String _getActionParDefaut() {
    final actions = ['Fais 10 pompes', 'Danse 30 secondes', 'Chante une chanson'];
    actions.shuffle();
    return actions.first;
  }

  static String _getVeriteParDefaut() {
    final verites = ['Quel est ton plat préféré ?', 'Quelle est ta couleur préférée ?', 'Quel est ton film préféré ?'];
    verites.shuffle();
    return verites.first;
  }

  // Réinitialiser pour une nouvelle partie
  static void reinitialiser() {
    _niveauActuel = 0;
    _tourActuel = 0;
    _historiqueChoix.clear();
    _choixParPersonne.clear();
    _dernierePersonne = '';
    print('🔄 Partie réinitialisée');
  }

  static String getNiveauActuel() {
    return _niveaux[_niveauActuel].toUpperCase();
  }

  static int getNiveauIndex() {
    return _niveauActuel;
  }

  static int getTourActuel() {
    return _tourActuel;
  }

  static List<String> getNiveaux() {
    return _niveaux;
  }

  // Pour afficher la progression
  static String getProgressionTexte() {
    if (_tourActuel < 10) return 'Débutants ($_tourActuel/10)';
    if (_tourActuel < 25) return 'Intermédiaires ($_tourActuel/25)';
    if (_tourActuel < 50) return 'Avancés ($_tourActuel/50)';
    return 'Experts ($_tourActuel+)';
  }

  static double getProgressionPourcentage() {
    if (_tourActuel < 10) return _tourActuel / 10;
    if (_tourActuel < 25) return (_tourActuel - 10) / 15;
    if (_tourActuel < 50) return (_tourActuel - 25) / 25;
    return 1.0;
  }
}