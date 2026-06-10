class FormulaireData {
  // Étape 1 - Informations personnelles
  final String prenom;
  final String nom;
  final DateTime dateNaissance;

  // Étape 2 - Coordonnées
  final String email;
  final String telephone;
  final String adresse;

  // Étape 3 - Sécurité
  final String motDePasse;
  final String questionSecrete;

  const FormulaireData({
    this.prenom = '',
    this.nom = '',
    required this.dateNaissance,
    this.email = '',
    this.telephone = '',
    this.adresse = '',
    this.motDePasse = '',
    this.questionSecrete = '',
  });

  // Constructeur pour l'étape 1
  factory FormulaireData.etape1({
    required String prenom,
    required String nom,
    required DateTime dateNaissance,
  }) {
    return FormulaireData(
      prenom: prenom,
      nom: nom,
      dateNaissance: dateNaissance,
    );
  }

  // Copie avec mise à jour
  FormulaireData copyWith({
    String? prenom,
    String? nom,
    DateTime? dateNaissance,
    String? email,
    String? telephone,
    String? adresse,
    String? motDePasse,
    String? questionSecrete,
  }) {
    return FormulaireData(
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      motDePasse: motDePasse ?? this.motDePasse,
      questionSecrete: questionSecrete ?? this.questionSecrete,
    );
  }

  // Vérifier si les données de l'étape 1 sont complètes
  bool isEtape1Complete() {
    return prenom.isNotEmpty && nom.isNotEmpty;
  }

  // Vérifier si les données de l'étape 2 sont complètes
  bool isEtape2Complete() {
    return email.isNotEmpty && telephone.isNotEmpty && adresse.isNotEmpty;
  }

  // Vérifier si les données de l'étape 3 sont complètes
  bool isEtape3Complete() {
    return motDePasse.isNotEmpty && questionSecrete.isNotEmpty;
  }

  // Obtenir le résumé pour l'affichage
  Map<String, String> get resume {
    return {
      'Prénom': prenom,
      'Nom': nom,
      'Date de naissance': '${dateNaissance.day}/${dateNaissance.month}/${dateNaissance.year}',
      'Email': email,
      'Téléphone': telephone,
      'Adresse': adresse,
      'Question secrète': questionSecrete,
    };
  }
}