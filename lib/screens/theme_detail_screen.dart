import 'package:flutter/material.dart';

import '../models/mot.dart';
import '../models/theme_darija.dart';
import '../widgets/bouton_favori.dart';
import '../widgets/verre.dart';
import 'etude_screen.dart';
import 'quiz_screen.dart';

/// Détail d'un thème en surfaces de verre, avec l'arrivée du Hero.
class ThemeDetailScreen extends StatelessWidget {
  const ThemeDetailScreen({super.key, required this.theme});

  final ThemeDarija theme;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return PageVerre(
      titre: theme.nom,
      retour: true,
      enfant: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        children: [
          // Arrivée de l'animation Hero venue de la carte de l'accueil.
          Hero(
            tag: 'theme-${theme.nom}',
            child: Verre(
              child: Row(
                children: [
                  Icon(theme.icone, size: 32, color: c.primary),
                  const SizedBox(width: 12),
                  Text(
                    '${theme.mots.length} mots',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: c.onSurface),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final Mot mot in theme.mots)
            Verre(
              child: ListTile(
                title: Text(mot.darija, style: TextStyle(color: c.onSurface)),
                subtitle: Text(
                  '${mot.francais} · ${mot.niveau}',
                  style: TextStyle(color: c.onSurfaceVariant),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mot.arabe,
                      style: TextStyle(fontSize: 18, color: c.onSurface),
                    ),
                    const SizedBox(width: 4),
                    BoutonFavori(id: mot.id),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EtudeScreen(theme: theme)),
            ),
            icon: const Icon(Icons.school),
            label: const Text("Commencer l'étude"),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => QuizScreen(theme: theme)),
            ),
            icon: const Icon(Icons.lightbulb),
            label: const Text('Faire le quiz'),
          ),
        ],
      ),
    );
  }
}
