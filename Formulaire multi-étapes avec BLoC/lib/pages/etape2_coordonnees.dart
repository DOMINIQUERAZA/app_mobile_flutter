import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/inscription_bloc.dart';

class Etape2Coordonnees extends StatefulWidget {
  const Etape2Coordonnees({Key? key}) : super(key: key);

  @override
  State<Etape2Coordonnees> createState() => _Etape2CoordonneesState();
}

class _Etape2CoordonneesState extends State<Etape2Coordonnees> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _telephoneController;
  late TextEditingController _adresseController;

  @override
  void initState() {
    super.initState();
    final state = context.read<InscriptionBloc>().state as InscriptionEtape2;
    _emailController = TextEditingController(text: state.formulaireData.email);
    _telephoneController = TextEditingController(text: state.formulaireData.telephone);
    _adresseController = TextEditingController(text: state.formulaireData.adresse);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InscriptionBloc>().state as InscriptionEtape2;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: state.erreurs['email'],
            ),
            onChanged: (value) {
              context.read<InscriptionBloc>().add(
                MettreAJourDonnees(donnees: {'email': value}),
              );
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _telephoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Téléphone',
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: state.erreurs['telephone'],
            ),
            onChanged: (value) {
              context.read<InscriptionBloc>().add(
                MettreAJourDonnees(donnees: {'telephone': value}),
              );
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _adresseController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Adresse',
              prefixIcon: const Icon(Icons.home),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: state.erreurs['adresse'],
            ),
            onChanged: (value) {
              context.read<InscriptionBloc>().add(
                MettreAJourDonnees(donnees: {'adresse': value}),
              );
            },
          ),
          const Spacer(),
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
                    if (_formKey.currentState!.validate()) {
                      context.read<InscriptionBloc>().add(
                        EtapeSuivante(donneesEtape: {
                          'email': _emailController.text,
                          'telephone': _telephoneController.text,
                          'adresse': _adresseController.text,
                        }),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Suivant'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}