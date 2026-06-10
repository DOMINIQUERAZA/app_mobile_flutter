import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/photo.dart';

// État du notifier
class PhotosState {
  final List<Photo> photos;
  final int pageCourante;
  final bool isLoading;
  final bool aToutCharge;
  final String? erreur;

  const PhotosState({
    required this.photos,
    required this.pageCourante,
    required this.isLoading,
    required this.aToutCharge,
    this.erreur,
  });

  factory PhotosState.initial() {
    return const PhotosState(
      photos: [],
      pageCourante: 1,
      isLoading: false,
      aToutCharge: false,
      erreur: null,
    );
  }

  PhotosState copyWith({
    List<Photo>? photos,
    int? pageCourante,
    bool? isLoading,
    bool? aToutCharge,
    String? erreur,
  }) {
    return PhotosState(
      photos: photos ?? this.photos,
      pageCourante: pageCourante ?? this.pageCourante,
      isLoading: isLoading ?? this.isLoading,
      aToutCharge: aToutCharge ?? this.aToutCharge,
      erreur: erreur,
    );
  }
}

// Notifier pour gérer la pagination
class PhotosNotifier extends StateNotifier<PhotosState> {
  final Dio _dio;

  PhotosNotifier(this._dio) : super(PhotosState.initial());

  // Charger une page supplémentaire
  Future<void> chargerPage() async {
    // Éviter les doubles chargements
    if (state.isLoading || state.aToutCharge) return;

    state = state.copyWith(isLoading: true, erreur: null);

    try {
      final response = await _dio.get(
        '/v2/list',
        queryParameters: {
          'page': state.pageCourante,
          'limit': 20,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final nouvellesPhotos = data.map((json) => Photo.fromJson(json)).toList();

        // Si moins de 20 photos reçues, c'est la dernière page
        final aToutCharge = nouvellesPhotos.length < 20;

        state = state.copyWith(
          photos: [...state.photos, ...nouvellesPhotos],
          pageCourante: state.pageCourante + 1,
          isLoading: false,
          aToutCharge: aToutCharge,
          erreur: null,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          erreur: 'Erreur ${response.statusCode}: Impossible de charger les photos',
        );
      }
    } on DioException catch (e) {
      String message = 'Erreur réseau';
      if (e.type == DioExceptionType.connectionTimeout) {
        message = 'Timeout de connexion';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        message = 'Timeout de réception';
      } else if (e.type == DioExceptionType.connectionError) {
        message = 'Pas de connexion internet';
      }
      state = state.copyWith(
        isLoading: false,
        erreur: message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        erreur: 'Erreur: ${e.toString()}',
      );
    }
  }

  // Réinitialiser et recommencer depuis la page 1
  Future<void> reinitialiser() async {
    state = PhotosState.initial();
    await chargerPage();
  }

  // Rafraîchir (alias de reinitialiser pour pull-to-refresh)
  Future<void> rafraichir() async {
    await reinitialiser();
  }
}

// Provider pour accéder aux photos
final photosProvider = StateNotifierProvider<PhotosNotifier, PhotosState>((ref) {
  final dio = ref.read(dioProvider);
  return PhotosNotifier(dio);
});

// Provider pour Dio configuré
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://picsum.photos',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
    },
  ));
  return dio;
});