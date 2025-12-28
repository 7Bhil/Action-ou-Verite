import 'package:flutter/material.dart';
import 'dart:math';
import '../data/game_data.dart';

class GameScreen extends StatefulWidget {
  final int nombreJoueurs;

  const GameScreen({super.key, required this.nombreJoueurs});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _joueurActuel = 1;
  String _defiText = 'Choisis Action ou Vérité';
  bool _choixFait = false;
  String _typeDefi = '';
  bool _isSpinning = false;

  @override
  void initState() {
    super.initState();
    GameData.reinitialiser();
  }

  void _selectionnerJoueurAleatoire() async {
    setState(() => _isSpinning = true);

    // Animation de rotation rapide
    final random = Random();
    for (int i = 0; i < 20; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        setState(() {
          _joueurActuel = random.nextInt(widget.nombreJoueurs) + 1;
        });
      }
    }

    // Sélection finale
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) {
      setState(() {
        _joueurActuel = random.nextInt(widget.nombreJoueurs) + 1;
        _isSpinning = false;
      });
    }
  }

  void _choisirAction() {
    final personne = 'Joueur $_joueurActuel';
    if (!GameData.peutChoisirAction(personne)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tu ne peux pas choisir Action 3 fois de suite !'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _defiText = GameData.choisirAction(personne);
      _typeDefi = 'ACTION';
      _choixFait = true;
    });
  }

  void _choisirVerite() {
    final personne = 'Joueur $_joueurActuel';
    if (!GameData.peutChoisirVerite(personne)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tu ne peux pas choisir Vérité 3 fois de suite !'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _defiText = GameData.choisirVerite(personne);
      _typeDefi = 'VÉRITÉ';
      _choixFait = true;
    });
  }

  void _joueurSuivant() {
    setState(() {
      _joueurActuel++;
      if (_joueurActuel > widget.nombreJoueurs) {
        _joueurActuel = 1;
      }
      _defiText = 'Choisis Action ou Vérité';
      _typeDefi = '';
      _choixFait = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final personne = 'Joueur $_joueurActuel';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade400,
              Colors.purple.shade600,
              Colors.pink.shade400,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Text(
                      'Niveau ${GameData.getNiveauActuel()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Joueur actuel
              Column(
                children: [
                  Text(
                    'JOUEUR $_joueurActuel',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Bouton sélection aléatoire
                  ElevatedButton.icon(
                    onPressed: _isSpinning ? null : _selectionnerJoueurAleatoire,
                    icon: Icon(
                      _isSpinning ? Icons.refresh : Icons.shuffle_rounded,
                      size: 20,
                    ),
                    label: Text(
                      _isSpinning ? 'TIRAGE...' : 'JOUEUR ALÉATOIRE',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.25),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Carte du défi
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (_typeDefi.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _typeDefi == 'ACTION'
                                ? [Colors.red.shade400, Colors.red.shade600]
                                : [Colors.blue.shade400, Colors.blue.shade600],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _typeDefi,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    SizedBox(height: _typeDefi.isNotEmpty ? 24 : 0),
                    Text(
                      _defiText,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Boutons Action / Vérité
              if (!_choixFait)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildChoiceButton(
                          label: 'ACTION',
                          icon: Icons.bolt_rounded,
                          colors: [Colors.red.shade400, Colors.red.shade600],
                          enabled: GameData.peutChoisirAction(personne),
                          onPressed: _choisirAction,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildChoiceButton(
                          label: 'VÉRITÉ',
                          icon: Icons.lightbulb_rounded,
                          colors: [Colors.blue.shade400, Colors.blue.shade600],
                          enabled: GameData.peutChoisirVerite(personne),
                          onPressed: _choisirVerite,
                        ),
                      ),
                    ],
                  ),
                ),

              // Bouton Suivant
              if (_choixFait)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton(
                      onPressed: _joueurSuivant,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepPurple,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'SUIVANT',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 24),
                        ],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceButton({
    required String label,
    required IconData icon,
    required List<Color> colors,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: enabled
            ? [
          BoxShadow(
            color: colors[0].withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? colors[0] : Colors.grey.shade400,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: enabled
                ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            )
                : null,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}