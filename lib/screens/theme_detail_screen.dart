import 'package:flutter/material.dart';

import '../models/mot.dart';
import '../models/theme_darija.dart';
import '../services/api_service.dart';
import '../widgets/bouton_favori.dart';
import 'etude_screen.dart';
import 'modifier_mot_screen.dart';
import 'quiz_screen.dart';

/// Détail d'un thème : liste des mots avec modification et suppression par glissement.
class ThemeDetailScreen extends StatefulWidget {
  const ThemeDetailScreen({super.key, required this.theme});

  final ThemeDarija theme;

  @override
  State<ThemeDetailScreen> createState() => _ThemeDetailScreenState();
}

class _ThemeDetailScreenState extends State<ThemeDetailScreen> {
  // `late` : initialisé paresseusement au premier accès, quand `widget` existe.
  late final List<Mot> _mots = List<Mot>.of(widget.theme.mots);

  Future<void> _modifier(Mot mot) async {
    final misAJour = await Navigator.push<Mot>(
      context,
      MaterialPageRoute(builder: (_) => ModifierMotScreen(mot: mot)),
    );

    if (misAJour == null || !mounted) return;

    setState(() {
      final index = _mots.indexWhere((m) => m.id == misAJour.id);
      if (index != -1) _mots[index] = misAJour;
    });
  }

  Future<bool> _confirmerSuppression(Mot mot) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce mot ?'),
        content: Text('« ${mot.darija} » sera supprimé définitivement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true) return false;

    try {
      await ApiService.supprimerMot(mot.id);
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.theme.nom)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Arrivée de l'animation Hero venue de la carte de l'accueil.
          Hero(
            tag: 'theme-${widget.theme.nom}',
            child: Row(
              children: [
                Icon(widget.theme.icone, size: 32, color: c.primary),
                const SizedBox(width: 12),
                Text(
                  '${_mots.length} mots',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final Mot mot in _mots)
            Dismissible(
              key: ValueKey<int>(mot.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: Theme.of(context).colorScheme.error,
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) => _confirmerSuppression(mot),
              onDismissed: (_) {
                setState(() => _mots.removeWhere((m) => m.id == mot.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('« ${mot.darija} » supprimé')),
                );
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(mot.darija),
                  subtitle: Text('${mot.francais} · ${mot.niveau}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(mot.arabe, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => _modifier(mot),
                        tooltip: 'Modifier',
                        icon: const Icon(Icons.edit),
                      ),
                      BoutonFavori(id: mot.id),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EtudeScreen(theme: widget.theme)),
            ),
            icon: const Icon(Icons.school),
            label: const Text("Commencer l'étude"),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => QuizScreen(theme: widget.theme)),
            ),
            icon: const Icon(Icons.lightbulb),
            label: const Text('Faire le quiz'),
          ),
        ],
      ),
    );
  }
}
