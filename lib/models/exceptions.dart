class RentalException implements Exception {
  final String message;

  RentalException(this.message);

  @override
  String toString() => 'RentalException: $message';
}

/// Dipakai saat tidak ada koneksi internet / timeout / server tidak terjangkau
class NetworkException implements Exception {
  final String message;

  NetworkException([
    this.message = 'Tidak ada koneksi internet. Periksa jaringan Anda.',
  ]);

  @override
  String toString() => message;
}

/// Dipakai saat HTTP 401 atau token login rusak/kedaluwarsa
class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException([
    this.message = 'Sesi Anda telah berakhir. Silakan masuk kembali.',
  ]);

  @override
  String toString() => message;
}

/// Dipakai saat server menolak data/permintaan (HTTP 400, 403, 404, 422, 500)
class ServerRejectedException implements Exception {
  final int statusCode;
  final String message;

  ServerRejectedException(this.statusCode, this.message);

  @override
  String toString() => 'Ditolak server ($statusCode): $message';
}