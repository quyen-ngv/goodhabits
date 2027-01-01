import 'package:companion/ui/features/notes/view_models/wallet_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_services.dart';

void main() {
  late WalletViewModel viewModel;

  setUp(() async {
    viewModel = WalletViewModel(
      walletRepository: InMemoryWalletRepository(),
      photoPickerService: FakePhotoPickerService('picked.jpg'),
    );
    await viewModel.load();
  });

  test('adds the picked photo under a trimmed name', () async {
    final path = await viewModel.pick(fromCamera: false);
    await viewModel.add(sourcePath: path!, title: '  ID front ');

    expect(viewModel.items.single.title, 'ID front');
    expect(viewModel.items.single.path, 'picked.jpg');
  });

  test('search keeps the photos whose name has the words', () async {
    await viewModel.add(sourcePath: 'a.jpg', title: 'ID front');
    await viewModel.add(sourcePath: 'b.jpg', title: 'Train ticket');

    viewModel.search('TICKET');

    expect([for (final item in viewModel.items) item.title], ['Train ticket']);
    expect(viewModel.isEmpty, isFalse);
  });

  test('a blank new name changes nothing', () async {
    await viewModel.add(sourcePath: 'a.jpg', title: 'ID front');

    await viewModel.rename(viewModel.items.single, '   ');

    expect(viewModel.items.single.title, 'ID front');
  });

  test('deletes a photo', () async {
    await viewModel.add(sourcePath: 'a.jpg', title: 'ID front');

    await viewModel.delete(viewModel.items.single);

    expect(viewModel.isEmpty, isTrue);
  });
}
