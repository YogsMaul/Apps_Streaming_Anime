import 'package:equatable/equatable.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<dynamic> latest;
  final List<dynamic> ongoing;
  final List<dynamic> popular;
  final List<dynamic> recommendations;

  const HomeLoaded({
    required this.latest,
    required this.ongoing,
    required this.popular,
    required this.recommendations,
  });

  @override
  List<Object> get props => [latest, ongoing, popular, recommendations];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object> get props => [message];
}
