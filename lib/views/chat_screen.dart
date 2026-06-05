import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:priyo_ai/models/message_model.dart';
import 'package:provider/provider.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

import 'package:priyo_ai/controllers/providers/chat_controller.dart';
import 'package:priyo_ai/views/profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  int _previousMessageCount = 0;

  @override
  void initState() {
    super.initState();
    // টেক্সট চেঞ্জ হলে Provider-কে জানানো হবে
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final isNotEmpty = _textController.text.trim().isNotEmpty;
    // context.read ব্যবহার করে Provider এর ফাংশন কল করা হচ্ছে, রিবিল্ড ছাড়া
    context.read<ChatController>().setTyping(isNotEmpty);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // এখানে Provider.of কল রিমুভ করা হয়েছে যাতে পুরো Scaffold রিবিল্ড না হয়।

    return GestureDetector(
      onTap: () {
        _focusNode.unfocus();
        context.read<ChatController>().hideEmojiPicker();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F1015),
        appBar: _buildPremiumAppBar(context),
        body: SafeArea(
          child: Column(
            children: [
              // শুধুমাত্র মেসেজ লিস্ট রিবিল্ড হবে
              Expanded(
                child: Consumer<ChatController>(
                  builder: (context, chatController, child) {
                    // নতুন মেসেজ এলে স্ক্রল বটম করার লজিক
                    if (chatController.messages.length !=
                        _previousMessageCount) {
                      _previousMessageCount = chatController.messages.length;
                      _scrollToBottom();
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      itemCount: chatController.messages.length,
                      itemBuilder: (context, index) {
                        final msg = chatController.messages[index];

                        // ==========================================
                        // Date Header Logic
                        // ==========================================
                        bool showDateHeader = false;
                        if (index == 0) {
                          showDateHeader =
                              true; // প্রথম মেসেজের উপরে ডেট দেখাবেই
                        } else {
                          final prevMsg = chatController.messages[index - 1];
                          // আগের মেসেজ এবং এই মেসেজের দিন আলাদা হলে ডেট হেডার দেখাবে
                          showDateHeader = !_isSameDay(
                            prevMsg.timestamp,
                            msg.timestamp,
                          );
                        }

                        return Column(
                          children: [
                            if (showDateHeader) _buildDateHeader(msg.timestamp),

                            // সিস্টেম মেসেজ নাকি সাধারণ চ্যাট তা চেক করা হচ্ছে
                            msg.isSystem
                                ? _buildSystemMessage(msg.text)
                                : _buildMessageBubble(msg),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),

              // টাইপিং ইন্ডিকেটর রিবিল্ড
              Consumer<ChatController>(
                builder: (context, chatController, child) {
                  if (chatController.isLoading) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: TypingIndicator(),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              _buildChatInput(),

              Consumer<ChatController>(
                builder: (context, chatController, child) {
                  return Offstage(
                    offstage: !chatController.showEmojiPicker,
                    child: SizedBox(
                      height: 250,
                      child: EmojiPicker(
                        textEditingController: _textController,
                        config: Config(
                          emojiSet: (locale) => defaultEmojiSet
                              .where((e) => e.category == Category.SMILEYS)
                              .toList(),

                          emojiViewConfig: const EmojiViewConfig(
                            columns: 8,
                            emojiSizeMax: 26,
                            backgroundColor: Color(0xFF181A20),
                          ),

                          categoryViewConfig: CategoryViewConfig(
                            initCategory: Category.SMILEYS,
                            recentTabBehavior: RecentTabBehavior.NONE,
                            customCategoryView:
                                (config, state, tabController, pageController) {
                                  return const SizedBox.shrink();
                                },
                          ),

                          bottomActionBarConfig: BottomActionBarConfig(
                            customBottomActionBar:
                                (config, state, showSearchView) {
                                  return const SizedBox.shrink();
                                },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- CUSTOM PREMIUM APP BAR ---
  PreferredSizeWidget _buildPremiumAppBar(BuildContext context) {
    // আগের মতোই থাকবে... (কোনো পরিবর্তন নেই)
    return AppBar(
      backgroundColor: const Color(0xFF181A20),
      elevation: 2,
      shadowColor: Colors.black45,
      titleSpacing: 0,
      title: GestureDetector(
        onTap: () {
          Get.to(() => const ProfileScreen());
        },
        child: Container(
          color: Colors.transparent,
          child: Row(
            children: [
              const SizedBox(width: 10),
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.pinkAccent,
                backgroundImage: AssetImage('assets/images/img1.jpg'),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Priyo AI",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color.fromARGB(255, 12, 219, 19),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        "Online",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {},
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.sparkles,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "PRO",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(CupertinoIcons.settings, color: Colors.white70),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // --- CUSTOM MESSAGE BUBBLES ---
  Widget _buildMessageBubble(Message msg) {
    bool isUser = msg.isUser;
    String formattedTime = _formatTime(msg.timestamp); // টাইম ফরম্যাট

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, top: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
          minWidth: 80, // টিক মার্ক ও টাইমের জন্য মিনিমাম জায়গা
        ),
        padding: const EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 8),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFF3A3B58), Color(0xFF2A2B40)],
                )
              : const LinearGradient(
                  colors: [Color(0xFFFF5E8B), Color(0xFFD81B60)],
                ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            // মেইন টেক্সট
            Text(
              msg.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.3,
              ),
            ),
            // টাইম এবং টিক মার্ক
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedTime,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  if (isUser) ...[
                    const SizedBox(width: 4),
                    Icon(
                      msg.status == 0
                          ? Icons.check
                          : Icons.done_all, // 0 হলে ১ টিক, না হলে ২ টিক
                      color: msg.status == 2
                          ? Colors.blueAccent
                          : Colors.white70, // 2 হলে ব্লু
                      size: 16,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CUSTOM BOTTOM INPUT FIELD ---
  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF181A20),
        border: Border(top: BorderSide(color: Colors.white10, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 2),
            decoration: const BoxDecoration(
              color: Color(0xFF262A34),
              shape: BoxShape.circle,
            ),
            child: Consumer<ChatController>(
              builder: (context, chatController, child) {
                return IconButton(
                  icon: Icon(
                    chatController.showEmojiPicker
                        ? CupertinoIcons.keyboard
                        : CupertinoIcons.smiley,
                    color: Colors.white70,
                    size: 27,
                  ),
                  onPressed: () {
                    if (chatController.showEmojiPicker) {
                      chatController.hideEmojiPicker();
                      _focusNode.requestFocus();
                    } else {
                      _focusNode.unfocus();
                      chatController.toggleEmojiPicker();
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF262A34),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white12),
              ),
              child: Theme(
                // টেক্সট সিলেকশন কালার আপনার ইমেজের মতো পিঙ্ক রাখা হলো
                data: ThemeData(
                  brightness: Brightness.dark,
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: const Color(0xFFFF5E8B),
                    selectionColor: const Color(0xFFFF5E8B).withOpacity(0.3),
                    selectionHandleColor: const Color(0xFFFF5E8B),
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: const Color(0xFFFF5E8B),
                  onTap: () {
                    context.read<ChatController>().hideEmojiPicker();
                  },
                  decoration: const InputDecoration(
                    hintText: "Type or say something...",
                    hintStyle: TextStyle(color: Colors.white38),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                  ),

                  // ==========================================
                  // হুবহু ইমেজের মতো কাস্টমাইজড পপআপ মেনু
                  // ==========================================
                  contextMenuBuilder: (context, editableTextState) {
                    return TextSelectionToolbar(
                      anchorAbove:
                          editableTextState.contextMenuAnchors.primaryAnchor,
                      anchorBelow:
                          editableTextState
                              .contextMenuAnchors
                              .secondaryAnchor ??
                          editableTextState.contextMenuAnchors.primaryAnchor,

                      // মেনুর ব্যাকগ্রাউন্ড ও শেপ ডিজাইন
                      toolbarBuilder: (context, child) {
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF2A2A2A,
                            ), // ইমেজের মতো ডার্ক গ্রে ব্যাকগ্রাউন্ড
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // পিল শেপ বর্ডার
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },

                      // মেনুর ভেতরের আইটেমগুলো
                      children: [
                        // Cut
                        TextSelectionToolbarTextButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onPressed: () {
                            editableTextState.cutSelection(
                              SelectionChangedCause.toolbar,
                            );
                          },
                          child: const Text(
                            "Cut",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),

                        // Copy
                        TextSelectionToolbarTextButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onPressed: () {
                            editableTextState.copySelection(
                              SelectionChangedCause.toolbar,
                            );
                          },
                          child: const Text(
                            "Copy",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),

                        // ✨ AI Writer
                        TextSelectionToolbarTextButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onPressed: () {
                            editableTextState.hideToolbar();
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("🪄", style: TextStyle(fontSize: 14)),
                              SizedBox(width: 6),
                              Text(
                                "AI Writer",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Consumer<ChatController>(
            builder: (context, chatController, child) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: chatController.isTyping
                    ? Container(
                        key: const ValueKey('send_button'),
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFF5E8B), Color(0xFFD81B60)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            CupertinoIcons.arrow_up,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            if (_textController.text.trim().isNotEmpty) {
                              chatController.sendMessage(_textController.text);
                              _textController.clear();
                              _scrollToBottom();
                            }
                          },
                        ),
                      )
                    : Container(
                        key: const ValueKey('mic_button'),
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: const BoxDecoration(
                          color: Color(0xFF262A34),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            CupertinoIcons.mic,
                            color: Colors.white70,
                            size: 27,
                          ),
                          onPressed: () {},
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, bottom: 12, top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF181A20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Typing",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(width: 4),
          Row(
            children: List.generate(3, (index) {
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double waveOffset = math.sin(
                    (_controller.value * 2 * math.pi) - (index * 1.0),
                  );
                  double translateY = waveOffset < 0 ? waveOffset * 4 : 0;

                  return Transform.translate(
                    offset: Offset(0, translateY),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Colors.pinkAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

// --- TIME FORMATTER HELPER ---
String _formatTime(DateTime time) {
  String hour = time.hour > 12
      ? (time.hour - 12).toString()
      : (time.hour == 0 ? "12" : time.hour.toString());
  String minute = time.minute.toString().padLeft(2, '0');
  String amPm = time.hour >= 12 ? "PM" : "AM";
  return "$hour:$minute $amPm";
}

// --- DATE CHECKER HELPER ---
bool _isSameDay(DateTime date1, DateTime date2) {
  return date1.year == date2.year &&
      date1.month == date2.month &&
      date1.day == date2.day;
}

// --- CUSTOM DATE HEADER (Today, Yesterday, Date) ---
Widget _buildDateHeader(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final msgDate = DateTime(date.year, date.month, date.day);

  String dateString;
  if (msgDate == today) {
    dateString = "Today";
  } else if (msgDate == yesterday) {
    dateString = "Yesterday";
  } else {
    // 24 ঘণ্টা বা গতকালের আগের হলে পুরো ডেট দেখাবে (যেমন: 05/06/2026)
    dateString =
        "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 16),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFF262A34),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      dateString,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

// --- CUSTOM SYSTEM MESSAGE (Disappearing alerts) ---
Widget _buildSystemMessage(String text) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFF262A34).withOpacity(0.6),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 12,
        fontStyle: FontStyle.italic,
      ),
    ),
  );
}
