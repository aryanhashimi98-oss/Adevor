import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/user_service.dart';
import '../../models/chat_model.dart';
import '../widgets/navigation_bar.dart';

/// Inbox page showing list of chats
class InboxPage extends ConsumerWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please login')),
      );
    }

    final chatsAsync = ref.watch(userChatsProvider(currentUser.id));

    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: chatsAsync.when(
              data: (chats) {
                if (chats.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48),
                      child: Text('No conversations yet'),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    final otherUserId = chat.user1Id == currentUser.id
                        ? chat.user2Id
                        : chat.user1Id;

                    return FutureBuilder(
                      future: ref.read(userServiceProvider).getUserById(otherUserId),
                      builder: (context, snapshot) {
                        final otherUser = snapshot.data;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: otherUser?.avatarUrl != null
                                ? NetworkImage(otherUser!.avatarUrl!)
                                : null,
                            child: otherUser?.avatarUrl == null
                                ? Text(otherUser?.fullName?.substring(0, 1).toUpperCase() ?? '?')
                                : null,
                          ),
                          title: Text(otherUser?.fullName ?? 'Unknown User'),
                          subtitle: Text('Tap to open conversation'),
                          trailing: Text(
                            '${chat.updatedAt.day}/${chat.updatedAt.month}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          onTap: () => context.go('/chat/${chat.id}'),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}

