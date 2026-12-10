import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/visite.dart';
import 'formulaire_visite_screen.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});
  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  final _recherche = TextEditingController();
  final _db = DatabaseHelper.instance;
  List<Visite> _resultats = [];

Future<void> _chercher() async {
  final r = await _db.historique(nom: _recherche.text);
  setState(() => _resultats = r);
  }

@override
  void initState() { super.initState(); _chercher(); }

@override
  Widget build(BuildContext context) {
    final heure = DateFormat.Hm('fr');
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des visites')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _recherche,
              decoration: InputDecoration(
                labelText: 'Rechercher par nom',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(icon: const Icon(Icons.close), onPressed: (){
                  _recherche.clear(); _chercher(); 
                }),
              ),
              onChanged: (_) => _chercher(),
            ),
          ),
          Expanded(
            child: _resultats.isEmpty
            ? const Center(child: Text('Aucune visite trouvée'))
            : ListView.builder(
              itemCount: _resultats.length,
              itemBuilder: (_, i) {
                final v = _resultats[i];
                return ListTile(
                  title: Text('${v.nomVisiteur} - ${v.date}'),
                  subtitle: Text(
                    'Arrivée : ${heure.format(v.heureArrivee)} · '
                    'Depart : ${v.heureDepart == null ? '_' : heure.format(v.heureDepart!)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await _db.deleteVisite(v.idVisite!);
                      _chercher();
                    },
                  ),
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(
                      builder: (_) => FormulaireVisiteScreen(visite: v),
                    ));
                    _chercher();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}