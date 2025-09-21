
part of 'language_bloc.dart';


abstract class LanguageEvent extends Equatable {
  const LanguageEvent();

  @override
  List<Object?> get props => [];
}

class LoadSavedLanguage extends LanguageEvent {}

class ChangeLanguage extends LanguageEvent {
  final String languageCode;
  final String? countryCode;

  const ChangeLanguage(this.languageCode, {this.countryCode});

  @override
  List<Object?> get props => [languageCode, countryCode];
} 