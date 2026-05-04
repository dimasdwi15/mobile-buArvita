import 'package:flutter/material.dart';
import 'SiswaModel.dart';
import 'SiswaService.dart';

class SiswaFormScreen extends StatefulWidget {
  final Siswa? siswa; // null = tambah, not null = edit
  const SiswaFormScreen({super.key, this.siswa});

  @override
  State<SiswaFormScreen> createState() => _SiswaFormScreenState();
}

class _SiswaFormScreenState extends State<SiswaFormScreen>
    with SingleTickerProviderStateMixin {
  // ── Theme Colors ──────────────────────────────────────────────────────────
  static const Color _primary = Color(0xFF2D6A4F);
  static const Color _primaryLight = Color(0xFF52B788);
  static const Color _accent = Color(0xFFB7E4C7);
  static const Color _bg = Color(0xFFF0F7F4);
  static const Color _textDark = Color(0xFF1B4332);
  static const Color _textMuted = Color(0xFF6B8F71);

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _tahunMasukController = TextEditingController();
  final _tahunKeluarController = TextEditingController();

  bool _isLoading = false;
  bool get _isEditMode => widget.siswa != null;

  // Tingkatan options - sesuai database (semester / jurusan bebas ketik)
  final List<String> _tingkatanOptions = [
    'semester 1',
    'semester 2',
    'semester 3',
    'semester 4',
    'semester 5',
    'semester 6',
    'semester 7',
    'semester 8',
  ];
  String? _selectedTingkatan;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    if (_isEditMode) {
      _namaController.text = widget.siswa!.nama;
      _selectedTingkatan = widget.siswa!.tingkatan;
      _tahunMasukController.text = widget.siswa!.tahunMasuk;
      _tahunKeluarController.text = widget.siswa!.tahunKeluar ?? '';
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _namaController.dispose();
    _tahunMasukController.dispose();
    _tahunKeluarController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.redAccent : _primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final siswa = Siswa(
        id: widget.siswa?.id,
        nama: _namaController.text.trim(),
        tingkatan: _selectedTingkatan!,
        tahunMasuk: _tahunMasukController.text.trim(),
        tahunKeluar: _tahunKeluarController.text.trim().isEmpty
            ? null
            : _tahunKeluarController.text.trim(),
      );

      if (_isEditMode) {
        await SiswaService.update(widget.siswa!.id!, siswa);
        if (mounted) Navigator.pop(context, siswa);
      } else {
        await SiswaService.create(siswa);
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar(
        _isEditMode ? 'Gagal mengupdate data.' : 'Gagal menambahkan data.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEditMode ? 'Edit Data Mahasiswa' : 'Tambah Mahasiswa',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_primary, Color(0xFF40916C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _isEditMode
                                ? Icons.edit_rounded
                                : Icons.person_add_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isEditMode
                                    ? 'Edit Data Mahasiswa'
                                    : 'Tambah Data Baru',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _isEditMode
                                    ? 'Perbarui informasi mahasiswa'
                                    : 'Isi semua field yang diperlukan',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Form Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _primary.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Nama Field
                        _buildTextField(
                          controller: _namaController,
                          label: 'Nama Lengkap',
                          hint: 'Masukkan nama lengkap',
                          icon: Icons.person_outline_rounded,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Nama tidak boleh kosong';
                            }
                            if (v.trim().length < 3) {
                              return 'Nama minimal 3 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Tingkatan Dropdown
                        DropdownButtonFormField<String>(
                          value: _tingkatanOptions.contains(_selectedTingkatan)
                              ? _selectedTingkatan
                              : null,
                          decoration: InputDecoration(
                            labelText: 'Tingkatan / Semester',
                            labelStyle:
                                const TextStyle(color: _textMuted, fontSize: 14),
                            prefixIcon: const Icon(Icons.school_outlined,
                                color: _primaryLight, size: 20),
                            filled: true,
                            fillColor: _bg,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Color(0xFFD8EEE2), width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: _primaryLight, width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Colors.redAccent, width: 1.5),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Colors.redAccent, width: 2),
                            ),
                          ),
                          items: _tingkatanOptions
                              .map((t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t,
                                        style: const TextStyle(
                                            color: _textDark, fontSize: 15)),
                                  ))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedTingkatan = val),
                          validator: (v) => v == null
                              ? 'Pilih tingkatan terlebih dahulu'
                              : null,
                          dropdownColor: Colors.white,
                        ),
                        const SizedBox(height: 16),

                        // Tahun Masuk
                        _buildTextField(
                          controller: _tahunMasukController,
                          label: 'Tahun Masuk',
                          hint: 'Contoh: 2023',
                          icon: Icons.calendar_today_outlined,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Tahun masuk tidak boleh kosong';
                            }
                            final year = int.tryParse(v.trim());
                            if (year == null ||
                                year < 1990 ||
                                year > DateTime.now().year + 1) {
                              return 'Masukkan tahun yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Tahun Keluar
                        _buildTextField(
                          controller: _tahunKeluarController,
                          label: 'Tahun Keluar (Opsional)',
                          hint: 'Contoh: 2027',
                          icon: Icons.event_available_outlined,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final year = int.tryParse(v.trim());
                            if (year == null || year < 1990) {
                              return 'Masukkan tahun yang valid';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_primary, _primaryLight],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _primary.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _handleSubmit,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : Icon(
                              _isEditMode
                                  ? Icons.save_rounded
                                  : Icons.add_circle_outline_rounded,
                              size: 20,
                            ),
                      label: Text(
                        _isLoading
                            ? 'Menyimpan...'
                            : _isEditMode
                                ? 'Simpan Perubahan'
                                : 'Tambah Data',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: _textDark, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(
            color: _textMuted.withOpacity(0.6), fontSize: 14),
        labelStyle: const TextStyle(color: _textMuted, fontSize: 14),
        prefixIcon: Icon(icon, color: _primaryLight, size: 20),
        filled: true,
        fillColor: _bg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFFD8EEE2), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        errorStyle: const TextStyle(fontSize: 12),
      ),
    );
  }
}