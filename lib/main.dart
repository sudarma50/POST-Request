import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Absensi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AttendanceScreen(),
    );
  }
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _kelasController = TextEditingController();
  final _deviceController = TextEditingController();
  
  String? _selectedGender;
  bool _isLoading = false;
  String _responseMessage = '';
  bool _isSuccess = false;

  final String _apiUrl = 'https://absensi-mobile.primakarauniversity.ac.id/api/absensi/memverifikasi';

  Future<void> _submitAttendance() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _responseMessage = '';
    });

    try {
      final Map<String, dynamic> requestBody = {
        'nama': _namaController.text.trim(),
        'nim': _nimController.text.trim(),
        'kelas': _kelasController.text.trim(),
        'jenis_kelamin': _selectedGender,
        'device': _deviceController.text.trim(),
      };

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      final responseData = json.decode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Handle success response
        if (responseData['status'] == 'success') {
          setState(() {
            _isSuccess = true;
            _responseMessage = responseData['message'] ?? 'Absensi berhasil';
          });
          _clearForm();
        } else {
          // Handle error response with status:error
          setState(() {
            _isSuccess = false;
            _responseMessage = _parseErrorMessage(responseData);
          });
        }
      } else {
        // Handle HTTP error status
        setState(() {
          _isSuccess = false;
          _responseMessage = _parseErrorMessage(responseData);
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _responseMessage = 'Error: Koneksi gagal - $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _parseErrorMessage(Map<String, dynamic> responseData) {
    try {
      if (responseData['status'] == 'error' && responseData['message'] != null) {
        final message = responseData['message'];
        if (message is Map) {
          // Handle nested error message like {"nim":["NIM tidak ditemukan"]}
          List<String> errorMessages = [];
          message.forEach((key, value) {
            if (value is List) {
              errorMessages.add('$key: ${value.join(", ")}');
            }
          });
          return errorMessages.isNotEmpty 
              ? errorMessages.join('\n') 
              : 'Terjadi kesalahan pada server';
        } else if (message is String) {
          return message;
        }
      }
      return 'Terjadi kesalahan tidak terduga';
    } catch (e) {
      return 'Error parsing response: $e';
    }
  }

  void _clearForm() {
    _namaController.clear();
    _nimController.clear();
    _kelasController.clear();
    _deviceController.clear();
    setState(() {
      _selectedGender = null;
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _deviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Absensi'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nama Field
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan nama Anda',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // NIM Field
              TextFormField(
                controller: _nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan NIM Anda',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'NIM harus diisi';
                  }
                  if (value.length < 9) {
                    return 'NIM tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Kelas Field
              TextFormField(
                controller: _kelasController,
                decoration: const InputDecoration(
                  labelText: 'Kelas',
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: TI-1A',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kelas harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Jenis Kelamin Dropdown
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Laki-Laki',
                    child: Text('Laki-Laki'),
                  ),
                  DropdownMenuItem(
                    value: 'Perempuan',
                    child: Text('Perempuan'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Pilih jenis kelamin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Device Field
              TextFormField(
                controller: _deviceController,
                decoration: const InputDecoration(
                  labelText: 'Device yang Digunakan',
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: Samsung Model X',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Device harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitAttendance,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Submit',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
              const SizedBox(height: 16),

              // Response Message
              if (_responseMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isSuccess ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isSuccess ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    _responseMessage,
                    style: TextStyle(
                      color: _isSuccess ? Colors.green.shade900 : Colors.red.shade900,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}