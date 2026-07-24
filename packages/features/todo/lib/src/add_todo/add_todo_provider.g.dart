// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_todo_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$addTodoHash() => r'48f400c2679aad050493df0a85fd7311edd35fb2';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$AddTodo extends BuildlessAutoDisposeAsyncNotifier<void> {
  late final String title;
  late final String message;

  FutureOr<void> build({
    required String title,
    required String message,
  });
}

/// See also [AddTodo].
@ProviderFor(AddTodo)
const addTodoProvider = AddTodoFamily();

/// See also [AddTodo].
class AddTodoFamily extends Family<AsyncValue<void>> {
  /// See also [AddTodo].
  const AddTodoFamily();

  /// See also [AddTodo].
  AddTodoProvider call({
    required String title,
    required String message,
  }) {
    return AddTodoProvider(
      title: title,
      message: message,
    );
  }

  @override
  AddTodoProvider getProviderOverride(
    covariant AddTodoProvider provider,
  ) {
    return call(
      title: provider.title,
      message: provider.message,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'addTodoProvider';
}

/// See also [AddTodo].
class AddTodoProvider
    extends AutoDisposeAsyncNotifierProviderImpl<AddTodo, void> {
  /// See also [AddTodo].
  AddTodoProvider({
    required String title,
    required String message,
  }) : this._internal(
          () => AddTodo()
            ..title = title
            ..message = message,
          from: addTodoProvider,
          name: r'addTodoProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$addTodoHash,
          dependencies: AddTodoFamily._dependencies,
          allTransitiveDependencies: AddTodoFamily._allTransitiveDependencies,
          title: title,
          message: message,
        );

  AddTodoProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.title,
    required this.message,
  }) : super.internal();

  final String title;
  final String message;

  @override
  FutureOr<void> runNotifierBuild(
    covariant AddTodo notifier,
  ) {
    return notifier.build(
      title: title,
      message: message,
    );
  }

  @override
  Override overrideWith(AddTodo Function() create) {
    return ProviderOverride(
      origin: this,
      override: AddTodoProvider._internal(
        () => create()
          ..title = title
          ..message = message,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        title: title,
        message: message,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<AddTodo, void> createElement() {
    return _AddTodoProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AddTodoProvider &&
        other.title == title &&
        other.message == message;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, title.hashCode);
    hash = _SystemHash.combine(hash, message.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin AddTodoRef on AutoDisposeAsyncNotifierProviderRef<void> {
  /// The parameter `title` of this provider.
  String get title;

  /// The parameter `message` of this provider.
  String get message;
}

class _AddTodoProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<AddTodo, void>
    with AddTodoRef {
  _AddTodoProviderElement(super.provider);

  @override
  String get title => (origin as AddTodoProvider).title;
  @override
  String get message => (origin as AddTodoProvider).message;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
