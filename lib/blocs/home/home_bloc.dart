import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final SamehadakuApi api;

  HomeBloc({required this.api}) : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshHomeData>(_onRefreshHomeData);
  }

  Future<void> _onLoadHomeData(LoadHomeData event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      final results = await Future.wait([
        api.latest(),
        api.ongoing(),
        api.popular(),
        api.recommendations(),
      ]);

      emit(HomeLoaded(
        latest: results[0] as List,
        ongoing: results[1] as List,
        popular: results[2] as List,
        recommendations: results[3] as List,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onRefreshHomeData(RefreshHomeData event, Emitter<HomeState> emit) async {
    try {
      final results = await Future.wait([
        api.latest(),
        api.ongoing(),
        api.popular(),
        api.recommendations(),
      ]);

      emit(HomeLoaded(
        latest: results[0] as List,
        ongoing: results[1] as List,
        popular: results[2] as List,
        recommendations: results[3] as List,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
