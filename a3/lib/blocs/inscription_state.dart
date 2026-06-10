part of 'inscription_bloc.dart';

abstract class InscriptionState extends Equatable {
  const InscriptionState();

  @override
  List<Object?> get props => [];
}

// Étape 1 - Informations personnelles
class InscriptionEtape1 extends InscriptionState {
  final FormulaireData formulaireData;
  final Map<String, String> erreurs;

  const InscriptionEtape1({
    required this.formulaireData,
    this.erreurs = const {},
  });

  @override
  List<Object?> get props => [formulaireData, erreurs];
}

// Étape 2 - Coordonnées
class InscriptionEtape2 extends InscriptionState {
  final FormulaireData formulaireData;
  final Map<String, String> erreurs;

  const InscriptionEtape2({
    required this.formulaireData,
    this.erreurs = const {},
  });

  @override
  List<Object?> get props => [formulaireData, erreurs];
}

// Étape 3 - Sécurité (avec résumé)
class InscriptionEtape3 extends InscriptionState {
  final FormulaireData formulaireData;
  final Map<String, String> erreurs;

  const InscriptionEtape3({
    required this.formulaireData,
    this.erreurs = const {},
  });

  @override
  List<Object?> get props => [formulaireData, erreurs];
}

// En cours de soumission
class InscriptionEnCours extends InscriptionState {
  final FormulaireData formulaireData;

  const InscriptionEnCours({required this.formulaireData});

  @override
  List<Object?> get props => [formulaireData];
}

// Inscription réussie
class InscriptionReussie extends InscriptionState {
  final String email;

  const InscriptionReussie({required this.email});

  @override
  List<Object?> get props => [email];
}

// Inscription échouée
class InscriptionEchec extends InscriptionState {
  final String erreur;
  final FormulaireData formulaireData;

  const InscriptionEchec({
    required this.erreur,
    required this.formulaireData,
  });

  @override
  List<Object?> get props => [erreur, formulaireData];
}