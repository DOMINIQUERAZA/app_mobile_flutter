part of 'inscription_bloc.dart';

abstract class InscriptionEvent extends Equatable {
  const InscriptionEvent();

  @override
  List<Object?> get props => [];
}

// Passer à l'étape suivante
class EtapeSuivante extends InscriptionEvent {
  final Map<String, dynamic> donneesEtape;

  const EtapeSuivante({required this.donneesEtape});

  @override
  List<Object?> get props => [donneesEtape];
}

// Revenir à l'étape précédente
class EtapePrecedente extends InscriptionEvent {}

// Soumettre le formulaire
class SoumettreFormulaire extends InscriptionEvent {}

// Réinitialiser le formulaire
class ReinitialisationFormulaire extends InscriptionEvent {}

// Mettre à jour les données d'une étape
class MettreAJourDonnees extends InscriptionEvent {
  final Map<String, dynamic> donnees;

  const MettreAJourDonnees({required this.donnees});

  @override
  List<Object?> get props => [donnees];
}