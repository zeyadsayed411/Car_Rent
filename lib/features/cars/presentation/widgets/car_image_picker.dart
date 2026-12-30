import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../data/services/cloudinary_image_uploader.dart';

class CarImagePicker extends StatefulWidget {
  const CarImagePicker({
    required this.onUploaded,
    this.initialImageUrl,
    this.uploader,
    super.key,
  });

  final ValueChanged<CloudinaryImageAsset> onUploaded;
  final String? initialImageUrl;
  final CloudinaryImageUploader? uploader;

  @override
  State<CarImagePicker> createState() => _CarImagePickerState();
}

class _CarImagePickerState extends State<CarImagePicker> {
  late final CloudinaryImageUploader _uploader =
      widget.uploader ?? CloudinaryImageUploader();
  bool _uploading = false;
  String? _error;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.initialImageUrl;
  }

  Future<void> _pickAndUpload() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (files.isEmpty || !mounted) return;

    final file = files.single;

    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      final bytes = await file.readAsBytes();
      final asset = await _uploader.uploadCarImage(
        bytes: bytes,
        fileName: file.name,
      );
      if (!mounted) return;
      setState(() => _imageUrl = asset.secureUrl);
      widget.onUploaded(asset);
    } on CloudinaryUploadException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not read the selected image.');
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 180,
          width: double.infinity,
          color: const Color(0xFFEAF1F5),
          child: _imageUrl == null
              ? const Icon(
                  Icons.directions_car_filled_outlined,
                  size: 52,
                  color: FleetColors.muted,
                )
              : Image.network(
                  _imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    size: 42,
                    color: FleetColors.muted,
                  ),
                ),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _uploading ? null : _pickAndUpload,
        icon: _uploading
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_photo_alternate_outlined),
        label: Text(_uploading ? 'Uploading image…' : 'Choose car image'),
      ),
      if (_error case final message?) ...[
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(color: Color(0xFFB42318), fontSize: 12),
        ),
      ],
    ],
  );
}
