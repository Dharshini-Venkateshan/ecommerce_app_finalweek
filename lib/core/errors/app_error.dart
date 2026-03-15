import  'package:freezed_annotation/freezed_annotation.dart';

part 'app_error.freezed.dart';

@freezed
class AppError with _$AppError {
  const factory AppError.network(String message) = NetworkError;
  const factory AppError.server(String message) = ServerError;
  const factory AppError.auth(String message) = AuthError;
  const factory AppError.unknown(String message) = UnknownError;
}