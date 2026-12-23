import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/product_image.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product; // null = new ad, otherwise edit

  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ProductService();
  final _title = TextEditingController();
  final _price = TextEditingController();
  final _contact = TextEditingController();
  final _semester = TextEditingController();
  final _description = TextEditingController();

  String _category = 'Books';
  String _condition = 'Used';
  String _imageBase64 = '';
  bool _loading = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _title.text = p.title;
      _price.text = p.price.toStringAsFixed(0);
      _contact.text = p.contactNumber;
      _semester.text = p.semester;
      _description.text = p.description;
      _category = p.category;
      _condition = p.condition;
      _imageBase64 = p.imageBase64;
    } else {
      _prefillContact();
    }
  }

  Future<void> _prefillContact() async {
    try {
      final profile = await _service.currentUserProfile();
      if (!mounted) return;
      setState(() => _contact.text = (profile['phone'] ?? '') as String);
    } catch (_) {}
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _contact.dispose();
    _semester.dispose();
    _description.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 700,
        imageQuality: 55,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final encoded = base64Encode(bytes);
      if (encoded.length > 900000) {
        _snack('Photo is too large. Please choose a smaller photo.');
        return;
      }
      setState(() => _imageBase64 = encoded);
    } catch (e) {
      _snack('Could not pick the photo.');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageBase64.isEmpty) {
      _snack('Please add a photo.');
      return;
    }
    setState(() => _loading = true);
    try {
      final price = double.parse(_price.text.trim());
      if (_isEdit) {
        await _service.updateProduct(widget.product!.id, {
          'title': _title.text.trim(),
          'price': price,
          'category': _category,
          'condition': _condition,
          'description': _description.text.trim(),
          'semester': _semester.text.trim(),
          'contactNumber': _contact.text.trim(),
          'imageBase64': _imageBase64,
        });
      } else {
        await _service.addProduct(
          title: _title.text.trim(),
          price: price,
          category: _category,
          condition: _condition,
          description: _description.text.trim(),
          semester: _semester.text.trim(),
          imageBase64: _imageBase64,
          contactNumber: _contact.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _snack('Could not save the ad. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Ad' : 'Post an Ad')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: _imageBase64.isEmpty
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, size: 40),
                                  SizedBox(height: 8),
                                  Text('Tap to add a photo from gallery'),
                                ],
                              )
                            : ProductImage(base64: _imageBase64),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _title,
                      label: 'Title (e.g. Data Structures)',
                      icon: Icons.title,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a title'
                          : null,
                    ),
                    AppTextField(
                      controller: _price,
                      label: 'Price (Rs.)',
                      icon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = double.tryParse((v ?? '').trim());
                        return (n == null || n <= 0) ? 'Enter a valid price' : null;
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: 'Books', child: Text('Books')),
                                DropdownMenuItem(
                                    value: 'Notes', child: Text('Notes')),
                              ],
                              onChanged: (v) =>
                                  setState(() => _category = v ?? 'Books'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _condition,
                              decoration: InputDecoration(
                                labelText: 'Condition',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: 'New', child: Text('New')),
                                DropdownMenuItem(
                                    value: 'Used', child: Text('Used')),
                              ],
                              onChanged: (v) =>
                                  setState(() => _condition = v ?? 'Used'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppTextField(
                      controller: _semester,
                      label: 'Semester / Subject (e.g. Sem 3 - DSA)',
                      icon: Icons.school_outlined,
                    ),
                    AppTextField(
                      controller: _contact,
                      label: 'Contact number (Call / WhatsApp)',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        final digits =
                            (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                        return digits.length < 10
                            ? 'Enter a valid phone number'
                            : null;
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextFormField(
                        controller: _description,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: _loading ? null : _save,
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_isEdit ? 'Save Changes' : 'Post Ad',
                                style: const TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
