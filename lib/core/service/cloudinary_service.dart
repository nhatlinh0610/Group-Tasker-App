import 'package:http/http.dart' as http;

import '../../index.dart';

class CloudinaryService {
  static const String cloudName = 'dednwhgrd';
  static const String uploadPreset = 'assignments';
  static const String apiKey = '235795621244819'; // ko có sever nên dùng api key tạm
  static const String apiSecret = 'ApeerrcUihNEaZ-Ei7eJK5tE7v8'; // ko có sever nên dùng api key tạm
  final CloudinaryPublic cloudinary = CloudinaryPublic(cloudName, uploadPreset);

  String generateSignature(String publicId, int timestamp, String apiSecret) {
    String data = 'public_id=$publicId&timestamp=$timestamp$apiSecret';
    var bytes = utf8.encode(data);
    return sha1.convert(bytes).toString();
  }

  // Hàm xác định resource_type dựa trên phần mở rộng tệp
  String getResourceType(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    const videoExtensions = ['mp4', 'mov', 'avi', 'mkv'];

    if (imageExtensions.contains(extension)) {
      return 'image';
    } else if (videoExtensions.contains(extension)) {
      return 'video';
    } else {
      return 'raw'; // Mặc định là raw cho các tệp khác
    }
  }

  // Hàm upload tự động xác định resource_type
  Future<Map<String, String>> uploadToCloudinary(File file, String staffId, String taskId) async {
    try {
      final resourceType = getResourceType(file.path);
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          file.path,
          resourceType:
              resourceType == 'image'
                  ? CloudinaryResourceType.Image
                  : resourceType == 'video'
                  ? CloudinaryResourceType.Video
                  : CloudinaryResourceType.Raw,
        ),
        uploadPreset: uploadPreset,
      );
      print('Tải lên Cloudinary thành công: ${response.secureUrl} (resourceType: $resourceType)');
      return {'secure_url': response.secureUrl, 'public_id': response.publicId};
    } catch (e) {
      throw Exception('Lỗi tải lên Cloudinary: $e');
    }
  }

  // Hàm xóa tệp - tự động thử từng resource_type
  Future<bool> deleteFile(String publicId) async {
    try {
      const resourceTypes = ['raw', 'image', 'video'];

      for (final resourceType in resourceTypes) {
        final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        String signature = generateSignature(publicId, timestamp, apiSecret);

        final apiUrl = Uri.parse(
          'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/destroy',
        );
        final response = await http.post(
          apiUrl,
          body: {
            'public_id': publicId,
            'api_key': apiKey,
            'timestamp': '$timestamp',
            'signature': signature,
          },
        );
        if (response.statusCode == 200) {
          final responseBody = jsonDecode(response.body);
          if (responseBody['result'] == 'ok') {
            return true;
          }
        } else {
          return false;
        }
      }

      print('Không xóa được với bất kỳ resourceType nào');
      return false;
    } catch (e) {
      print('Lỗi khi xóa file: $e');
      return false;
    }
  }

  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted) return true;

      // Android 13+ (API 33): dùng quyền media riêng lẻ
      if (Platform.operatingSystemVersion.contains('Android 13') ||
          Platform.operatingSystemVersion.contains('Android 14')) {
        final photos = await Permission.photos.request();
        final videos = await Permission.videos.request();
        final audio = await Permission.audio.request();

        return photos.isGranted || videos.isGranted || audio.isGranted;
      }

      // Android 10-12
      final storage = await Permission.storage.request();
      return storage.isGranted;
    }

    return true;
  }

  Future<bool> downloadFileToDownloads(String url, BuildContext context) async {
    try {
      // Xin quyền truy cập bộ nhớ

      final status = await requestStoragePermission();
      if (status == false) {
        showErrorDialog(
          context,
          'Không có quyền truy cập bộ nhớ. Vui lòng cấp quyền trong cài đặt.',
        );
        return false;
      }
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        showErrorDialog(context, 'Không thể tải xuống tệp. Vui lòng kiểm tra URL.');
        return false;
      }
      final fileName = Uri.parse(url).pathSegments.last;

      // Lưu vào thư mục /storage/emulated/0/Download
      final directory = Directory('/storage/emulated/0/Download');
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(response.bodyBytes);
      if (!await file.exists() && context.mounted) {
        showErrorDialog(context, 'Không thể lưu tệp vào bộ nhớ. Vui lòng kiểm tra quyền truy cập.');
        return false;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }
}
