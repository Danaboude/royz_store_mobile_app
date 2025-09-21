import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/notification.dart';
import '../services/notification_api_service.dart';

// Events
abstract class NotificationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadNotifications extends NotificationEvent {
  final int limit;
  final int offset;

  LoadNotifications({this.limit = 50, this.offset = 0});

  @override
  List<Object?> get props => [limit, offset];
}

class MarkNotificationAsRead extends NotificationEvent {
  final int notificationId;

  MarkNotificationAsRead(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsAsRead extends NotificationEvent {}

class LoadUnreadCount extends NotificationEvent {}

class LoadNotificationSettings extends NotificationEvent {}

class UpdateNotificationSettings extends NotificationEvent {
  final NotificationSettings settings;

  UpdateNotificationSettings(this.settings);

  @override
  List<Object?> get props => [settings];
}

// States
abstract class NotificationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationsLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  final bool hasMore;

  NotificationsLoaded({
    required this.notifications,
    this.hasMore = true,
  });

  @override
  List<Object?> get props => [notifications, hasMore];
}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}

class UnreadCountLoaded extends NotificationState {
  final int count;

  UnreadCountLoaded(this.count);

  @override
  List<Object?> get props => [count];
}

class NotificationSettingsLoaded extends NotificationState {
  final NotificationSettings settings;

  NotificationSettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class NotificationSettingsUpdated extends NotificationState {
  final NotificationSettings settings;

  NotificationSettingsUpdated(this.settings);

  @override
  List<Object?> get props => [settings];
}

// Bloc
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationApiService _apiService = NotificationApiService();

  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<MarkNotificationAsRead>(_onMarkNotificationAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllNotificationsAsRead);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<LoadNotificationSettings>(_onLoadNotificationSettings);
    on<UpdateNotificationSettings>(_onUpdateNotificationSettings);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      emit(NotificationLoading());
      final notifications = await _apiService.getUserNotifications(
        limit: event.limit,
        offset: event.offset,
      );
      emit(NotificationsLoaded(
        notifications: notifications,
        hasMore: notifications.length >= event.limit,
      ));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkNotificationAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _apiService.markNotificationAsRead(event.notificationId);
      // Reload notifications to update read status
      add(LoadNotifications());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkAllNotificationsAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _apiService.markAllNotificationsAsRead();
      // Reload notifications to update read status
      add(LoadNotifications());
      // Reload unread count
      add(LoadUnreadCount());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCount event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final count = await _apiService.getUnreadNotificationCount();
      emit(UnreadCountLoaded(count));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onLoadNotificationSettings(
    LoadNotificationSettings event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final settings = await _apiService.getNotificationSettings();
      emit(NotificationSettingsLoaded(settings));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onUpdateNotificationSettings(
    UpdateNotificationSettings event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _apiService.updateNotificationSettings(event.settings);
      emit(NotificationSettingsUpdated(event.settings));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }
} 