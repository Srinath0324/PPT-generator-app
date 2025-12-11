import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/exceptions/api_exceptions.dart';
import '../../data/datasources/magicslides_api_datasource.dart';
import '../../data/models/ppt_request_model.dart';
import '../../data/models/ppt_response_model.dart';

// Events
abstract class GenerationEvent extends Equatable {
  const GenerationEvent();
  
  @override
  List<Object?> get props => [];
}

class GeneratePresentationRequested extends GenerationEvent {
  final PptRequestModel request;
  
  const GeneratePresentationRequested(this.request);
  
  @override
  List<Object?> get props => [request];
}

class GenerationReset extends GenerationEvent {}

// States
abstract class GenerationState extends Equatable {
  const GenerationState();
  
  @override
  List<Object?> get props => [];
}

class GenerationInitial extends GenerationState {}

class GenerationLoading extends GenerationState {
  final String? progressMessage;
  
  const GenerationLoading({this.progressMessage});
  
  @override
  List<Object?> get props => [progressMessage];
}

class GenerationSuccess extends GenerationState {
  final PptResponseModel response;
  
  const GenerationSuccess(this.response);
  
  @override
  List<Object?> get props => [response];
}

class GenerationInsufficientCredits extends GenerationState {
  final String message;
  
  const GenerationInsufficientCredits(this.message);
  
  @override
  List<Object> get props => [message];
}

class GenerationError extends GenerationState {
  final String message;
  
  const GenerationError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class GenerationBloc extends Bloc<GenerationEvent, GenerationState> {
  final MagicSlidesApiDataSource _apiDataSource;
  
  GenerationBloc(this._apiDataSource) : super(GenerationInitial()) {
    on<GeneratePresentationRequested>(_onGeneratePresentationRequested);
    on<GenerationReset>(_onGenerationReset);
  }
  
  Future<void> _onGeneratePresentationRequested(
    GeneratePresentationRequested event,
    Emitter<GenerationState> emit,
  ) async {
    emit(const GenerationLoading(
      progressMessage: 'Generating your presentation...',
    ));
    
    try {
      final response = await _apiDataSource.generatePresentation(event.request);
      
      if (response.success && response.url != null) {
        emit(GenerationSuccess(response));
      } else {
        emit(GenerationError(
          response.error ?? response.message ?? 'Failed to generate presentation',
        ));
      }
    } on InsufficientCreditsException catch (e) {
      emit(GenerationInsufficientCredits(e.message));
    } catch (e) {
      emit(GenerationError(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
  
  void _onGenerationReset(
    GenerationReset event,
    Emitter<GenerationState> emit,
  ) {
    emit(GenerationInitial());
  }
}
