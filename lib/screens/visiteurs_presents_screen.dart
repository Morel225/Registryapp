import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:registryapp/db/database_helper.dart';
import '../models/visite.dart';
import 'formulaire_visite_screen.dart';

class VisiteursPresentsScreen extends StatefulWidget {
  const VisiteursPresentsScreen({super.key});

@override
  State<VisiteursPresentsScreen> createState() =>
      _VisiteursPresentsScreenState();
}

class _VisiteursPresentsScreenState extends State<VisiteursPresentsScreen> {
  final _db = DatabaseHelper.instance;
  List<Visite> _presents = [];
  int _compteJour = 0;

  @override
    void initState() { super.initState(); _charger(); }

  
  Future<void> _charger() async {
    final presents = await _db.visiteursPresents();
    final compte = await _db.nombreVisiteursDuJour();
    setState(() { _presents = presents; _compteJour = compte;});
  }


  Future<void> _enregistrerDepart(Visite v) async {
    await _db.enregistrerDepart(v.idVisite!);
      _charger();
  }


  Future<void> _supprimer(Visite v) async {
    await _db.deleteVisite(v.idVisite!);
    _charger();
  }

  @override
    Widget build(BuildContext context) {
      final heure = DateFormat.Hm('fr');
      return Scaffold(
        appBar: AppBar(
          title: const Text('Visiteurs présents'),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Historique',
              onPressed: () => Navigator.pushNamed(context, '/historique'),
            ),
          ],
        ),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                leading: const Icon(Icons.groups, color: Colors.indigo),
                title: Text('$_compteJour visiteur(s) aujourd\'hui'),
              ),
            ),
            Expanded(
              child: _presents.isEmpty
                  ? const Center(child: Text('Aucun visiteur présent'))
                  : ListView.builder(
                      itemCount: _presents.length,
                      itemBuilder: (_, i) {
                        final v = _presents[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            title: Text(v.nomVisiteur),
                            subtitle: Text(
                              'Visite ${v.personneVisitee} - ${v.motif}\nArrivé à ${heure.format(v.heureArrivee)}'
                            ),

                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.logout, color: Colors.green),
                                  tooltip: 'Enregistrer le départ',
                                  onPressed: () => _enregistrerDepart(v),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _supprimer(v),
                                ),
                              ],
                            ),
                            onTap: () async {
                              await Navigator.push(context, MaterialPageRoute(
                                builder: (_) => FormulaireVisiteScreen(visite: v),
                              ));
                              _charger();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.person_add),
          label: const Text('Arrivée'),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(
              builder: (_) => const FormulaireVisiteScreen(), 
            ));
            _charger();
          },
        ),
      );
    }
}