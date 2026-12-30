import 'dart:async';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class DeviceResult<T> {
  final T? value;
  final String? errorMessage;

  const DeviceResult.success(this.value) : errorMessage = null;
  const DeviceResult.failure(this.errorMessage) : value = null;

  bool get isSuccess => errorMessage == null && value != null;
}

class DeviceFeatureService {
  final ImagePicker _picker = ImagePicker();

  /// Fitur Perangkat 1: Ambil foto kondisi alat dari kamera atau galeri
  Future<DeviceResult<String>> pickEquipmentPhoto({
    required ImageSource source,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 75,
      );
      if (file == null) {
        return const DeviceResult.failure('Pemilihan foto dibatalkan.');
      }
      return DeviceResult.success(file.path);
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('denied')) {
        return const DeviceResult.failure(
          'Izin kamera/galeri ditolak. Aktifkan di Pengaturan aplikasi jika ingin melampirkan foto.',
        );
      }
      if (e.code.contains('no_available_camera')) {
        return const DeviceResult.failure(
          'Perangkat ini tidak memiliki kamera yang tersedia.',
        );
      }
      return DeviceResult.failure(
        'Tidak bisa membuka kamera/galeri: ${e.message ?? e.code}',
      );
    } on MissingPluginException {
      return const DeviceResult.failure(
        'Fitur kamera/galeri tidak didukung pada perangkat ini.',
      );
    } on UnsupportedError {
      return const DeviceResult.failure(
        'Fitur kamera/galeri tidak didukung pada platform ini.',
      );
    } catch (_) {
      return const DeviceResult.failure(
        'Gagal mengakses kamera/galeri pada perangkat ini.',
      );
    }
  }

  /// Fitur Perangkat 2: Ambil koordinat lokasi penyimpanan/pengambilan alat
  Future<DeviceResult<String>> getCurrentLocationLabel() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const DeviceResult.failure(
          'Layanan lokasi (GPS) sedang mati. Nyalakan GPS lalu coba lagi.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const DeviceResult.failure(
          'Izin lokasi ditolak. Anda tetap bisa menyimpan alat tanpa lokasi.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return const DeviceResult.failure(
          'Izin lokasi diblokir permanen. Buka Pengaturan aplikasi untuk mengizinkan lokasi.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final lat = pos.latitude.toStringAsFixed(5);
      final lng = pos.longitude.toStringAsFixed(5);
      return DeviceResult.success('$lat, $lng');
    } on TimeoutException {
      return const DeviceResult.failure(
        'Gagal mendapatkan sinyal lokasi (waktu habis).',
      );
    } on MissingPluginException {
      return const DeviceResult.failure(
        'Fitur lokasi tidak didukung pada perangkat ini.',
      );
    } on UnsupportedError {
      return const DeviceResult.failure(
        'Fitur lokasi tidak didukung pada platform ini.',
      );
    } on PermissionDeniedException {
      return const DeviceResult.failure(
        'Izin lokasi ditolak oleh sistem.',
      );
    } catch (_) {
      return const DeviceResult.failure(
        'Tidak dapat mengambil lokasi saat ini.',
      );
    }
  }
}