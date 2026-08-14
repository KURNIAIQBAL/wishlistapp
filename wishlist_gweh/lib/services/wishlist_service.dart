import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import '../models/wishlist_model.dart';

class WishlistService {
  static const String baseUrl = 'http://localhost:3000/api/wishlists';
  static final AudioPlayer _audioPlayer = AudioPlayer();

  static Future<http.MultipartFile?> _toMultipartFile(String fieldName, PlatformFile? file) async {
    if (file == null) {
      return null;
    }

    if (file.bytes != null && file.bytes!.isNotEmpty) {
      return http.MultipartFile.fromBytes(fieldName, file.bytes!, filename: file.name);
    }

    String? filePath;
    try {
      filePath = file.path;
    } catch (_) {
      filePath = null;
    }

    if (filePath != null && filePath.isNotEmpty) {
      return http.MultipartFile.fromPath(fieldName, filePath, filename: file.name);
    }

    return null;
  }

  static Future<List<Wishlist>> fetchWishlists(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true) {
          final List<dynamic> data = body['data'];
          return data.map((json) => Wishlist.fromJson(json)).toList();
        }
        throw Exception(body['error'] ?? 'Gagal mengambil data wishlist');
      }
      throw Exception('Server Error Code: ${response.statusCode}');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  static Future<Wishlist> createWishlist({
    required String userId,
    required String title,
    required String category,
    required double targetAmount,
    String? audioPath,
    String? imagePath,
    PlatformFile? audioFile,
    PlatformFile? imageFile,
  }) async {
    try {
      final hasMedia = imageFile != null || audioFile != null || imagePath != null || audioPath != null;

      if (hasMedia) {
        final request = http.MultipartRequest('POST', Uri.parse(baseUrl));
        request.fields['user_id'] = userId;
        request.fields['title'] = title;
        request.fields['category'] = category;
        request.fields['target_amount'] = targetAmount.toString();
        if (imagePath != null && imagePath.isNotEmpty) {
          request.fields['image_path'] = imagePath;
        }
        if (audioPath != null && audioPath.isNotEmpty) {
          request.fields['audio_path'] = audioPath;
        }

        final imagePart = await _toMultipartFile('image', imageFile);
        if (imagePart != null) {
          request.files.add(imagePart);
        }

        final audioPart = await _toMultipartFile('audio', audioFile);
        if (audioPart != null) {
          request.files.add(audioPart);
        }

        final streamed = await request.send();
        final response = await http.Response.fromStream(streamed);

        if (response.statusCode == 201) {
          final Map<String, dynamic> body = jsonDecode(response.body);
          return Wishlist.fromJson(body['data']);
        }

        final Map<String, dynamic> body = jsonDecode(response.body);
        throw Exception(body['error'] ?? 'Gagal menyimpan wishlist');
      }

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'title': title,
          'category': category,
          'target_amount': targetAmount,
          'image_path': imagePath,
          'audio_path': audioPath,
        }),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Wishlist.fromJson(body['data']);
      }

      final Map<String, dynamic> body = jsonDecode(response.body);
      throw Exception(body['error'] ?? 'Gagal menyimpan wishlist');
    } catch (e) {
      throw Exception('Gagal mengirim data ke server: $e');
    }
  }

  static Future<Wishlist> updateWishlist(
    String wishlistId, {
    required String title,
    required String category,
    required double targetAmount,
    String? imagePath,
    String? audioPath,
    bool clearImage = false,
    bool clearAudio = false,
    PlatformFile? imageFile,
    PlatformFile? audioFile,
  }) async {
    try {
      // Only use multipart if we have new files to upload
      final hasNewFiles = imageFile != null || audioFile != null;
      
      if (hasNewFiles || clearImage || clearAudio) {
        // Use multipart for file uploads
        final request = http.MultipartRequest('PATCH', Uri.parse('$baseUrl/$wishlistId'));
        request.fields['title'] = title;
        request.fields['category'] = category;
        request.fields['target_amount'] = targetAmount.toString();

        // Handle image: clear if requested, otherwise keep existing or use new file
        if (clearImage) {
          request.fields['clear_image'] = 'true';
        } else if (imagePath != null && imagePath.isNotEmpty) {
          // Only set if it's not a URL (local path means it's new)
          if (!imagePath.startsWith('http://') && !imagePath.startsWith('https://')) {
            // This is a new local file
          } else {
            // This is an existing URL, preserve it
            request.fields['image_path'] = imagePath;
          }
        }

        // Handle audio: clear if requested, otherwise keep existing or use new file
        if (clearAudio) {
          request.fields['clear_audio'] = 'true';
        } else if (audioPath != null && audioPath.isNotEmpty) {
          // Only set if it's not a URL (local path means it's new)
          if (!audioPath.startsWith('http://') && !audioPath.startsWith('https://')) {
            // This is a new local file
          } else {
            // This is an existing URL, preserve it
            request.fields['audio_path'] = audioPath;
          }
        }

        // Add new files if provided
        final imagePart = await _toMultipartFile('image', imageFile);
        if (imagePart != null) {
          request.files.add(imagePart);
        }

        final audioPart = await _toMultipartFile('audio', audioFile);
        if (audioPart != null) {
          request.files.add(audioPart);
        }

        final streamed = await request.send();
        final response = await http.Response.fromStream(streamed);

        if (response.statusCode == 200) {
          final Map<String, dynamic> body = jsonDecode(response.body);
          return Wishlist.fromJson(body['data']);
        }

        final Map<String, dynamic> body = jsonDecode(response.body);
        throw Exception(body['error'] ?? 'Gagal mengubah wishlist');
      }

      // Use JSON for simple updates without file changes
      final response = await http.patch(
        Uri.parse('$baseUrl/$wishlistId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'category': category,
          'target_amount': targetAmount,
          'image_path': clearImage ? null : imagePath,
          'audio_path': clearAudio ? null : audioPath,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Wishlist.fromJson(body['data']);
      }

      final Map<String, dynamic> body = jsonDecode(response.body);
      throw Exception(body['error'] ?? 'Gagal mengubah wishlist');
    } catch (e) {
      throw Exception('Gagal memperbarui wishlist: $e');
    }
  }

  static Future<void> deleteWishlist(String wishlistId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$wishlistId'));

      if (response.statusCode != 200 && response.statusCode != 204) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        throw Exception(body['error'] ?? 'Gagal menghapus wishlist');
      }
    } catch (e) {
      throw Exception('Gagal menghapus wishlist: $e');
    }
  }

  static Future<void> playAudio(String? audioUrl) async {
    try {
      if (audioUrl == null || audioUrl.isEmpty) return;
      
      // Stop any currently playing audio
      await _audioPlayer.stop();
      
      // Play the audio from URL
      await _audioPlayer.play(UrlSource(audioUrl));
    } catch (e) {
      // Silently fail if audio can't be played
      print('Failed to play audio: $e');
    }
  }

  static Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print('Failed to stop audio: $e');
    }
  }

  static Future<Wishlist> addSavings({
    required String wishlistId,
    required double amount,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$wishlistId/add-savings'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'amount': amount}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Wishlist.fromJson(body['data']);
      }

      final Map<String, dynamic> body = jsonDecode(response.body);
      throw Exception(body['error'] ?? 'Gagal memperbarui tabungan');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }
}