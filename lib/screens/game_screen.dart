import 'package:flutter/material.dart';
import '../data/game_data.dart';

class GameScreen extends StatefulWidget {
  final int nombreJoueurs;

  const GameScreen({super.key, required this.nombreJoueurs});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _joueurActuel = 1;
  String _defiText = 'Clique sur Action ou Vérité !';
  bool _choixFait = false;
  String _typeDefi = '';
  String _personneActuelle = 'Joueur 1';

  @override
  void initState() {
    super.initState();
    GameData.reinitialiser();
  }

  void _choisirAction() {
    final personne = 'Joueur $_joueurActuel';
    if (!GameData.peutChoisirAction(personne)) {
      _showChoixBloqueSnackbar('Tu ne peux pas choisir Action 3 fois de suite !');
      return;
    }

    setState(() {
      _defiText = GameData.choisirAction(personne);
      _typeDefi = 'ACTION';
      _choixFait = true;
      _personneActuelle = personne;
    });
  }

  void _choisirVerite() {
    final personne = 'Joueur $_joueurActuel';
    if (!GameData.peutChoisirVerite(personne)) {
      _showChoixBloqueSnackbar('Tu ne peux pas choisir Vérité 3 fois de suite !');
      return;
    }

    setState(() {
      _defiText = GameData.choisirVerite(personne);
      _typeDefi = 'VÉRITÉ';
      _choixFait = true;
      _personneActuelle = personne;
    });
  }

  void _showChoixBloqueSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _joueurSuivant() {
    setState(() {
      _joueurActuel++;
      if (_joueurActuel > widget.nombreJoueurs) {
        _joueurActuel = 1;
      }
      _defiText = 'Clique sur Action ou Vérité !';
      _typeDefi = '';
      _choixFait = false;
      _personneActuelle = 'Joueur $_joueurActuel';
    });
  }

  Color _getColorByNiveau() {
    final niveau = GameData.getNiveauIndex();
    switch (niveau) {
      case 0: return Colors.green;
      case 1: return Colors.orange;
      case 2: return Colors.red;
      case 3: return Colors.purple;
      default: return Colors.blue;
    }
  }

  Widget _buildProgressionBarre() {
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(5),
      ),
      child: Stack(
        children: [
          Container(
            width: MediaQuery.of(context).size.width * GameData.getProgressionPourcentage(),
            decoration: BoxDecoration(
              color: _getColorByNiveau(),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Action ou Vérité'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Carte du joueur actuel
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.purple.shade700],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'C\'EST À',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'JOUEUR $_joueurActuel',
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${widget.nombreJoueurs} joueurs • Tour ${GameData.getTourActuel()}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Barre de progression
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            GameData.getNiveauActuel(),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _getColorByNiveau(),
                            ),
                          ),
                          Text(
                            GameData.getProgressionTexte(),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildProgressionBarre(),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Simple', style: TextStyle(fontSize: 12, color: Colors.green)),
                          Text('Moyen', style: TextStyle(fontSize: 12, color: Colors.orange)),
                          Text('Osé', style: TextStyle(fontSize: 12, color: Colors.red)),
                          Text('Très Osé', style: TextStyle(fontSize: 12, color: Colors.purple)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Carte du défi
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: _typeDefi.isEmpty ? Colors.amber[50] :
                    _typeDefi == 'ACTION' ? Colors.red[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      if (_typeDefi.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _typeDefi == 'ACTION'
                                ? Colors.red
                                : Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _typeDefi,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      if (_typeDefi.isNotEmpty) const SizedBox(height: 15),
                      Text(
                        _defiText,
                        style: TextStyle(
                          fontSize: _defiText.length > 100 ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_typeDefi.isEmpty)
                        const SizedBox(height: 10),
                      if (_typeDefi.isEmpty)
                        Column(
                          children: [
                            const Icon(
                              Icons.touch_app,
                              size: 40,
                              color: Colors.orange,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Niveau ${GameData.getNiveauActuel()} • Tour ${GameData.getTourActuel() + 1}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Indicateur des choix disponibles
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildIndicateurChoix(
                        'ACTION',
                        Icons.run_circle,
                        Colors.red,
                        GameData.peutChoisirAction(_personneActuelle),
                      ),
                      _buildIndicateurChoix(
                        'VÉRITÉ',
                        Icons.question_mark,
                        Colors.blue,
                        GameData.peutChoisirVerite(_personneActuelle),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Boutons Action/Vérité
              Row(
                children: [
                  Expanded(
                    child: Opacity(
                      opacity: GameData.peutChoisirAction(_personneActuelle) ? 1.0 : 0.5,
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: GameData.peutChoisirAction(_personneActuelle)
                              ? [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ]
                              : null,
                        ),
                        child: ElevatedButton(
                          onPressed: GameData.peutChoisirAction(_personneActuelle)
                              ? _choisirAction
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.run_circle,
                                size: 40,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'ACTION',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!GameData.peutChoisirAction(_personneActuelle))
                                const Text(
                                  '(Bloqué)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Opacity(
                      opacity: GameData.peutChoisirVerite(_personneActuelle) ? 1.0 : 0.5,
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: GameData.peutChoisirVerite(_personneActuelle)
                              ? [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ]
                              : null,
                        ),
                        child: ElevatedButton(
                          onPressed: GameData.peutChoisirVerite(_personneActuelle)
                              ? _choisirVerite
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.question_mark,
                                size: 40,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'VÉRITÉ',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!GameData.peutChoisirVerite(_personneActuelle))
                                const Text(
                                  '(Bloqué)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Bouton Joueur Suivant
              Container(
                width: double.infinity,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(_choixFait ? 0.4 : 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _choixFait ? _joueurSuivant : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _choixFait ? Colors.green : Colors.grey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.navigate_next, size: 30),
                      const SizedBox(width: 10),
                      const Text(
                        'JOUEUR SUIVANT',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicateurChoix(String type, IconData icon, Color color, bool disponible) {
    return Column(
      children: [
        Icon(
          icon,
          size: 30,
          color: disponible ? color : Colors.grey,
        ),
        const SizedBox(height: 5),
        Text(
          type,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: disponible ? color : Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Icon(
          disponible ? Icons.check_circle : Icons.block,
          size: 16,
          color: disponible ? Colors.green : Colors.red,
        ),
      ],
    );
  }
}