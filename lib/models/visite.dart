class Visite {
  int ? idVisite;
  String nomVisiteur;
  String telephone;
  String personneVisitee;
  String motif;
  DateTime heureArrivee;
  DateTime ? heureDepart;
  String date; // yyyy MM dd


  Visite({
    this.idVisite,
    required this.nomVisiteur,
    required this.telephone,
    required this.personneVisitee,
    required this.motif,
    required this.heureArrivee,
    this.heureDepart,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    if (idVisite != null) 'id_visite': idVisite,
    'nom_visiteur': nomVisiteur,
    'telephone':telephone,
    'personne_visitee': personneVisitee,
    'motif': motif,
    'heure_arrivee': heureArrivee.millisecondsSinceEpoch,
    'heure_depart': heureDepart?.millisecondsSinceEpoch,
    'date':date,
  };

  factory Visite.fromMap(Map<String, dynamic> map) => Visite(
    idVisite: map['id_visite'] as int?,
    nomVisiteur: map['nom_visiteur'],
    telephone: map['telephone'],
    personneVisitee: map['personne_visitee'],
    motif: map['motif'],
    heureArrivee: DateTime.fromMillisecondsSinceEpoch(map['heure_arrivee']),
    heureDepart: map['heure_depart'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(map['heure_depart']),
    date: map['date'],
  );

}
