// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$templateByIdHash() => r'7880042069363dffd309b1b068ca7eb0e122275a';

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

/// See also [templateById].
@ProviderFor(templateById)
const templateByIdProvider = TemplateByIdFamily();

/// See also [templateById].
class TemplateByIdFamily extends Family<AsyncValue<ExerciseTemplate?>> {
  /// See also [templateById].
  const TemplateByIdFamily();

  /// See also [templateById].
  TemplateByIdProvider call(
    int id,
  ) {
    return TemplateByIdProvider(
      id,
    );
  }

  @override
  TemplateByIdProvider getProviderOverride(
    covariant TemplateByIdProvider provider,
  ) {
    return call(
      provider.id,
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
  String? get name => r'templateByIdProvider';
}

/// See also [templateById].
class TemplateByIdProvider
    extends AutoDisposeFutureProvider<ExerciseTemplate?> {
  /// See also [templateById].
  TemplateByIdProvider(
    int id,
  ) : this._internal(
          (ref) => templateById(
            ref as TemplateByIdRef,
            id,
          ),
          from: templateByIdProvider,
          name: r'templateByIdProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$templateByIdHash,
          dependencies: TemplateByIdFamily._dependencies,
          allTransitiveDependencies:
              TemplateByIdFamily._allTransitiveDependencies,
          id: id,
        );

  TemplateByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final int id;

  @override
  Override overrideWith(
    FutureOr<ExerciseTemplate?> Function(TemplateByIdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TemplateByIdProvider._internal(
        (ref) => create(ref as TemplateByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<ExerciseTemplate?> createElement() {
    return _TemplateByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TemplateByIdProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin TemplateByIdRef on AutoDisposeFutureProviderRef<ExerciseTemplate?> {
  /// The parameter `id` of this provider.
  int get id;
}

class _TemplateByIdProviderElement
    extends AutoDisposeFutureProviderElement<ExerciseTemplate?>
    with TemplateByIdRef {
  _TemplateByIdProviderElement(super.provider);

  @override
  int get id => (origin as TemplateByIdProvider).id;
}

String _$templateListHash() => r'061f69525017a9a2bcc2359bcfcec3b1ab239778';

/// See also [TemplateList].
@ProviderFor(TemplateList)
final templateListProvider = AutoDisposeAsyncNotifierProvider<TemplateList,
    List<ExerciseTemplate>>.internal(
  TemplateList.new,
  name: r'templateListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$templateListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TemplateList = AutoDisposeAsyncNotifier<List<ExerciseTemplate>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
