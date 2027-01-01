import 'package:flutter/foundation.dart';

import '../../../../data/repositories/wallet_repository.dart';
import '../../../../data/services/photo_picker_service.dart';
import '../../../../domain/models/wallet_item.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({
    required WalletRepository walletRepository,
    required PhotoPickerService photoPickerService,
  }) : _walletRepository = walletRepository,
       _photoPickerService = photoPickerService;

  final WalletRepository _walletRepository;
  final PhotoPickerService _photoPickerService;

  List<WalletItem> _items = const [];
  String _query = '';
  bool _isLoading = true;
  bool _hasError = false;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get isEmpty => _items.isEmpty;

  /// How many photos are kept, whatever is being searched for.
  int get count => _items.length;

  /// The photos whose name has the words being searched for.
  List<WalletItem> get items {
    final wanted = _query.trim().toLowerCase();
    if (wanted.isEmpty) return _items;
    return [
      for (final item in _items)
        if (item.title.toLowerCase().contains(wanted)) item,
    ];
  }

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  Future<void> load() => _run(() async {});

  /// Lets the user take or choose a photo. Its path, or null when they
  /// backed out or the phone would not give one.
  Future<String?> pick({required bool fromCamera}) async {
    try {
      return await _photoPickerService.pick(fromCamera: fromCamera);
    } on Exception catch (error) {
      debugPrint('WalletViewModel: no photo: $error');
      return null;
    }
  }

  Future<void> add({required String sourcePath, required String title}) => _run(
    () => _walletRepository.add(sourcePath: sourcePath, title: title.trim()),
  );

  Future<void> rename(WalletItem item, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(() => _walletRepository.rename(item.id, trimmed));
  }

  /// Lets the user crop and turn the photo of [item]. The item with its new
  /// photo, or null when nothing changed.
  Future<WalletItem?> edit(WalletItem item, {required String title}) async {
    final String? path;
    try {
      path = await _photoPickerService.edit(item.path, title: title);
    } on Exception catch (error) {
      debugPrint('WalletViewModel: no edit: $error');
      return null;
    }
    if (path == null) return null;
    await _run(() => _walletRepository.replacePhoto(item.id, path!));
    return _items.where((kept) => kept.id == item.id).firstOrNull;
  }

  Future<void> delete(WalletItem item) =>
      _run(() => _walletRepository.delete(item.id));

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      _items = List.unmodifiable(await _walletRepository.all());
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('WalletViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
