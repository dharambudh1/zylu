import '../../core/utils/json_parsers.dart';
import '../../domain/entities/auth_user.dart';

/// Serialization model for [AuthUser].
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
    id: JsonParsers.readString(json, 'id'),
    name: JsonParsers.readString(json, 'name'),
    email: JsonParsers.readString(json, 'email').toLowerCase(),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id.trim(),
    'name': name.trim(),
    'email': email.trim().toLowerCase(),
  };
}
