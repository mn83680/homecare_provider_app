// lib/features/available_requests/presentation/cubit/available_requests_state.dart

import 'package:equatable/equatable.dart';

import '../domain/entities/service_request_entity.dart';

abstract class AvailableRequestsState extends Equatable {
  const AvailableRequestsState();
  @override
  List<Object> get props => [];
}

class AvailableRequestsInitial extends AvailableRequestsState {}

class AvailableRequestsLoading extends AvailableRequestsState {}

class AvailableRequestsLoaded extends AvailableRequestsState {
  final List<ServiceRequestEntity> requests;
  const AvailableRequestsLoaded(this.requests);
  @override
  List<Object> get props => [requests];
}

class AvailableRequestsError extends AvailableRequestsState {
  final String message;
  const AvailableRequestsError(this.message);
  @override
  List<Object> get props => [message];
}