import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/wishlist_model.dart';
import '../services/wishlist_service.dart';
import '../theme/neo_brutalism.dart';
import '../widgets/neo_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Wishlist>> _futureWishlists;
  User? _currentUser;
  late StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _currentUser = Supabase.instance.client.auth.currentUser;
    
    // Listen for auth state changes
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (mounted) {
        setState(() {
          _currentUser = data.session?.user;
          if (_currentUser != null) {
            _refreshWishlists();
          }
        });
      }
    });
    
    if (_currentUser != null) {
      _refreshWishlists();
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  void _refreshWishlists() {
    if (_currentUser == null) return;
    setState(() {
      _futureWishlists = WishlistService.fetchWishlists(_currentUser!.id);
    });
  }

  Future<void> _pickFile(FileType type, void Function(PlatformFile?) onSelected) async {
    final result = await FilePicker.platform.pickFiles(
      type: type,
      allowMultiple: false,
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      onSelected(result.files.first);
    }
  }

  void _showWishlistDialog({Wishlist? wishlist}) {
    final isEditing = wishlist != null;
    final titleController = TextEditingController(text: wishlist?.title ?? '');
    final categoryController = TextEditingController(text: wishlist?.category ?? 'Elektronik');
    final amountController = TextEditingController(
      text: wishlist == null ? '' : wishlist.targetAmount.toStringAsFixed(0),
    );

    PlatformFile? selectedImageFile;
    PlatformFile? selectedAudioFile;
    bool clearImage = false;
    bool clearAudio = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: NeoColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.black, width: 3),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 700, maxWidth: 400),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Edit Wishlist' : 'Tambah Wishlist Baru',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Barang / Impian',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: categoryController,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Target Tabungan (Rp)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Media pendukung',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        if ((wishlist?.imagePath ?? '').isNotEmpty && selectedImageFile == null && !clearImage)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  wishlist!.imagePath ?? '',
                                  width: double.infinity,
                                  height: 140,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      height: 140,
                                      width: double.infinity,
                                      color: Colors.grey[300],
                                      child: const Center(child: CircularProgressIndicator()),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        height: 140,
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        child: const Center(child: Icon(Icons.broken_image_outlined)),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                          )
                        else if (selectedImageFile != null)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: Text('Gambar dipilih: ${selectedImageFile!.name}'),
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await _pickFile(FileType.image, (file) {
                                    setDialogState(() {
                                      selectedImageFile = file;
                                      clearImage = false;
                                    });
                                  });
                                },
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text('Gambar'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if ((wishlist?.imagePath ?? '').isNotEmpty || selectedImageFile != null)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    setDialogState(() {
                                      clearImage = true;
                                      selectedImageFile = null;
                                    });
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Hapus'),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if ((wishlist?.audioPath ?? '').isNotEmpty && selectedAudioFile == null && !clearAudio)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.audiotrack_rounded),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Suara tersimpan',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (selectedAudioFile != null)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: Text('Suara dipilih: ${selectedAudioFile!.name}'),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await _pickFile(FileType.audio, (file) {
                                    setDialogState(() {
                                      selectedAudioFile = file;
                                      clearAudio = false;
                                    });
                                  });
                                },
                                icon: const Icon(Icons.mic_none_rounded),
                                label: const Text('Suara'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if ((wishlist?.audioPath ?? '').isNotEmpty || selectedAudioFile != null)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    setDialogState(() {
                                      clearAudio = true;
                                      selectedAudioFile = null;
                                    });
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Hapus'),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Batal', style: TextStyle(color: Colors.black)),
                            ),
                            const SizedBox(width: 8),
                            NeoButton(
                              text: isEditing ? 'Update' : 'Simpan',
                              color: NeoColors.primary,
                              onPressed: () async {
                                final title = titleController.text.trim();
                                final category = categoryController.text.trim();
                                final amount = double.tryParse(amountController.text) ?? 0.0;

                                if (title.isEmpty || amount <= 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Isi semua data dengan benar!')),
                                  );
                                  return;
                                }

                                final navigator = Navigator.of(dialogContext);
                                final messenger = ScaffoldMessenger.of(context);

                                try {
                                  if (isEditing) {
                                    await WishlistService.updateWishlist(
                                      wishlist!.id,
                                      title: title,
                                      category: category.isEmpty ? 'Umum' : category,
                                      targetAmount: amount,
                                      imagePath: wishlist.imagePath,
                                      audioPath: wishlist.audioPath,
                                      clearImage: clearImage,
                                      clearAudio: clearAudio,
                                      imageFile: selectedImageFile,
                                      audioFile: selectedAudioFile,
                                    );
                                    messenger.showSnackBar(
                                      const SnackBar(content: Text('Wishlist berhasil diubah!')),
                                    );
                                  } else {
                                    await WishlistService.createWishlist(
                                      userId: _currentUser!.id,
                                      title: title,
                                      category: category.isEmpty ? 'Umum' : category,
                                      targetAmount: amount,
                                      imageFile: selectedImageFile,
                                      audioFile: selectedAudioFile,
                                    );
                                    messenger.showSnackBar(
                                      const SnackBar(content: Text('Wishlist berhasil ditambahkan!')),
                                    );
                                  }

                                  navigator.pop();
                                  _refreshWishlists();
                                } catch (e) {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(isEditing ? 'Gagal mengubah wishlist: $e' : 'Gagal menambah wishlist: $e')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteWishlistDialog(Wishlist item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: NeoColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black, width: 3),
          ),
          title: const Text('Hapus Wishlist?', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('Yakin ingin menghapus "${item.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: Colors.black)),
            ),
            NeoButton(
              text: 'Hapus',
              color: Colors.red,
              textColor: Colors.white,
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);

                try {
                  await WishlistService.deleteWishlist(item.id);
                  navigator.pop();
                  _refreshWishlists();
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Wishlist berhasil dihapus!')),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Gagal menghapus wishlist: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showAddSavingsDialog(Wishlist item) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: NeoColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black, width: 3),
          ),
          title: Text('Tambah Tabungan:\n${item.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Nominal Menabung (Rp)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.black)),
            ),
            NeoButton(
              text: 'Nabung',
              color: NeoColors.secondary,
              textColor: Colors.white,
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0.0;
                if (amount <= 0) return;

                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);

                try {
                  final updatedWishlist = await WishlistService.addSavings(
                    wishlistId: item.id,
                    amount: amount,
                  );

                  navigator.pop();
                  _refreshWishlists();
                  
                  // Check if target is reached
                  if (updatedWishlist.currentAmount >= updatedWishlist.targetAmount) {
                    // Play congratulation sound if available
                    if (updatedWishlist.audioPath != null && updatedWishlist.audioPath!.isNotEmpty) {
                      await WishlistService.playAudio(updatedWishlist.audioPath);
                    }
                    
                    // Show congratulation dialog
                    _showCongratulationDialog(updatedWishlist);
                  } else {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Saldo berhasil ditambahkan!')),
                    );
                  }
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Gagal menabung: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showCongratulationDialog(Wishlist item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: NeoColors.primary, // Latar kuning neon khas Neo-Brutalism
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black, width: 3.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(5, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Selamat
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'SELAMAT!',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: NeoColors.white,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 14),
                // Sub-deskripsi dengan teks hitam tebal agar sangat jelas
                const Text(
                  'Target tabunganmu akhirnya tercapai!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                
                // Card Detail Barang Impian
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(3, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        ' Saatnya Membeli ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.black54,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Teks Judul Wishlist dengan warna utama NeoColors.secondary (Biru)
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: NeoColors.black,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Badge Nominal
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: NeoColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: Text(
                          'Rp ${item.targetAmount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text(
                  'Wujud impianmu sudah di depan mata! ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                
                // Tombol Tutup / Mantap
                SizedBox(
                  width: double.infinity,
                  child: NeoButton(
                    text: 'MANTAP! 🔥',
                    color: Colors.black,
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(3, 3),
                  blurRadius: 0,
                )
              ],
            ),
            child: Image.asset(
              'sources/wishlist-logo.webp',
              height: 48,
              width: 48,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.stars, color: Colors.black, size: 40),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black, width: 2.5),
              boxShadow: const [
                BoxShadow(color: Colors.black, offset: Offset(2, 2)),
              ],
            ),
            child: IconButton(
              iconSize: 22,
              icon: const Icon(Icons.refresh, color: Colors.black),
              onPressed: _refreshWishlists,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    final userName = _currentUser?.userMetadata?['full_name'] as String? ?? _currentUser?.email ?? 'User';
    final userEmail = _currentUser?.email ?? '';
    final userInitials = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NeoColors.secondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: Colors.black, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Text(
                userInitials,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: NeoColors.secondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang 🎉',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  userEmail,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(int totalItems) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NeoColors.primary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: const Text(
                    '🔥 TARGET GWEH',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Wujudkan Impian Loe!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ada $totalItems barang impian yang lagi lo perjuangin.',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black, offset: Offset(2, 2)),
              ],
            ),
            child: Image.asset(
              'sources/wishlist-logo.webp',
              height: 45,
              width: 45,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.stars_rounded,
                size: 40,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeoWishlistCard(Wishlist item) {
    final progress = item.progressPercentage;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Pratinjau (Fleksibel)
          if (item.imagePath != null && item.imagePath!.isNotEmpty)
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.imagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Center(child: Icon(Icons.broken_image, size: 30)),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showWishlistDialog(wishlist: item);
                  } else if (value == 'delete') {
                    _showDeleteWishlistDialog(item);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.category,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.audioPath != null && item.audioPath!.isNotEmpty)
                InkWell(
                  onTap: () async {
                    try {
                      await WishlistService.playAudio(item.audioPath!);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal memutar suara: $e')),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: NeoColors.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.black, width: 1),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.volume_up, size: 12, color: Colors.black),
                        SizedBox(width: 2),
                        Text('Putar', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress > 1.0 ? 1.0 : progress,
              backgroundColor: Colors.grey[200],
              color: NeoColors.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rp ${item.currentAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              ),
              Text(
                'Rp ${item.targetAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: NeoButton(
              text: 'Nabung',
              color: NeoColors.secondary,
              textColor: Colors.white,
              onPressed: () => _showAddSavingsDialog(item),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mengecek apakah tampilan layar lebar / desktop (> 800px)
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    final crossAxisCount = isDesktop ? 4 : 2;

    return Scaffold(
      backgroundColor: NeoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderBar(),
            _buildProfileSection(),
            Expanded(
              child: FutureBuilder<List<Wishlist>>(
                future: _futureWishlists,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Column(
                      children: [
                        _buildHeroSection(0),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Belum ada wishlist.\nYuk buat sekarang!',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final wishlists = snapshot.data!;
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildHeroSection(wishlists.length),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount, // 4 untuk desktop, 2 untuk mobile
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: isDesktop ? 0.85 : 0.65, // Rasio disesuaikan agar pas
                          ),
                          itemCount: wishlists.length,
                          itemBuilder: (context, index) {
                            return _buildNeoWishlistCard(wishlists[index]);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: NeoColors.primary,
        onPressed: () => _showWishlistDialog(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}