import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/guest_model.dart';

class SupabaseService {
  // Singleton pattern
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  
  // CREDENTIALS SUAPBASE ANDA - HARUS DIGANTI!
  static const String supabaseUrl = 'https://okztifqvnyfopfxdeopz.supabase.co'; // GANTI INI!
  static const String supabaseAnonKey = 'sb_publishable_D_awWyTFryAJHsd9xYoWfg_w4O8FLZa'; // GANTI INI!
  
  late final SupabaseClient supabase;
  bool _isInitialized = false;

  SupabaseService._internal();

  // Initialize Supabase
  Future<void> initialize() async {
    if (!_isInitialized) {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        debug: true,
      );
      supabase = Supabase.instance.client;
      _isInitialized = true;
    }
  }

  // Authentication
  Future<AuthResponse> signUp(String email, String password, String name) async {
    await _ensureInitialized();
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
    return response;
  }

  Future<AuthResponse> signIn(String email, String password) async {
    await _ensureInitialized();
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await supabase.auth.signOut();
  }

  User? get currentUser {
    if (!_isInitialized) return null;
    return supabase.auth.currentUser;
  }

  // Get user ID dengan null safety
  String? get userId => currentUser?.id;

  // CRUD Operations
  Future<List<Guest>> getGuests() async {
    await _ensureInitialized();
    final userId = this.userId;
    
    // Pastikan user sudah login
    if (userId == null) {
      return [];
    }

    final response = await supabase
        .from('guests')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Guest.fromJson(json)).toList();
  }

  Future<Guest> addGuest(Guest guest) async {
  await _ensureInitialized();
  final userId = this.userId;
  
  if (userId == null) {
    throw Exception('User not logged in');
  }
  
  // Hapus 'id' dari data yang akan diinsert
  // Supabase akan otomatis generate UUID
  final guestData = guest.toJson();
  guestData.remove('id'); // HAPUS BARIS INI JIKA ADA
  guestData['user_id'] = userId;
  
  print('Inserting guest data (without ID): $guestData');
  
  try {
    final response = await supabase
        .from('guests')
        .insert(guestData)
        .select()
        .single();

    print('Insert response: $response');
    
    return Guest.fromJson(response);
  } catch (e) {
    print('Error inserting guest: $e');
    print('Guest data: $guestData');
    
    // Jika error masih tentang ID, coba insert tanpa user_id juga
    if (e.toString().contains('id')) {
      print('Trying alternative insert method...');
      try {
        // Alternatif: insert dengan semua data kecuali id
        final guestData2 = {
          'name': guest.name,
          'email': guest.email,
          'phone': guest.phone,
          'address': guest.address,
          'purpose': guest.purpose,
          'visit_date': guest.visitDate.toIso8601String(),
          'created_at': guest.createdAt.toIso8601String(),
          'user_id': userId,
        };
        
        final response2 = await supabase
            .from('guests')
            .insert(guestData2)
            .select()
            .single();
            
        return Guest.fromJson(response2);
      } catch (e2) {
        print('Alternative method also failed: $e2');
        rethrow;
      }
    }
    
    rethrow;
  }
}
  Future<void> updateGuest(Guest guest) async {
    await _ensureInitialized();
    final userId = this.userId;
    
    if (userId == null || guest.id == null) {
      throw Exception('User not logged in or guest ID is null');
    }

    final guestData = guest.toJson();
    guestData['user_id'] = userId;
    
    await supabase
        .from('guests')
        .update(guestData)
        .eq('id', guest.id!)
        .eq('user_id', userId);
  }

  Future<void> deleteGuest(String id) async {
    await _ensureInitialized();
    final userId = this.userId;
    
    if (userId == null) {
      throw Exception('User not logged in');
    }

    await supabase
        .from('guests')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }

  Stream<List<Guest>> getGuestsStream() {
    if (!_isInitialized) {
      return Stream.value([]);
    }
    
    final userId = this.userId;
    
    if (userId == null) {
      // Return empty stream jika user belum login
      return Stream.value([]);
    }

    return supabase
        .from('guests')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => Guest.fromJson(json)).toList());
  }

  // Helper method untuk memastikan initialized
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }
}