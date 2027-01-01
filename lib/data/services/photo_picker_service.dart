import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Gets a photo from the camera or from the phone's pictures.
abstract interface class PhotoPickerService {
  /// The path of the photo, or null when the user backed out.
  Future<String?> pick({required bool fromCamera});

  /// Lets the user crop and turn the photo at [path]. The path of the
  /// changed copy, or null when they backed out.
  Future<String?> edit(String path, {required String title});
}

class SystemPhotoPickerService implements PhotoPickerService {
  final _picker = ImagePicker();

  /// Sharp enough to read a card, small enough to keep many.
  static const _maxSide = 2400.0;

  @override
  Future<String?> pick({required bool fromCamera}) async {
    final photo = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: 90,
    );
    return photo?.path;
  }

  @override
  Future<String?> edit(String path, {required String title}) async {
    final edited = await ImageCropper().cropImage(
      sourcePath: path,
      compressQuality: 92,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
        ),
        IOSUiSettings(title: title, aspectRatioLockEnabled: false),
      ],
    );
    return edited?.path;
  }
}
