import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

part 'language_event.dart';
part 'language_state.dart';

class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {


  LanguageBloc() : super(const LanguageState(locale: Locale('en', 'US'))) {
    on<LoadSavedLanguage>(_onLoadSavedLanguage);
    on<ChangeLanguage>(_onChangeLanguage);
  }

  void _onLoadSavedLanguage(LoadSavedLanguage event, Emitter<LanguageState> emit) {
    // In a real implementation, you'd load from SharedPreferences
    // For now, we'll use the default
    emit(const LanguageState(locale: Locale('en', 'US')));
  }

  void _onChangeLanguage(ChangeLanguage event, Emitter<LanguageState> emit) {
    final locale = Locale(event.languageCode, event.countryCode);
    emit(LanguageState(locale: locale));
  }
} 