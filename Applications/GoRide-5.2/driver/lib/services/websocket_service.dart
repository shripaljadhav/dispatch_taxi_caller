import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

/// WebSocket Service for Driver App
/// 
/// Manages WebSocket connection for real-time updates.
/// Replaces Firestore snapshot listeners.
class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  // WebSocket configuration
  static const String wsUrl = 'ws://3.25.153.29:6001';
  
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _messageController;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _isConnecting = false;
  bool _shouldReconnect = true;
  
  final Map<String, StreamController<Map<String, dynamic>>> _channelSubscriptions = {};
  
  /// Connect to WebSocket server
  Future<void> connect() async {
    if (_isConnecting || (_channel != null && _channel!.closeCode == null)) {
      log('[WebSocket] Already connected or connecting');
      return;
    }
    
    _isConnecting = true;
    
    try {
      log('[WebSocket] Connecting to $wsUrl');
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      // Initialize message controller
      _messageController?.close();
      _messageController = StreamController<Map<String, dynamic>>.broadcast();
      
      // Listen to messages
      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDone,
        cancelOnError: false,
      );
      
      _isConnecting = false;
      
      // Start ping timer to keep connection alive
      _startPingTimer();
      
      log('[WebSocket] ✅ Connected successfully');
    } catch (e) {
      _isConnecting = false;
      log('[WebSocket] ❌ Connection error: $e');
      _scheduleReconnect();
    }
  }
  
  /// Disconnect from WebSocket server
  void disconnect() {
    log('[WebSocket] Disconnecting');
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close(1000); // Normal closure (1000 is valid, 1001 is not)
    _channel = null;
    _messageController?.close();
    _messageController = null;
    
    // Close all channel subscriptions
    for (var controller in _channelSubscriptions.values) {
      controller.close();
    }
    _channelSubscriptions.clear();
  }
  
  /// Initialize WebSocket connection
  /// Returns true if connection is successful or already connected
  Future<bool> initialize() async {
    if (isConnected) {
      return true;
    }
    
    try {
      await connect();
      return isConnected;
    } catch (e) {
      log('[WebSocket] ❌ Initialize error: $e');
      return false;
    }
  }

  /// Subscribe to a specific channel with optional event filtering
  Stream<Map<String, dynamic>> subscribe(String channel, {String? eventName}) {
    log('[WebSocket] Subscribing to channel: $channel${eventName != null ? " (event: $eventName)" : ""}');
    
    // Ensure connection is active
    if (_channel == null || _channel!.closeCode != null) {
      connect();
    }
    
    // Create unique key for channel + event combination
    final subscriptionKey = eventName != null ? '$channel:$eventName' : channel;
    
    // Create or reuse stream controller for this subscription
    if (!_channelSubscriptions.containsKey(subscriptionKey)) {
      _channelSubscriptions[subscriptionKey] = StreamController<Map<String, dynamic>>.broadcast();
    }
    
    // Send subscribe message (server expects 'action' not 'type')
    _send({
      'action': 'subscribe',
      'channel': channel,
      if (eventName != null) 'event': eventName,
    });
    
    // Return filtered stream if eventName is specified
    if (eventName != null) {
      return _channelSubscriptions[subscriptionKey]!.stream.where((data) {
        return data['event'] == eventName || data['type'] == eventName;
      });
    }
    
    return _channelSubscriptions[subscriptionKey]!.stream;
  }
  
  /// Unsubscribe from a specific channel
  void unsubscribe(String channel) {
    log('[WebSocket] Unsubscribing from channel: $channel');
    
    _send({
      'action': 'unsubscribe',
      'channel': channel,
    });
    
    _channelSubscriptions[channel]?.close();
    _channelSubscriptions.remove(channel);
  }
  
  /// Send a message through WebSocket
  void _send(Map<String, dynamic> message) {
    if (_channel != null && _channel!.closeCode == null) {
      try {
        _channel!.sink.add(jsonEncode(message));
        log('[WebSocket] Sent: ${message['type']}');
      } catch (e) {
        log('[WebSocket] ❌ Send error: $e');
      }
    } else {
      log('[WebSocket] ⚠️ Cannot send, not connected');
    }
  }
  
  /// Handle incoming messages
  void _handleMessage(dynamic message) {
    try {
      final Map<String, dynamic> data = jsonDecode(message as String);
      final channel = data['channel'] as String?;
      final event = data['event'] as String? ?? data['type'] as String?;
      
      log('[WebSocket] Received: ${data['type']} on ${channel ?? 'unknown'}${event != null ? " (event: $event)" : ""}');
      
      // Route message to specific channel subscribers
      if (channel != null) {
        // Try exact match first (channel:event)
        if (event != null) {
          final exactKey = '$channel:$event';
          if (_channelSubscriptions.containsKey(exactKey)) {
            _channelSubscriptions[exactKey]!.add(data);
          }
        }
        
        // Also route to channel-only subscribers (no event filter)
        if (_channelSubscriptions.containsKey(channel)) {
          _channelSubscriptions[channel]!.add(data);
        }
      }
      
      // Also broadcast to general message stream
      _messageController?.add(data);
    } catch (e) {
      log('[WebSocket] ❌ Message parse error: $e');
    }
  }
  
  /// Handle connection errors
  void _handleError(error) {
    log('[WebSocket] ❌ Error: $error');
    _scheduleReconnect();
  }
  
  /// Handle connection close
  void _handleDone() {
    log('[WebSocket] Connection closed');
    _pingTimer?.cancel();
    
    if (_shouldReconnect) {
      _scheduleReconnect();
    }
  }
  
  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    if (!_shouldReconnect || _reconnectTimer != null) return;
    
    log('[WebSocket] Scheduling reconnect in 5 seconds');
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      _reconnectTimer = null;
      if (_shouldReconnect) {
        connect();
      }
    });
  }
  
  /// Start ping timer to keep connection alive
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _send({'action': 'ping'});
    });
  }
  
  /// Check if connected
  bool get isConnected => _channel != null && _channel!.closeCode == null;
  
  /// Get connection status
  String get status {
    if (_isConnecting) return 'connecting';
    if (isConnected) return 'connected';
    if (_reconnectTimer != null) return 'reconnecting';
    return 'disconnected';
  }
}
