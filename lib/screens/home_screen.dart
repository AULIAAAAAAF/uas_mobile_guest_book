import 'package:flutter/material.dart';
import 'package:buku_tamu_app/models/guest_model.dart';
import 'package:buku_tamu_app/services/supabase_service.dart';
import 'add_guest_screen.dart';
import 'edit_guest_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  Stream<List<Guest>>? _guestsStream;
  bool _isLoading = false;
  String? _errorMessage;
  int _refreshCounter = 0;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  Future<void> _checkAuthAndLoadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Pastikan user sudah login
      final user = _supabaseService.currentUser;
      print('Current user: $user');
      print('User ID: ${_supabaseService.userId}');

      if (user == null) {
        print('User not logged in, redirecting to login');
        if (!mounted) return;
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
        return;
      }

      // Load data guests
      _guestsStream = _supabaseService.getGuestsStream();
      print('Guest stream initialized');
      
      // Juga load data sekali untuk debugging
      final guestsList = await _supabaseService.getGuests();
      print('Loaded ${guestsList.length} guests from direct call');
      for (var guest in guestsList) {
        print('Guest: ${guest.name}, ID: ${guest.id}');
      }

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        _errorMessage = 'Gagal memuat data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteGuest(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text('Apakah Anda yakin ingin menghapus data tamu ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      
      try {
        await _supabaseService.deleteGuest(id);
        
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data tamu berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Refresh data setelah delete
        _checkAuthAndLoadData();
      } catch (e) {
        print('Delete error: $e');
        setState(() {
          _errorMessage = 'Gagal menghapus data: $e';
        });
        
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      await _supabaseService.signOut();
      
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e) {
      print('Logout error: $e');
      setState(() {
        _errorMessage = 'Logout gagal: $e';
      });
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout gagal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

Widget _buildGuestCard(Guest guest) {
  final visitDate = guest.visitDate;
  final formattedDate = '${visitDate.day}/${visitDate.month}/${visitDate.year}';
  
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        backgroundColor: guest.isVip ? Colors.amber.shade100 : Colors.blue.shade100,
        child: Text(
          guest.name.isNotEmpty ? guest.name[0].toUpperCase() : '?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: guest.isVip ? Colors.amber.shade800 : Colors.blue,
          ),
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              guest.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          if (guest.isVip)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium,
                    size: 12,
                    color: Colors.amber.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'VIP',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            '📧 ${guest.email}',
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '📱 ${guest.phone}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            '🎯 ${guest.purpose}',
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '📅 $formattedDate',
            style: const TextStyle(fontSize: 12),
          ),
          if (guest.notes != null && guest.notes!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  '📝 ${guest.notes}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.edit, color: guest.isVip ? Colors.amber : Colors.blue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditGuestScreen(guest: guest),
                ),
              );
            },
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteGuest(guest.id!),
            tooltip: 'Hapus',
          ),
        ],
      ),
    ),
  );
}

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada data tamu',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tambahkan tamu pertama Anda',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddGuestScreen()),
              );
            },
            child: const Text('Tambah Tamu Pertama'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            'Terjadi Kesalahan',
            style: TextStyle(
              fontSize: 18,
              color: Colors.red.shade600,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _errorMessage = null;
              });
              _checkAuthAndLoadData();
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('Memuat data tamu...'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Tamu'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _refreshCounter++;
              });
              _checkAuthAndLoadData();
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage != null
              ? _buildErrorState(_errorMessage!)
              : _guestsStream == null
                  ? _buildLoadingState()
                  : StreamBuilder<List<Guest>>(
                      key: ValueKey<int>(_refreshCounter),
                      stream: _guestsStream,
                      builder: (context, snapshot) {
                        print('StreamBuilder snapshot state: ${snapshot.connectionState}');
                        print('StreamBuilder has error: ${snapshot.hasError}');
                        print('StreamBuilder error: ${snapshot.error}');
                        
                        if (snapshot.hasError) {
                          return _buildErrorState(snapshot.error.toString());
                        }

                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return _buildLoadingState();
                        }

                        final guests = snapshot.data ?? [];
                        print('StreamBuilder data count: ${guests.length}');
                        
                        if (guests.isEmpty) {
                          return _buildEmptyState();
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            await _checkAuthAndLoadData();
                          },
                          child: ListView.builder(
                            itemCount: guests.length,
                            itemBuilder: (context, index) {
                              final guest = guests[index];
                              print('Building card for guest: ${guest.name}');
                              return _buildGuestCard(guest);
                            },
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddGuestScreen()),
          ).then((value) {
            // Refresh data setelah kembali dari add screen
            if (value == true) {
              _checkAuthAndLoadData();
            }
          });
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Tamu'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}