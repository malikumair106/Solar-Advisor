import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDatabase {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser {
    return _client.auth.currentUser;
  }

  String? get currentUserId {
    return currentUser?.id;
  }

  String? get currentUserEmail {
    return currentUser?.email;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }


  Future<void> updateUserName(String name) async {
    await _client.auth.updateUser(
      UserAttributes(
        data: {
          'full_name': name,
        },
      ),
    );
  }
  Map<String, dynamic>? getUserProfile() {
    final user = currentUser;

    if (user == null) {
      return null;
    }

    return {
      'id': user.id,
      'email': user.email ?? '',
      'name': user.userMetadata?['full_name']?.toString() ?? '',
    };
  }
}

