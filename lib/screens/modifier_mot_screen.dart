import 'package:flutter/material.dart';

import '../models/mot.dart';
import '../services/api_service.dart';
import '../services/validation_form.dart';

/// Formulaire de modification d'un mot existant (mise à jour via PUT).
class ModifierMotScreen extends StatefulWidget {
  const ModifierMotScreen({super.key, required this.mot});

  final Mot mot;

  @override
  State<ModifierMotScreen> createState() => _ModifierMotScreenState();
}

class _ModifierMotScreenState extends State<ModifierMotScreen> {
  final _cle = GlobalKey<FormState>();
  late final TextEditingController _darija;
  late final TextEditingController _arabe;
  late final TextEditingController _francais;
  late final TextEditingController _exemple;
  late final TextEditingController _exempleFr;
  late String _niveau;
  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    _darija = TextEditingController(text: widget.mot.darija);
    _arabe = TextEditingController(text: widget.mot.arabe);
    _francais = TextEditingController(text: widget.mot.francais);
    _exemple = TextEditingController(text: widget.mot.exemple);
    _exempleFr = TextEditingController(text: widget.mot.exemplefr);
    _niveau = widget.mot.niveau;
  }

  @override
  void dispose() {
    _darija.dispose();
    _arabe.dispose();
    _francais.dispose();
    _exemple.dispose();
    _exempleFr.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (!_cle.currentState!.validate()) return;

    setState(() => _envoiEnCours = true);
    try {
      final motMisAJour = await ApiService.modifierMot(
        id: widget.mot.id,
        darija: _darija.text.trim(),
        arabe: _arabe.text.trim(),
        francais: _francais.text.trim(),
        niveau: _niveau,
        exemple: _exemple.text.trim(),
        exemplefr: _exempleFr.text.trim(),
        theme: widget.mot.theme,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mot modifié ✅')),
      );
      Navigator.pop(context, motMisAJour);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) setState(() => _envoiEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier un mot')),
      body: Form(
        key: _cle,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _darija,
              validator: (v) => champObligatoire(v, 'Le mot en darija'),
              decoration: const InputDecoration(
                labelText: 'Mot en darija',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _arabe,
              decoration: const InputDecoration(
                labelText: 'Écriture arabe (facultatif)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _francais,
              validator: (v) => champObligatoire(v, 'La traduction'),
              decoration: const InputDecoration(
                labelText: 'Traduction en français',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _niveau,
              validator: (v) =>
                  (v == null || !niveauValide(v)) ? 'Niveau invalide' : null,
              decoration: const InputDecoration(
                labelText: 'Niveau',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Débutant', child: Text('Débutant')),
                DropdownMenuItem(
                  value: 'Intermédiaire',
                  child: Text('Intermédiaire'),
                ),
                DropdownMenuItem(value: 'Avancé', child: Text('Avancé')),
              ],
              onChanged: (valeur) => setState(() => _niveau = valeur!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _exemple,
              decoration: const InputDecoration(
                labelText: 'Exemple en darija (facultatif)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _exempleFr,
              validator: (v) =>
                  _exemple.text.trim().isNotEmpty &&
                      (v == null || v.trim().isEmpty)
                  ? 'Traduisez aussi votre exemple'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Exemple traduit',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _envoiEnCours ? null : _envoyer,
              icon: _envoiEnCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_envoiEnCours ? 'Enregistrement...' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
