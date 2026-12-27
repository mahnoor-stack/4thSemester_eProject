class ApiConfig {
  static const String host = '192.168.2.23'; // <-- CHANGE ME if needed

  static const String root =
      'http://$host/Mahnoor/PhpAPI_in_Flutter/eProject/book_store_adminPanel';
  static const String api = '$root/api';

  /// MySQL stores only "uploads/books/xyz.jpg". This turns it into a full URL.
  static String imageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$root/$path';
  }
}
