import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:buku_tamu_app/models/guest_model.dart';
import 'package:buku_tamu_app/services/supabase_service.dart';

class AddGuestScreen extends StatefulWidget {
  const AddGuestScreen({super.key});

  @override
  _AddGuestScreenState createState() => _AddGuestScreenState();
}

class _AddGuestScreenState extends State<AddGuestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();
  final _supabaseService = SupabaseService();
  
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isVip = false;

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveGuest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      print('Current user ID: ${_supabaseService.userId}');
      
      final guest = Guest(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        purpose: _purposeController.text.trim(),
        visitDate: _selectedDate,
        createdAt: DateTime.now(),
        userId: _supabaseService.userId,
        isVip: _isVip,
        notes: _notesController.text.trim().isNotEmpty 
            ? _notesController.text.trim() 
            : null,
      );
      
      print('Guest object: ${guest.toJson()}');
      
      final savedGuest = await _supabaseService.addGuest(guest);
      
      print('Guest saved with ID: ${savedGuest.id}');
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isVip 
              ? 'Data Tamu VIP berhasil ditambahkan!' 
              : 'Data tamu berhasil ditambahkan!'
          ),
          backgroundColor: _isVip ? Colors.amber[700] : Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
      
      Navigator.pop(context, true);
      
    } catch (e) {
      print('Error saving guest: $e');
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambah data: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tamu'),
        actions: [
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Form Tambah Tamu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Isi semua data dengan benar',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              
              // VIP Switch
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: _isVip ? Colors.amber : Colors.grey.shade300,
                    width: _isVip ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        color: _isVip ? Colors.amber : Colors.grey,
                        size: 30,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tamu VIP',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: _isVip ? Colors.amber.shade800 : Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isVip 
                                ? 'Tamu ini adalah tamu VIP' 
                                : 'Tandai sebagai tamu VIP',
                              style: TextStyle(
                                fontSize: 14,
                                color: _isVip ? Colors.amber.shade600 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isVip,
                        onChanged: (value) {
                          setState(() {
                            _isVip = value;
                          });
                        },
                        activeColor: Colors.amber,
                        activeTrackColor: Colors.amber.shade200,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Form Fields
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Tamu *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person),
                  hintText: 'Masukkan nama lengkap tamu',
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.email),
                  hintText: 'contoh: tamu@email.com',
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email tidak boleh kosong';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Nomor Telepon *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone),
                  hintText: '081234567890',
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nomor telepon tidak boleh kosong';
                  }
                  if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'Hanya boleh angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Alamat *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
                  hintText: 'Alamat lengkap tamu',
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Alamat tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _purposeController,
                decoration: InputDecoration(
                  labelText: 'Tujuan Kunjungan *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.work),
                  hintText: 'Contoh: Meeting, Interview, Kunjungan, dll',
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tujuan kunjungan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                  hintText: 'Tambahkan catatan khusus jika perlu',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal Kunjungan *',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_today),
                    suffixIcon: _isVip 
                      ? Icon(Icons.workspace_premium, color: Colors.amber)
                      : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate),
                        style: TextStyle(
                          fontSize: 16,
                          color: _isVip ? Colors.amber.shade800 : null,
                        ),
                      ),
                      Icon(
                        Icons.calendar_month, 
                        color: _isVip ? Colors.amber : Colors.blue
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              
              const Text(
                '* Wajib diisi',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 30),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveGuest,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: _isVip ? Colors.amber.shade700 : Colors.blue,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isVip ? Icons.workspace_premium : Icons.save,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isVip ? 'Simpan Tamu VIP' : 'Simpan Data Tamu',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 15),
              
              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    side: const BorderSide(color: Colors.grey),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              if (_isLoading)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 10),
                      Text(
                        'Menyimpan data...',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}