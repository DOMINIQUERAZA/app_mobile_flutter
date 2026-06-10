import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/inscription_bloc.dart';

class Etape1Personnelles extends StatefulWidget {
  const Etape1Personnelles({Key? key}) : super(key: key);

  @override
  State<Etape1Personnelles> createState() => _Etape1PersonnellesState();
}

class _Etape1PersonnellesState extends State<Etape1Personnelles> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _prenomController;
  late TextEditingController _nomController;
  late DateTime _dateNaissance;

  @override
  void initState() {
    super.initState();
    final state = context.read<InscriptionBloc>().state as InscriptionEtape1;
    _prenomController = TextEditingController(text: state.formulaireData.prenom);
    _nomController = TextEditingController(text: state.formulaireData.nom);
    _dateNaissance = state.formulaireData.dateNaissance;
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InscriptionBloc>().state as InscriptionEtape1;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          TextFormField(
            controller: _prenomController,
            decoration: InputDecoration(
              labelText: 'Prénom',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: state.erreurs['prenom'],
            ),
            onChanged: (value) {
              context.read<InscriptionBloc>().add(
                MettreAJourDonnees(donnees: {'prenom': value}),
              );
            },
            validator: (value) => state.erreurs['prenom'],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nomController,
            decoration: InputDecoration(
              labelText: 'Nom',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: state.erreurs['nom'],
            ),
            onChanged: (value) {
              context.read<InscriptionBloc>().add(
                MettreAJourDonnees(donnees: {'nom': value}),
              );
            },
            validator: (value) => state.erreurs['nom'],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => _selectionnerDate(context),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date de naissance',
                prefixIcon: const Icon(Icons.cake),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                errorText: state.erreurs['dateNaissance'],
              ),
              child: Text(
                '${_dateNaissance.day}/${_dateNaissance.month}/${_dateNaissance.year}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                context.read<InscriptionBloc>().add(
                  EtapeSuivante(donneesEtape: {
                    'prenom': _prenomController.text,
                    'nom': _nomController.text,
                    'dateNaissance': _dateNaissance,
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
            child: const Text('Suivant', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _selectionnerDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateNaissance,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _dateNaissance = date;
      });
      context.read<InscriptionBloc>().add(
        MettreAJourDonnees(donnees: {'dateNaissance': date}),
      );
    }
  }
}