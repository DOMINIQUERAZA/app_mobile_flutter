import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/photos_provider.dart';
import '../providers/view_mode_provider.dart';
import '../widgets/photo_grid_item.dart';
import '../widgets/photo_list_item.dart';
import '../widgets/view_mode_switch.dart';
import 'photo_detail_page.dart';

class GaleriePage extends ConsumerStatefulWidget {
  const GaleriePage({Key? key}) : super(key: key);

  @override
  ConsumerState<GaleriePage> createState() => _GaleriePageState();
}

class _GaleriePageState extends ConsumerState<GaleriePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Charger la première page au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(photosProvider.notifier).chargerPage();
    });
    // Ajouter l'écouteur de scroll
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Déclencher le chargement de la page suivante
      ref.read(photosProvider.notifier).chargerPage();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(photosProvider.notifier).rafraichir();
  }

  @override
  Widget build(BuildContext context) {
    final photosState = ref.watch(photosProvider);
    final viewMode = ref.watch(viewModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galerie Photos'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ViewModeSwitch(),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Contenu principal
            SliverPadding(
              padding: const EdgeInsets.all(8),
              sliver: viewMode == ViewMode.grid
                  ? _buildGridSliver(photosState)
                  : _buildListSliver(photosState),
            ),
            // Indicateur de chargement en bas
            if (photosState.isLoading || !photosState.aToutCharge)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            // Message de fin
            if (photosState.aToutCharge && photosState.photos.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      '✨ Vous avez tout vu ! ✨',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ),
            // Message d'erreur
            if (photosState.erreur != null && photosState.photos.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        photosState.erreur!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(photosProvider.notifier).rafraichir();
                        },
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridSliver(PhotosState state) {
    if (state.photos.isEmpty && state.isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Chargement des photos...'),
            ],
          ),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final photo = state.photos[index];
          return PhotoGridItem(
            photo: photo,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PhotoDetailPage(photo: photo),
                ),
              );
            },
          );
        },
        childCount: state.photos.length,
      ),
    );
  }

  Widget _buildListSliver(PhotosState state) {
    if (state.photos.isEmpty && state.isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Chargement des photos...'),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final photo = state.photos[index];
          return PhotoListItem(
            photo: photo,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PhotoDetailPage(photo: photo),
                ),
              );
            },
          );
        },
        childCount: state.photos.length,
      ),
    );
  }
}