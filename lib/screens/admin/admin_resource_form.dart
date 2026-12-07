import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/services.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

/// Add / edit product form (admin).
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
  String? _error;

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
    if (!ResourceType.allTypes.contains(_selectedType)) {
      _selectedType = ResourceType.lightCone;
    }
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

  /// Live preview from the form fields.
  Resource get _draft => Resource(
    id: widget.resource?.id ?? '',
    name: _nameCtrl.text.trim().isEmpty ? 'Product name' : _nameCtrl.text.trim(),
    type: _selectedType,
    description: _descCtrl.text.trim(),
    stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
    image: _imageCtrl.text.trim(),
    price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
  );

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    final service = context.read<ResourceService>();
    final resource = _draft.copyWith(name: _nameCtrl.text.trim());
    final err = _isEditing
        ? await service.updateResource(resource)
        : await service.addResource(resource);

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    showHsrSnack(
      context,
      _isEditing ? 'Product updated' : 'Product added',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: StarfieldBackground(
        animate: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
                child: Row(
                  children: [
                    HsrIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: PageTitle(
                        eyebrow: 'Depot',
                        title: _isEditing ? 'Edit Product' : 'New Product',
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Form(
                        key: _formKey,
                        onChanged: () => setState(() {}),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('PREVIEW', style: AppTheme.eyebrow),
                            const SizedBox(height: 10),
                            Center(
                              child: SizedBox(
                                width: width < 400 ? 170 : 190,
                                height: width < 400 ? 260 : 290,
                                child: ResourceCard(
                                  resource: _draft,
                                  onTap: () {},
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_error != null) ...[
                              NoticeBox(message: _error!),
                              const SizedBox(height: 16),
                            ],
                            HsrPanel(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CustomTextField(
                                    label: 'Product Name *',
                                    hint: 'e.g. Void Ranger Light Cone',
                                    controller: _nameCtrl,
                                    prefixIcon: Icons.label_rounded,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Name is required';
                                      }
                                      if (v.trim().length < 3) {
                                        return 'At least 3 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedType,
                                    isExpanded: true,
                                    dropdownColor: AppTheme.panelHi,
                                    decoration: InputDecoration(
                                      labelText: 'Type *',
                                      prefixIcon: Icon(
                                        resourceTypeIcon(_selectedType),
                                        size: 20,
                                      ),
                                    ),
                                    items: [
                                      for (final t in ResourceType.allTypes)
                                        DropdownMenuItem(
                                          value: t,
                                          child: Text(t),
                                        ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _selectedType = v!),
                                  ),
                                  const SizedBox(height: 14),
                                  CustomTextField(
                                    label: 'Description *',
                                    hint: 'Describe this item...',
                                    controller: _descCtrl,
                                    prefixIcon: Icons.notes_rounded,
                                    maxLines: 3,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Description is required';
                                      }
                                      if (v.trim().length < 10) {
                                        return 'At least 10 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: CustomTextField(
                                          label: 'Stock *',
                                          hint: '0',
                                          controller: _stockCtrl,
                                          prefixIcon: Icons.inventory_rounded,
                                          keyboardType: TextInputType.number,
                                          validator: (v) {
                                            final n = int.tryParse(
                                              v?.trim() ?? '',
                                            );
                                            if (n == null || n < 0) {
                                              return 'Number ≥ 0';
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
                                            final n = double.tryParse(
                                              v?.trim() ?? '',
                                            );
                                            if (n == null || n < 0) {
                                              return 'Number ≥ 0';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Auto rarity: ≥ Rp 250,000 = ★5, '
                                    '≥ Rp 50,000 = ★4, otherwise ★3.',
                                    style: AppTheme.caption,
                                  ),
                                  const SizedBox(height: 14),
                                  CustomTextField(
                                    label: 'Image URL (optional)',
                                    hint: 'https://...',
                                    controller: _imageCtrl,
                                    prefixIcon: Icons.image_rounded,
                                    keyboardType: TextInputType.url,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Leave empty to use the in-game icon for this type.',
                                    style: AppTheme.caption,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            GradientButton(
                              text: _isEditing ? 'SAVE CHANGES' : 'ADD PRODUCT',
                              isLoading: _isSaving,
                              style: HsrButtonStyle.gold,
                              onPressed: _handleSave,
                              icon: _isEditing
                                  ? Icons.save_rounded
                                  : Icons.add_rounded,
                            ),
                            const SizedBox(height: 12),
                            GradientButton(
                              text: 'CANCEL',
                              style: HsrButtonStyle.ghost,
                              icon: Icons.close_rounded,
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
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
