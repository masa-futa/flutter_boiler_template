import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mvvm/screen/add_todo/add_todo_screen.dart';
import 'package:mvvm/screen/todo_detail/todo_detail_screen.dart';
import 'package:mvvm/util/router/app_router.dart';
import 'package:todo/todo.dart';
import 'package:ui_kit/ui_kit.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  static String path = '/';
  static String name = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShowDeleteButton = useState(false);

    return Scaffold(
      appBar: AppBar(title: const Text('ホーム')),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCircleIconButton(
            onTap: () async {
              isShowDeleteButton.value = !isShowDeleteButton.value;
            },
            icon: isShowDeleteButton.value
                ? const Icon(Icons.filter_alt)
                : const Icon(Icons.filter_alt_off),
          ),
          const SizedBox(height: 16),
          AppCircleIconButton(
            onTap: () async {
              await AppRouter.push(context, AddTodoScreen.name);
              ref.invalidate(todoListProvider);
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: switch (ref.watch(todoListProvider)) {
        AsyncError(:final error) => ErrorView(message: error.toString()),
        AsyncData(:final value) =>
          value.isEmpty
              ? const Center(child: Text('There is no todo list'))
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) => TodoListTile(
                            todo: value[index],
                            isShowDeleteButton: isShowDeleteButton.value,
                            onChanged: (isChanged) {
                              ref
                                  .read(todoListProvider.notifier)
                                  .changedTodo(
                                    id: value[index].id!,
                                    isDeleted: isChanged,
                                  );
                            },
                            onTap: () {
                              AppRouter.push(context, TodoDetailScreen.name, {
                                'title': value[index].title,
                                'message': value[index].message,
                                'isDone': '${value[index].done}',
                              });
                            },
                          ),
                          itemCount: value.length,
                        ),
                        if (isShowDeleteButton.value)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  ref
                                      .read(todoListProvider.notifier)
                                      .deleteTodo();
                                },
                                child: const Text('削除'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        _ => const LoadingView(),
      },
    );
  }
}
