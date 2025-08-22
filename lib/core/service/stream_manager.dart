import 'dart:async';

/// Singleton class quản lý tất cả streams của app
class StreamManager {
  static final StreamManager _instance = StreamManager._internal();
  factory StreamManager() => _instance;
  StreamManager._internal();
  final Map<String, dynamic> _lastData = {};

  // Map lưu trữ các stream controller theo key
  final Map<String, StreamController> _controllers = {};
  final Map<String, StreamSubscription> _subscriptions = {};

  // Các key cho từng loại stream
  static const String groupListStream = 'group_list';
  static const String invitationsStream = 'invitations';
  static const String chatStream = 'chat';

  /// Tạo hoặc lấy stream controller đã có
  StreamController<T> getOrCreateController<T>(String key) {
    if (_controllers.containsKey(key) && !_controllers[key]!.isClosed) {
      return _controllers[key] as StreamController<T>;
    }

    final controller = StreamController<T>.broadcast();
    _controllers[key] = controller;
    return controller;
  }

  // Thêm method để cache data
  void cacheData<T>(String key, T data) {
    _lastData[key] = data;
  }

  /// Lấy stream theo key
  Stream<T>? getStream<T>(String key) {
    final controller = _controllers[key] as StreamController<T>?;
    if (controller != null) {
      // ✅ Emit cached data sau khi return stream
      if (_lastData.containsKey(key)) {
        Future.microtask(() {
          if (!controller.isClosed) {
            controller.add(_lastData[key] as T);
          }
        });
      }
    }
    return controller?.stream;
  }

  /// Đăng ký subscription
  void addSubscription(String key, StreamSubscription subscription) {
    // Cancel subscription cũ nếu có
    _subscriptions[key]?.cancel();
    _subscriptions[key] = subscription;
  }

  /// Hủy một stream cụ thể
  void disposeStream(String key) {
    _subscriptions[key]?.cancel();
    _subscriptions.remove(key);

    _controllers[key]?.close();
    _controllers.remove(key);
  }

  /// Hủy tất cả streams
  void disposeAll() {
    for (var subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();

    for (var controller in _controllers.values) {
      controller.close();
    }
    _controllers.clear();

    _lastData.clear();
  }

  /// Kiểm tra stream có đang active không
  bool isStreamActive(String key) {
    return _controllers.containsKey(key) && !_controllers[key]!.isClosed;
  }
}

/// Mixin để các repository có thể sử dụng StreamManager
mixin StreamManagerMixin {
  final StreamManager _streamManager = StreamManager();

  StreamController<T> getOrCreateController<T>(String key) {
    return _streamManager.getOrCreateController<T>(key);
  }

  Stream<T>? getStream<T>(String key) {
    return _streamManager.getStream<T>(key);
  }

  void addSubscription(String key, StreamSubscription subscription) {
    _streamManager.addSubscription(key, subscription);
  }

  void disposeStream(String key) {
    _streamManager.disposeStream(key);
  }

  void cacheData<T>(String key, T data) {
    _streamManager.cacheData(key, data);
  }

  void disposeAll() {
    _streamManager.disposeAll();
  }

  bool isStreamActive(String key) {
    return _streamManager.isStreamActive(key);
  }
}
