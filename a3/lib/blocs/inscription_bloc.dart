import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/formulaire_data.dart';

part 'inscription_event.dart';
part 'inscription_state.dart';

class InscriptionBloc extends Bloc<InscriptionEvent, InscriptionState> {
  InscriptionBloc()
      : super(InscriptionEtape1(
          formulaireData: FormulaireData(dateNaissance: DateTime.now()),
        )) {
    on<EtapeSuivante>(_onEtapeSuivante);
    on<EtapePrecedente>(_onEtapePrecedente);
    on<SoumettreFormulaire>(_onSoumettreFormulaire);
    on<ReinitialisationFormulaire>(_onReinitialisationFormulaire);
    on<MettreAJourDonnees>(_onMettreAJourDonnees);
  }

  // Validation de l'étape 1
  Map<String, String> _validerEtape1(FormulaireData data) {
    final erreurs = <String, String>{};

    if (data.prenom.trim().isEmpty) {
      erreurs['prenom'] = 'Le prénom est requis';
    } else if (data.prenom.length < 2) {
      erreurs['prenom'] = 'Le prénom doit contenir au moins 2 caractères';
    }

    if (data.nom.trim().isEmpty) {
      erreurs['nom'] = 'Le nom est requis';
    } else if (data.nom.length < 2) {
      erreurs['nom'] = 'Le nom doit contenir au moins 2 caractères';
    }

    final now = DateTime.now();
    final age = now.year - data.dateNaissance.year;
    if (age < 18) {
      erreurs['dateNaissance'] = 'Vous devez avoir au moins 18 ans';
    }

    return erreurs;
  }

  // Validation de l'étape 2
  Map<String, String> _validerEtape2(FormulaireData data) {
    final erreurs = <String, String>{};

    // Validation email
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (data.email.trim().isEmpty) {
      erreurs['email'] = 'L\'email est requis';
    } else if (!emailRegex.hasMatch(data.email)) {
      erreurs['email'] = 'Format d\'email invalide';
    }

    // Validation téléphone
    final telephoneClean = data.telephone.replaceAll(RegExp(r'[^0-9]'), '');
    if (data.telephone.trim().isEmpty) {
      erreurs['telephone'] = 'Le téléphone est requis';
    } else if (telephoneClean.length < 10) {
      erreurs['telephone'] = 'Le téléphone doit contenir au moins 10 chiffres';
    }

    if (data.adresse.trim().isEmpty) {
      erreurs['adresse'] = 'L\'adresse est requise';
    } else if (data.adresse.length < 5) {
      erreurs['adresse'] = 'L\'adresse est trop courte';
    }

    return erreurs;
  }

  // Validation de l'étape 3
  Map<String, String> _validerEtape3(FormulaireData data, String confirmation) {
    final erreurs = <String, String>{};

    // Validation mot de passe
    if (data.motDePasse.isEmpty) {
      erreurs['motDePasse'] = 'Le mot de passe est requis';
    } else {
      if (data.motDePasse.length < 8) {
        erreurs['motDePasse'] = 'Le mot de passe doit contenir au moins 8 caractères';
      }
      if (!data.motDePasse.contains(RegExp(r'[A-Z]'))) {
        erreurs['motDePasse'] = 'Le mot de passe doit contenir au moins une majuscule';
      }
      if (!data.motDePasse.contains(RegExp(r'[0-9]'))) {
        erreurs['motDePasse'] = 'Le mot de passe doit contenir au moins un chiffre';
      }
    }

    // Validation confirmation
    if (confirmation.isEmpty) {
      erreurs['confirmation'] = 'Veuillez confirmer le mot de passe';
    } else if (data.motDePasse != confirmation) {
      erreurs['confirmation'] = 'Les mots de passe ne correspondent pas';
    }

    if (data.questionSecrete.trim().isEmpty) {
      erreurs['questionSecrete'] = 'La question secrète est requise';
    }

    return erreurs;
  }

  // Gestion de l'étape suivante
  Future<void> _onEtapeSuivante(
    EtapeSuivante event,
    Emitter<InscriptionState> emit,
  ) async {
    final currentState = state;
    FormulaireData currentData;

    // Récupérer les données actuelles selon l'état
    if (currentState is InscriptionEtape1) {
      currentData = currentState.formulaireData;
    } else if (currentState is InscriptionEtape2) {
      currentData = currentState.formulaireData;
    } else if (currentState is InscriptionEtape3) {
      currentData = currentState.formulaireData;
    } else {
      return;
    }

    // Mettre à jour avec les nouvelles données
    final updatedData = currentData.copyWith(
      prenom: event.donneesEtape['prenom'] ?? currentData.prenom,
      nom: event.donneesEtape['nom'] ?? currentData.nom,
      dateNaissance: event.donneesEtape['dateNaissance'] ?? currentData.dateNaissance,
      email: event.donneesEtape['email'] ?? currentData.email,
      telephone: event.donneesEtape['telephone'] ?? currentData.telephone,
      adresse: event.donneesEtape['adresse'] ?? currentData.adresse,
      motDePasse: event.donneesEtape['motDePasse'] ?? currentData.motDePasse,
      questionSecrete: event.donneesEtape['questionSecrete'] ?? currentData.questionSecrete,
    );

    // Déterminer l'étape actuelle et valider
    if (currentState is InscriptionEtape1) {
      final erreurs = _validerEtape1(updatedData);
      if (erreurs.isNotEmpty) {
        emit(InscriptionEtape1(formulaireData: updatedData, erreurs: erreurs));
        return;
      }
      emit(InscriptionEtape2(formulaireData: updatedData));
    } 
    else if (currentState is InscriptionEtape2) {
      final erreurs = _validerEtape2(updatedData);
      if (erreurs.isNotEmpty) {
        emit(InscriptionEtape2(formulaireData: updatedData, erreurs: erreurs));
        return;
      }
      emit(InscriptionEtape3(formulaireData: updatedData));
    }
  }

  // Gestion de l'étape précédente
  void _onEtapePrecedente(
    EtapePrecedente event,
    Emitter<InscriptionState> emit,
  ) {
    final currentState = state;
    FormulaireData currentData;

    if (currentState is InscriptionEtape2) {
      currentData = currentState.formulaireData;
      emit(InscriptionEtape1(formulaireData: currentData));
    } 
    else if (currentState is InscriptionEtape3) {
      currentData = currentState.formulaireData;
      emit(InscriptionEtape2(formulaireData: currentData));
    }
  }

  // Gestion de la soumission
  Future<void> _onSoumettreFormulaire(
    SoumettreFormulaire event,
    Emitter<InscriptionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InscriptionEtape3) return;

    final data = currentState.formulaireData;

    // Valider à nouveau l'étape 3
    // Note: La confirmation est stockée séparément, on utilise une variable temporaire
    final erreurs = _validerEtape3(data, data.motDePasse);
    if (erreurs.isNotEmpty) {
      emit(InscriptionEtape3(formulaireData: data, erreurs: erreurs));
      return;
    }

    // Afficher l'état de chargement
    emit(InscriptionEnCours(formulaireData: data));

    // Simuler un appel API
    await Future.delayed(const Duration(seconds: 2));

    // Simuler un succès ou un échec aléatoire (pour démonstration)
    final success = true; // Toujours succès pour l'exemple

    if (success) {
      emit(InscriptionReussie(email: data.email));
    } else {
      emit(InscriptionEchec(
        erreur: 'Une erreur est survenue lors de l\'inscription',
        formulaireData: data,
      ));
    }
  }

  // Réinitialisation du formulaire
  void _onReinitialisationFormulaire(
    ReinitialisationFormulaire event,
    Emitter<InscriptionState> emit,
  ) {
    emit(InscriptionEtape1(
      formulaireData:  FormulaireData(dateNaissance: DateTime.now()),
    ));
  }

  // Mise à jour des données sans changer d'étape
  void _onMettreAJourDonnees(
    MettreAJourDonnees event,
    Emitter<InscriptionState> emit,
  ) {
    final currentState = state;
    FormulaireData currentData;

    if (currentState is InscriptionEtape1) {
      currentData = currentState.formulaireData;
      final updatedData = currentData.copyWith(
        prenom: event.donnees['prenom'] ?? currentData.prenom,
        nom: event.donnees['nom'] ?? currentData.nom,
        dateNaissance: event.donnees['dateNaissance'] ?? currentData.dateNaissance,
      );
      emit(InscriptionEtape1(formulaireData: updatedData));
    } 
    else if (currentState is InscriptionEtape2) {
      currentData = currentState.formulaireData;
      final updatedData = currentData.copyWith(
        email: event.donnees['email'] ?? currentData.email,
        telephone: event.donnees['telephone'] ?? currentData.telephone,
        adresse: event.donnees['adresse'] ?? currentData.adresse,
      );
      emit(InscriptionEtape2(formulaireData: updatedData));
    }
  }
}