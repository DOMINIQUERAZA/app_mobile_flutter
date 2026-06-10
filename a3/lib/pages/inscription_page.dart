import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/inscription_bloc.dart';
import '../widgets/progression_indicator.dart';
import 'etape1_personnelles.dart';
import 'etape2_coordonnees.dart';
import 'etape3_securite.dart';

class InscriptionPage extends StatelessWidget {
  const InscriptionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InscriptionBloc(),
      child: const InscriptionView(),
    );
  }
}

class InscriptionView extends StatelessWidget {
  const InscriptionView({Key? key}) : super(key: key);
  
  get context => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inscription'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Réinitialiser'),
                  content: const Text('Voulez-vous vraiment réinitialiser le formulaire ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<InscriptionBloc>().add(ReinitialisationFormulaire());
                        Navigator.pop(ctx);
                      },
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<InscriptionBloc, InscriptionState>(
        listener: (context, state) {
          if (state is InscriptionReussie) {
            _showSuccessDialog(context, state.email);
          } else if (state is InscriptionEchec) {
            _showErrorDialog(context, state.erreur);
          }
        },
        builder: (context, state) {
          if (state is InscriptionEnCours) {
            return _buildLoadingView();
          }

          if (state is InscriptionReussie) {
            return _buildSuccessView(state.email);
          }

          // Déterminer l'étape actuelle
          int etapeActuelle = 1;
          Widget etapeWidget = const SizedBox();
          
          if (state is InscriptionEtape1) {
            etapeActuelle = 1;
            etapeWidget = const Etape1Personnelles();
          } else if (state is InscriptionEtape2) {
            etapeActuelle = 2;
            etapeWidget = const Etape2Coordonnees();
          } else if (state is InscriptionEtape3) {
            etapeActuelle = 3;
            etapeWidget = const Etape3Securite();
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ProgressionIndicator(etapeActuelle: etapeActuelle),
                Expanded(child: etapeWidget),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Inscription en cours...'),
        ],
      ),
    );
  }

  Widget _buildSuccessView(String email) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 24),
            const Text(
              'Inscription réussie !',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Bienvenue, vous êtes inscrit avec : $email'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                context.read<InscriptionBloc>().add(ReinitialisationFormulaire());
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Nouvelle inscription'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Succès'),
          ],
        ),
        content: Text('Inscription réussie avec : $email'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<InscriptionBloc>().add(ReinitialisationFormulaire());
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String erreur) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Erreur'),
          ],
        ),
        content: Text(erreur),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}