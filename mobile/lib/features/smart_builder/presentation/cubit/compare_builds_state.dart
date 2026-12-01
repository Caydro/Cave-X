import 'package:equatable/equatable.dart';
import '../../domain/entities/build_comparison_entity.dart';

abstract class CompareBuildsState extends Equatable {
  const CompareBuildsState();

  @override
  List<Object?> get props => [];
}

class CompareBuildsInitial extends CompareBuildsState {
  const CompareBuildsInitial();
}

class CompareBuildsLoading extends CompareBuildsState {
  const CompareBuildsLoading();
}

class CompareBuildsError extends CompareBuildsState {
  final String message;

  const CompareBuildsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CompareBuildsLoaded extends CompareBuildsState {
  final BuildComparisonEntity comparison;

  const CompareBuildsLoaded({required this.comparison});

  @override
  List<Object?> get props => [comparison];
}
