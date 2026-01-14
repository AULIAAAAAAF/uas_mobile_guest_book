import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:buku_tamu_app/models/guest_model.dart';
import 'package:buku_tamu_app/services/supabase_service.dart';
import 'home_screen.dart';

class EditGuestScreen extends StatefulWidget {
  final Guest guest;

  const EditGuestScreen({super.key, required this.guest});

  @override
  _EditGuestScreenState createState() => _EditGuestScreenState();
}

class _EditGuestScreenState extends State<EditGuestScreen> {
  late final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.guest.name);
  late final _emailController = TextEditingController(text: widget.guest.email);
  late final _phoneController = TextEditingController(text: widget.guest.phone);
  late final _addressController = TextEditingController(text: widget.guest.address);
  late final _purposeController = TextEditingController(text: widget.guest.purpose);
  late final _notesController = TextEditingController(text: widget.guest.notes ?? '');
  
  late DateTime _selectedDate = widget.guest.visitDate;
  final _supabaseService = SupabaseService();
  bool _isLoading = false;
  bool _isVip = false;

  @override
  void initState() {
    super.initState();
    _isVip = widget.guest.isVip;
  }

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

  Future<void> _updateGuest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedGuest = Guest(
      id: widget.guest.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      purpose: _purposeController.text.trim(),
      visitDate: _selectedDate,
      createdAt: widget.guest.createdAt,
      userId: widget.guest.userId,
      isVip: _isVip,
      notes: _notesController.text.trim().isNotEmpty 
          ? _notesController.text.trim() 
          : null,
    );

    try {
      await _supabaseService.updateGuest(updatedGuest);
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isVip 
              ? 'Data Tamu VIP berhasil diupdate!' 
              : 'Data tamu berhasil diupdate!'
          ),
          backgroundColor: _isVip ? Colors.amber[700] : Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      print('Error updating guest: $e');
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengupdate data: $e'),
          backgroundColor: Colors.red,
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
        title: Text(widget.guest.isVip ? 'Edit Tamu VIP' : 'Edit Tamu'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 10),
              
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
              
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Tamu',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person),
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
                  labelText: 'Email',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.email),
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email tidak boleh kosong';
                  }
                  if (!value.contains('@')) {
                    return 'Email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Nomor Telepon',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.phone),
                  suffixIcon: _isVip 
                    ? Icon(Icons.workspace_premium, color: Colors.amber)
                    : null,
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nomor telepon tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Alamat',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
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
                  labelText: 'Tujuan Kunjungan',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.work),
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
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal Kunjungan',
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
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                        style: TextStyle(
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
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateGuest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isVip ? Colors.amber.shade700 : Colors.blue,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isVip ? Icons.workspace_premium : Icons.update,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(_isVip ? 'Update Tamu VIP' : 'Update'),
                          ],
                        ),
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