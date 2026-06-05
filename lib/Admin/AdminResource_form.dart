import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/services.dart';
import '../../widgets/widgets.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';

class AdminResourceFormScreen extends StatefulWidget {
  final Resource? resource;

  const AdminResourceFormScreen({super.key, this.resource});

  @override
  State<AdminResourceFormScreen> createState() =>
      _AdminResourceFormScreenState();
}

class _AdminResourceFormScreenState extends State<AdminResourceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _imageCtrl;
  String _selectedType = ResourceType.lightCone;
  bool _isSaving = false;

  bool get _isEditing => widget.resource != null;

  @override
  void initState() {
    super.initState();
    final r = widget.resource;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _descCtrl = TextEditingController(text: r?.description ?? '');
    _stockCtrl = TextEditingController(text: r?.stock.toString() ?? '');
    _priceCtrl = TextEditingController(text: r?.price.toStringAsFixed(0) ?? '');
    _imageCtrl = TextEditingController(text: r?.image ?? '');
    _selectedType = r?.type ?? ResourceType.lightCone;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _stockCtrl.dispose();
    _priceCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final service = context.read<ResourceService>();
    final r = widget.resource;

    final resource = Resource(
      id: r?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      type: _selectedType,
      description: _descCtrl.text.trim(),
      stock: int.parse(_stockCtrl.text.trim()),
      price: double.parse(_priceCtrl.text.trim()),
      image: _imageCtrl.text.trim().isNotEmpty
          ? _imageCtrl.text.trim()
          : 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/400/300',
    );

    if (_isEditing) {
      await service.updateResource(resource);
    } else {
      await service.addResource(resource);
    }

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppTheme.successColor),
              const SizedBox(width: 8),
              Text(
                _isEditing
                    ? 'Resource updated successfully!'
                    : 'Resource added successfully!',
              ),
            ],
          ),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    ShaderMask(
                      shaderCallback: (b) =>
                          AppTheme.primaryGradient.createShader(b),
                      child: Text(
                        _isEditing ? 'EDIT RESOURCE' : 'ADD RESOURCE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image preview
                        if (_imageCtrl.text.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              _imageCtrl.text,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(),
                            ),
                          ),
                        if (_imageCtrl.text.isNotEmpty)
                          const SizedBox(height: 16),

                        // Name
                        CustomTextField(
                          label: 'Resource Name *',
                          hint: 'e.g. Void Ranger Light Cone',
                          controller: _nameCtrl,
                          prefixIcon: Icons.label_rounded,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Name is required';
                            }
                            if (v.trim().length < 3) {
                              return 'Name must be at least 3 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Type dropdown
                        const Text(
                          'TYPE *',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.cardBorder),
                          ),
                          child: DropdownButton<String>(
                            value: _selectedType,
                            isExpanded: true,
                            underline: const SizedBox(),
                            dropdownColor: AppTheme.cardBg,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 15,
                            ),
                            items: ResourceType.allTypes
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedType = v!),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Description
                        CustomTextField(
                          label: 'Description *',
                          hint: 'Describe this resource...',
                          controller: _descCtrl,
                          prefixIcon: Icons.description_rounded,
                          maxLines: 3,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Description is required';
                            }
                            if (v.trim().length < 10) {
                              return 'Description too short (min 10 chars)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Stock & Price row
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Stock *',
                                hint: '0',
                                controller: _stockCtrl,
                                prefixIcon: Icons.inventory_rounded,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final n = int.tryParse(v.trim());
                                  if (n == null || n < 0) {
                                    return 'Enter valid stock';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomTextField(
                                label: 'Price (Rp) *',
                                hint: '0',
                                controller: _priceCtrl,
                                prefixIcon: Icons.payments_rounded,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final n = double.tryParse(v.trim());
                                  if (n == null || n < 0) {
                                    return 'Enter valid price';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Image URL
                        CustomTextField(
                          label: 'Image URL (optional)',
                          hint: 'https://...',
                          controller: _imageCtrl,
                          prefixIcon: Icons.image_rounded,
                          keyboardType: TextInputType.url,
                          suffix: IconButton(
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: AppTheme.textSecondary,
                              size: 18,
                            ),
                            onPressed: () => setState(() {}),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Leave empty to auto-generate a placeholder image.',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 32),

                        GradientButton(
                          text: _isEditing ? 'UPDATE RESOURCE' : 'ADD RESOURCE',
                          isLoading: _isSaving,
                          onPressed: _handleSave,
                          icon: _isEditing
                              ? Icons.save_rounded
                              : Icons.add_circle_rounded,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('CANCEL'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
