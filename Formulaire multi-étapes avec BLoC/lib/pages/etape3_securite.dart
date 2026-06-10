import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/inscription_bloc.dart';

class Etape3Securite extends StatefulWidget {
  const Etape3Securite({Key? key}) : super(key: key);

  @override
  State<Etape3Securite> createState() => _Etape3SecuriteState();
}

class _Etape3SecuriteState extends State<Etape3Securite> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _motDePasseController;
  late TextEditingController _confirmationController;
  late TextEditingController _questionSecreteController;
  bool _afficherMotDePasse = false;
  bool _afficherConfirmation = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<InscriptionBloc>().state as InscriptionEtape3;
    _motDePasseController = TextEditingController(text: state.formulaireData.motDePasse);
    _confirmationController = TextEditingController(text: state.formulaireData.motDePasse);
    _questionSecreteController = TextEditingController(text: state.formulaireData.questionSecrete);
  }

  @override
  void dispose() {
    _motDePasseController.dispose();
    _confirmationController.dispose();
    _questionSecreteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InscriptionBloc>().state as InscriptionEtape3;

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            
            // Section résumé
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Résumé de vos informations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    ...state.formulaireData.resume.entries.map((entry) =>
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 120,
                              child: Text(
                                '${entry.key}:',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(entry.value),
                            ),
                          ],
                        ),
                      ),
                    ).toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            const Text(
              'Informations de sécurité',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _motDePasseController,
              obscureText: !_afficherMotDePasse,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _afficherMotDePasse ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _afficherMotDePasse = !_afficherMotDePasse;
                    });
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: state.erreurs['motDePasse'],
                helperText: '8 caractères min, 1 majuscule, 1 chiffre',
              ),
              onChanged: (value) {
                context.read<InscriptionBloc>().add(
                  MettreAJourDonnees(donnees: {'motDePasse': value}),
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmationController,
              obscureText: !_afficherConfirmation,
              decoration: InputDecoration(
                labelText: 'Confirmer le mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _afficherConfirmation ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _afficherConfirmation = !_afficherConfirmation;
                    });
                  },
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: state.erreurs['confirmation'],
              ),
              onChanged: (value) {
                // Forcer la validation
                if (_formKey.currentState != null) {
                  _formKey.currentState!.validate();
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _questionSecreteController,
              decoration: InputDecoration(
                labelText: 'Question secrète',
                hintText: 'Ex: Quel est le nom de votre premier animal ?',
                prefixIcon: const Icon(Icons.question_answer),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: state.erreurs['questionSecrete'],
              ),
              onChanged: (value) {
                context.read<InscriptionBloc>().add(
                  MettreAJourDonnees(donnees: {'questionSecrete': value}),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      context.read<InscriptionBloc>().add(EtapePrecedente());
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Précédent'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final motDePasse = _motDePasseController.text;
                      final confirmation = _confirmationController.text;
                      
                      // Mettre à jour le mot de passe
                      context.read<InscriptionBloc>().add(
                        MettreAJourDonnees(donnees: {'motDePasse': motDePasse}),
                      );
                      
                      // Soumettre avec vérification
                      context.read<InscriptionBloc>().add(SoumettreFormulaire());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('S\'inscrire'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}