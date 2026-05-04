import 'package:flutter/material.dart';
import 'SiswaModel.dart';
import 'SiswaService.dart';
import 'SiswaFormScreen.dart';

class SiswaDetailScreen extends StatefulWidget {
  final Siswa siswa;
  const SiswaDetailScreen({super.key, required this.siswa});

  @override
  State<SiswaDetailScreen> createState() => _SiswaDetailScreenState();
}

class _SiswaDetailScreenState extends State<SiswaDetailScreen>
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

  bool _isDeleting = false;
  late Siswa _currentSiswa;

  @override
  void initState() {
    super.initState();
    _currentSiswa = widget.siswa;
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
  }

  @override
  void dispose() {
    _animController.dispose();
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

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Data',
          style: TextStyle(
            color: _textDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus data "${_currentSiswa.nama}"? Tindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(color: _textMuted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await SiswaService.delete(_currentSiswa.id!);
      if (mounted) {
        Navigator.pop(context, true); // return true → list refresh
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Data berhasil dihapus',
                style: TextStyle(color: Colors.white)),
            backgroundColor: _primary,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      setState(() => _isDeleting = false);
      _showSnackBar('Gagal menghapus data. Coba lagi.', isError: true);
    }
  }

  Future<void> _handleEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SiswaFormScreen(siswa: _currentSiswa),
      ),
    );
    if (result is Siswa) {
      setState(() => _currentSiswa = result);
      _showSnackBar('Data berhasil diupdate ✅');
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial =
        _currentSiswa.nama.isNotEmpty ? _currentSiswa.nama[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar with gradient ─────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_primary, Color(0xFF40916C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _currentSiswa.nama,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Detail Card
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detail Mahasiswa',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildDetailRow(
                              icon: Icons.badge_outlined,
                              label: 'ID',
                              value: '#${_currentSiswa.id}',
                            ),
                            const Divider(
                                height: 20, color: Color(0xFFE8F5EE)),
                            _buildDetailRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Nama',
                              value: _currentSiswa.nama,
                            ),
                            const Divider(
                                height: 20, color: Color(0xFFE8F5EE)),
                            _buildDetailRow(
                              icon: Icons.school_outlined,
                              label: 'Tingkatan / Jurusan',
                              value: _currentSiswa.tingkatan,
                            ),
                            const Divider(
                                height: 20, color: Color(0xFFE8F5EE)),
                            _buildDetailRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Tahun Masuk',
                              value: _currentSiswa.tahunMasuk,
                            ),
                            const Divider(
                                height: 20, color: Color(0xFFE8F5EE)),
                            _buildDetailRow(
                              icon: Icons.event_available_outlined,
                              label: 'Tahun Keluar',
                              value: _currentSiswa.tahunKeluar ?? '-',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Edit Button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isDeleting ? null : _handleEdit,
                          icon: const Icon(Icons.edit_rounded, size: 20),
                          label: const Text(
                            'Edit Data',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Delete Button
                      SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _isDeleting ? null : _handleDelete,
                          icon: _isDeleting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.redAccent,
                                  ),
                                )
                              : const Icon(Icons.delete_outline_rounded,
                                  size: 20),
                          label: Text(
                            _isDeleting ? 'Menghapus...' : 'Hapus Data',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(
                                color: Colors.redAccent, width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: _textMuted)),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}