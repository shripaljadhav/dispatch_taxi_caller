import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/ChatVideoContainer.dart';
import 'package:driver/model/conversation_model.dart';
import 'package:driver/model/inbox_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/ui/chat_screen/FullScreenImageViewer.dart';
import 'package:driver/ui/chat_screen/FullScreenVideoViewer.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/websocket_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ChatScreens extends StatefulWidget {
  final String? orderId;
  final String? customerId;
  final String? customerName;
  final String? customerProfileImage;
  final String? driverId;
  final String? driverName;
  final String? driverProfileImage;
  final String? token;

  const ChatScreens({Key? key, this.orderId, this.customerId, this.customerName, this.driverName, this.driverId, this.customerProfileImage, this.driverProfileImage, this.token}) : super(key: key);

  @override
  State<ChatScreens> createState() => _ChatScreensState();
}

class _ChatScreensState extends State<ChatScreens> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _controller = ScrollController();
  final ApiRepository _api = ApiRepository();
  final WebSocketService _wsService = WebSocketService();
  String? _currentUserId;
  List<ConversationModel> _messages = [];
  bool _isLoading = true;
  StreamSubscription<Map<String, dynamic>>? _wsSubscription;

  Future<void> _initUserId() async {
    _currentUserId = await ApiService.instance.getUserId();
  }

  Future<void> _loadMessages() async {
    if (widget.orderId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      setState(() => _isLoading = true);
      print('📥 [ChatScreen] Loading messages for order: ${widget.orderId}');
      final messages = await _api.getChatMessages(widget.orderId!);
      print('📥 [ChatScreen] Loaded ${messages.length} messages');
      
      setState(() {
        _messages = messages.map((msg) => _convertApiMessageToConversation(msg)).toList();
        _isLoading = false;
      });
      
      // Scroll to bottom after loading
      if (_controller.hasClients) {
        Timer(const Duration(milliseconds: 300), () {
          if (_controller.hasClients) {
            _controller.jumpTo(_controller.position.maxScrollExtent);
          }
        });
      }
    } catch (e) {
      print('❌ [ChatScreen] Error loading messages: $e');
      setState(() => _isLoading = false);
    }
  }

  ConversationModel _convertApiMessageToConversation(Map<String, dynamic> apiMsg) {
    // Convert API response to ConversationModel
    final senderId = apiMsg['sender_id']?.toString() ?? '';
    final messageType = apiMsg['message_type'] ?? 'text';
    final mediaUrl = apiMsg['media_url'] as String?;
    
    Url? url;
    if (mediaUrl != null && messageType != 'text') {
      url = Url(
        url: mediaUrl,
        mime: messageType == 'image' ? 'image/jpeg' : messageType == 'video' ? 'video/mp4' : '',
      );
    }

    return ConversationModel(
      id: apiMsg['id']?.toString() ?? const Uuid().v4(),
      senderId: senderId,
      receiverId: senderId == _currentUserId ? widget.customerId : widget.driverId,
      orderId: apiMsg['order_id']?.toString() ?? widget.orderId,
      message: apiMsg['message'] ?? '',
      messageType: messageType,
      url: url,
      createdAt: apiMsg['created_at'] != null 
          ? DateTime.tryParse(apiMsg['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  void _setupWebSocketSubscription() {
    if (widget.orderId == null) return;

    // Initialize WebSocket connection
    _wsService.initialize();

    // Subscribe to order chat channel
    final channel = 'order_chat_${widget.orderId}';
    _wsSubscription = _wsService.subscribe(channel, eventName: 'new_message')
        .listen((data) {
      print('📨 [ChatScreen] WebSocket received: $data');
      if (data['type'] == 'new_message' && data['message'] != null) {
        final messageData = data['message'] as Map<String, dynamic>;
        final conversation = _convertApiMessageToConversation(messageData);
        
        setState(() {
          // Check if message already exists (avoid duplicates)
          if (!_messages.any((m) => m.id == conversation.id)) {
            print('✅ [ChatScreen] Adding new message: ${conversation.id}');
            _messages.add(conversation);
            // Scroll to bottom
            if (_controller.hasClients) {
              Timer(const Duration(milliseconds: 100), () {
                if (_controller.hasClients) {
                  _controller.jumpTo(_controller.position.maxScrollExtent);
                }
              });
            }
          } else {
            print('⚠️ [ChatScreen] Message already exists: ${conversation.id}');
          }
        });
      } else {
        // If we receive any message event, reload all messages to ensure we have the latest
        print('🔄 [ChatScreen] Reloading messages due to WebSocket event');
        _loadMessages();
      }
    }, onError: (error) {
      print('❌ [ChatScreen] WebSocket subscription error: $error');
    });
  }

  @override
  void initState() {
    super.initState();
    _initUserId().then((_) {
      // Load messages immediately
      _loadMessages();
      // Retry multiple times to catch messages that might have been sent just before opening
      Timer(const Duration(milliseconds: 300), () {
        if (mounted) {
          _loadMessages();
        }
      });
      Timer(const Duration(milliseconds: 800), () {
        if (mounted) {
          _loadMessages();
        }
      });
      Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          _loadMessages();
        }
      });
      _setupWebSocketSubscription();
    });
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _messageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Text("${widget.customerName.toString()}\n#${widget.orderId.toString()}", maxLines: 2, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
        leading: InkWell(
            onTap: () {
              Get.back();
            },
            child: const Icon(
              Icons.arrow_back,
            )),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8, bottom: 8),
        child: Column(
          children: <Widget>[
            Expanded(
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    // currentRecordingState = RecordingState.HIDDEN;
                  });
                },
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                        ? Center(child: Text("No messages found".tr))
                        : ListView.builder(
                            controller: _controller,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];
                              final isMe = message.senderId == _currentUserId;
                              return chatItemView(isMe, message);
                            },
                          ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 50,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: TextField(
                    textInputAction: TextInputAction.send,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.sentences,
                    controller: _messageController,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.only(left: 10),
                      filled: true,
                      disabledBorder: OutlineInputBorder(
                        borderRadius: const BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: const BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: const BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: const BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: const BorderRadius.all(Radius.circular(30)),
                        borderSide: BorderSide(color: themeChange.getThem() ? AppColors.darkTextFieldBorder : AppColors.textFieldBorder, width: 1),
                      ),
                      suffixIcon: IconButton(
                        onPressed: () async {
                          if (_messageController.text.isNotEmpty) {
                            _sendMessage(_messageController.text, null, '', 'text');
                            _messageController.clear();
                            setState(() {});
                          } else {
                            ShowToastDialog.showToast("Please enter text".tr);
                          }
                        },
                        icon: const Icon(Icons.send_rounded),
                      ),
                      prefixIcon: IconButton(
                        onPressed: () async {
                          _onCameraClick();
                        },
                        icon: const Icon(Icons.camera_alt),
                      ),
                      hintText: 'Start typing ...'.tr,
                    ),
                    onSubmitted: (value) async {
                      if (_messageController.text.isNotEmpty) {
                        _sendMessage(_messageController.text, null, '', 'text');
                        Timer(const Duration(milliseconds: 500), () => _controller.jumpTo(_controller.position.maxScrollExtent));
                        _messageController.clear();
                        setState(() {});
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chatItemView(bool isMe, ConversationModel data) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Container(
      padding: const EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 10),
      child: isMe
          ? Align(
              alignment: Alignment.topRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  data.messageType == "text"
                      ? Container(
                          decoration: BoxDecoration(
                            color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary,
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(10)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Text(
                            data.message.toString(),
                            style: TextStyle(
                                color: data.senderId == _currentUserId
                                    ? themeChange.getThem()
                                        ? Colors.black
                                        : Colors.white
                                    : Colors.black),
                          ),
                        )
                      : data.messageType == "image"
                          ? ConstrainedBox(
                              constraints: const BoxConstraints(
                                minWidth: 50,
                                maxWidth: 200,
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(10)),
                                child: Stack(alignment: Alignment.center, children: [
                                  GestureDetector(
                                    onTap: () {
                                      Get.to(FullScreenImageViewer(
                                        imageUrl: data.url!.url,
                                      ));
                                    },
                                    child: Hero(
                                      tag: data.url!.url,
                                      child: CachedNetworkImage(
                                        imageUrl: data.url!.url,
                                        placeholder: (context, url) => Constant.loader(context),
                                        errorWidget: (context, url, error) => const Icon(Icons.error),
                                      ),
                                    ),
                                  ),
                                ]),
                              ))
                          : FloatingActionButton(
                              mini: true,
                              heroTag: data.id,
                              onPressed: () {
                                Get.to(FullScreenVideoViewer(
                                  heroTag: data.id.toString(),
                                  videoUrl: data.url!.url,
                                ));
                              },
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                              ),
                            ),
                  const SizedBox(
                    height: 2,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("Me".tr, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400)),
                      Text(Constant.dateAndTimeFormatTimestamp(data.createdAt), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    data.messageType == "text"
                        ? Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
                              color: Colors.grey.shade300,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Text(
                              data.message.toString(),
                              style: GoogleFonts.poppins(color: data.senderId == _currentUserId ? Colors.white : Colors.black),
                            ),
                          )
                        : data.messageType == "image"
                            ? ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 50,
                                  maxWidth: 200,
                                ),
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
                                  child: Stack(alignment: Alignment.center, children: [
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(FullScreenImageViewer(
                                          imageUrl: data.url!.url,
                                        ));
                                      },
                                      child: Hero(
                                        tag: data.url!.url,
                                        child: CachedNetworkImage(
                                          imageUrl: data.url!.url,
                                          placeholder: (context, url) => Constant.loader(context),
                                          errorWidget: (context, url, error) => const Icon(Icons.error),
                                        ),
                                      ),
                                    ),
                                  ]),
                                ))
                            : FloatingActionButton(
                                mini: true,
                                heroTag: data.id,
                                onPressed: () {
                                  Get.to(FullScreenVideoViewer(
                                    heroTag: data.id.toString(),
                                    videoUrl: data.url!.url,
                                  ));
                                },
                                child: const Icon(
                                  Icons.play_arrow,
                                ),
                              ),
                  ],
                ),
                const SizedBox(
                  height: 2,
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.customerName.toString(), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400)),
                    Text(Constant.dateAndTimeFormatTimestamp(data.createdAt), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400)),
                  ],
                ),
              ],
            ),
    );
  }

  _sendMessage(String message, Url? url, String videoThumbnail, String messageType) async {
    if (widget.orderId == null || _currentUserId == null) {
      ShowToastDialog.showToast("Unable to send message".tr);
      return;
    }

    try {
      // Send message via API
      final messageData = await _api.sendChatMessage(
        orderId: widget.orderId!,
        message: message,
        senderId: int.parse(_currentUserId!),
        senderType: 'driver',
        messageType: messageType,
        mediaUrl: url?.url,
      );

      if (messageData != null) {
        // Optimistically add the message to the list (WebSocket will also send it, but this prevents reload)
        final conversation = _convertApiMessageToConversation(messageData);
        setState(() {
          // Check if message already exists (avoid duplicates from WebSocket)
          if (!_messages.any((m) => m.id == conversation.id)) {
            _messages.add(conversation);
          }
        });
        
        // Scroll to bottom
        if (_controller.hasClients) {
          Timer(const Duration(milliseconds: 100), () {
            if (_controller.hasClients) {
              _controller.jumpTo(_controller.position.maxScrollExtent);
            }
          });
        }

        // Send notification
        Map<String, dynamic> playLoad = <String, dynamic>{
          "type": "chat",
          "driverId": widget.driverId,
          "customerId": widget.customerId,
          "orderId": widget.orderId,
        };

        String notificationBody = message;
        if (url != null) {
          if (url.mime.contains('image')) {
            notificationBody = "sent an image";
          } else if (url.mime.contains('video')) {
            notificationBody = "sent a video";
          } else if (url.mime.contains('audio')) {
            notificationBody = "Sent a voice message";
          }
        }

        // Send notification if token is available
        if (widget.token != null && widget.token!.isNotEmpty) {
          SendNotification.sendOneNotification(
            title: "${widget.driverName} ${messageType == "image" ? "sent image to you" : messageType == "video" ? "sent video to you" : "sent message to you"}",
            body: notificationBody,
            token: widget.token.toString(),
            payload: playLoad,
          );
        }
      } else {
        ShowToastDialog.showToast("Failed to send message".tr);
      }
    } catch (e) {
      print('Error sending message: $e');
      ShowToastDialog.showToast("Failed to send message".tr);
    }
  }

  final ImagePicker _imagePicker = ImagePicker();

  _onCameraClick() {
    final action = CupertinoActionSheet(
      message: Text(
        'Send Media'.tr,
        style: GoogleFonts.poppins(fontSize: 15.0),
      ),
      actions: <Widget>[
        CupertinoActionSheetAction(
          isDefaultAction: false,
          onPressed: () async {
            Get.back();
            XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
            if (image != null) {
              Url url = await Constant().uploadChatImageToFireStorage(File(image.path));
              _sendMessage('', url, '', 'image');
            }
          },
          child:  Text("Choose image from gallery".tr),
        ),
        CupertinoActionSheetAction(
          isDefaultAction: false,
          onPressed: () async {
            Navigator.pop(context);
            XFile? galleryVideo = await _imagePicker.pickVideo(source: ImageSource.gallery);
            if (galleryVideo != null) {
              ChatVideoContainer? videoContainer = await Constant().uploadChatVideoToFireStorage(File(galleryVideo.path));
              if(videoContainer != null){
                _sendMessage('', videoContainer.videoUrl, videoContainer.thumbnailUrl, 'video');
              }else{
                ShowToastDialog.showToast("Message sent failed");
              }
            }
          },
          child:  Text("Choose video from gallery".tr),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: false,
          onPressed: () async {
            Navigator.pop(context);
            XFile? image = await _imagePicker.pickImage(source: ImageSource.camera);
            if (image != null) {
              Url url = await Constant().uploadChatImageToFireStorage(File(image.path));
              _sendMessage('', url, '', 'image');
            }
          },
          child:  Text("Take a Photo".tr),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: false,
          onPressed: () async {
            Navigator.pop(context);
            XFile? recordedVideo = await _imagePicker.pickVideo(source: ImageSource.camera);
            if (recordedVideo != null) {
              ChatVideoContainer? videoContainer = await Constant().uploadChatVideoToFireStorage(File(recordedVideo.path));
              if(videoContainer != null){
                _sendMessage('', videoContainer.videoUrl, videoContainer.thumbnailUrl, 'video');
              }else{
                ShowToastDialog.showToast("Message sent failed");
              }
            }
          },
          child:  Text("Record video".tr),
        )
      ],
      cancelButton: CupertinoActionSheetAction(
        child:  Text(
          'Cancel'.tr,
        ),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
    );
    showCupertinoModalPopup(context: context, builder: (context) => action);
  }
}
