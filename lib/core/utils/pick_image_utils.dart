import '../../../index.dart';

class PickImageUtils {
  final ImagePicker _imagePicker = ImagePicker();

  Future<File?> pickImage(ImageSource source, BuildContext context) async {
    // Kiểm tra quyền truy cập
    // PermissionStatus status;
    // if (source == ImageSource.camera) {
    //   status = await Permission.camera.request();
    // } else if (source == ImageSource.gallery) {
    //   status = await Permission.photos.request();
    // } else {
    //   status = await Permission.storage.request();
    // }
    // if (status.isGranted) {
    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: source, // Nguồn ảnh: camera hoặc gallery
        imageQuality: 85,
        maxWidth: MediaQuery.sizeOf(context).width,
        maxHeight: MediaQuery.sizeOf(context).height * 1,
      );
      if (pickedImage != null) {
        print("Image picked: ${pickedImage.path}");

        return File(pickedImage.path);
      }
    } catch (e) {
      print("Lỗi khi chọn ảnh: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đã xảy ra lỗi khi chọn ảnh")),
      );
    }
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text(
    //         "Quyền truy cập bị từ chối. Vui lòng cấp quyền trong cài đặt.",
    //       ),
    //     ),
    //   );
    // }
    // return null;
  }
}
