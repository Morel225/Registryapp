import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/visite.dart';

class FormulaireVisiteScreen extends StatefulWidget {
  final Visite? visite; //null - nouvel enregistrement
  const FormulaireVisiteScreen({super.key, this.visite});
  @override
  State<FormulaireVisiteScreen> createState() => _FormulaireVisiteScreenState();
}

class _FormulaireVisiteScreenState extends State<FormulaireVisiteScreen> {
  final _formkey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _tel = TextEditingController();
  final _pers = TextEditingController();
  final _motif = TextEditingController();
  final _db = DatabaseHelper.instance;

  @override
    void initState() {
      super.initState();
      final v = widget.visite;
      if (v != null) {
        _nom.text = v.nomVisiteur;
        _tel.text = v.telephone;
        _pers.text = v.personneVisitee;
        _motif.text = v.motif;
      }
    }

    Future<void> _enregistrer() async {
      if (!_formkey.currentState!.validate()) return;
      final now = DateTime.now();
      final date =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final v = Visite(
        idVisite: widget.visite?.idVisite,
        nomVisiteur: _nom.text.trim(),
        telephone: _tel.text.trim(),
        personneVisitee: _pers.text.trim(),
        motif: _motif.text.trim(),
        heureArrivee: widget.visite?.heureArrivee ?? now,
        heureDepart: widget.visite?.heureDepart,
        date: date,
      );
      if (widget.visite == null) {
        await _db.insertVisite(v);
      } else {
        await _db.updateVisite(v);
      }
      if(mounted) Navigator.pop(context);
    }
  @override
    Widget build(BuildContext context) {
      final edition = widget.visite != null;
      return Scaffold(
        appBar: AppBar(title: Text(edition ? 'Modifier la visite' : 'Enregistrement d\'une arrivée')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formkey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nom,
                  decoration: const InputDecoration(labelText: 'Nom du visiteur'),
                  validator: (v) => (v == null || v.isEmpty) ? 'champ requis' : null,
                ),
                TextFormField(
                  controller: _tel,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                  keyboardType: TextInputType.phone,
                ),
                TextFormField(
                  controller: _pers,
                  decoration: const InputDecoration(labelText: 'Personne visitée'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
                ),
                TextFormField(
                  controller: _motif,
                  decoration: const InputDecoration(labelText: 'Motif de la visite'),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.save),
                  label: Text(edition ? 'Mettre à jour' : 'Enregistrer'),
                  onPressed: _enregistrer,
                ),
              ],
            ),
          ),
        ),
      );
    }
}