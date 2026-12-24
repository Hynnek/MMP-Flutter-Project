import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/location/location_bloc.dart';
import 'package:bungkus_lagi/location/location_event.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BagikanScreen extends StatefulWidget {
  const BagikanScreen({super.key});

  @override
  State<BagikanScreen> createState() => _BagikanScreenState();
}

class _BagikanScreenState extends State<BagikanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _sellerController = TextEditingController();
  final _portionController = TextEditingController(text: '3');
  final _priceController = TextEditingController(text: '0');
  final _addressController = TextEditingController(
    text: 'Surabaya, Jawa Timur',
  );
  final _descController = TextEditingController();
  final _imageController = TextEditingController();

  String _category = 'Makanan Berat';
  bool _isFree = true;
  TimeOfDay _deadline = const TimeOfDay(hour: 20, minute: 0);

  double _latitude = -7.2575;
  double _longitude = 112.7521;

  static const List<String> _shareCategories = [
    'Makanan Berat',
    'Roti & Kue',
    'Buah & Sayur',
    'Minuman',
  ];

  @override
  void initState() {
    super.initState();
    final locState = context.read<LocationBloc>().state;
    _latitude = locState.location.latitude;
    _longitude = locState.location.longitude;
    _addressController.text = locState.location.label;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sellerController.dispose();
    _portionController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _descController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour.$minute';
  }

  String _defaultImageForCategory(String category) {
    return switch (category) {
      'Roti & Kue' =>
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=900&q=80',
      'Buah & Sayur' =>
        'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=900&q=80',
      'Minuman' =>
        'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=900&q=80',
      _ =>
        'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=900&q=80',
    };
  }

  Future<void> _pickDeadline() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _deadline,
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  void _useCurrentLocation() {
    final locBloc = context.read<LocationBloc>();
    locBloc.add(const FetchCurrentLocation());
    final current = locBloc.state.location;
    setState(() {
      _latitude = current.latitude;
      _longitude = current.longitude;
      _addressController.text = current.label;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lokasi diperbarui ke ${current.label}'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final portions = int.tryParse(_portionController.text.trim()) ?? 1;
    final price = _isFree
        ? 0.0
        : (double.tryParse(_priceController.text.trim()) ?? 0.0);
    final imageUrl = _imageController.text.trim().isEmpty
        ? _defaultImageForCategory(_category)
        : _imageController.text.trim();

    final food = Food(
      id: 'food-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      sellerName: _sellerController.text.trim(),
      category: _category,
      image: imageUrl,
      isFree: _isFree,
      distanceKm: 0.2,
      remainingPortion: portions,
      pickupDeadline: _formatTime(_deadline),
      description: _descController.text.trim(),
      pickupAddress: _addressController.text.trim(),
      price: price,
      latitude: _latitude,
      longitude: _longitude,
      createdAt: DateTime.now(),
    );

    context.read<FoodBloc>().add(AddFood(food: food));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bagikan Makanan'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softGreenBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.volunteer_activism_rounded,
                      color: AppColors.primaryGreen,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Makanan berlebih yang masih layak konsumsi akan sangat berarti bagi tetangga sekitarmu.',
                        style: TextStyle(
                          color: AppColors.softGreenText,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _FieldLabel('Nama Makanan'),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Nasi Kotak Sisa Rapat',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama makanan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const _FieldLabel('Nama Dapur / Penjual'),
              TextFormField(
                controller: _sellerController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Dapur Bu Rini',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama dapur atau penjual wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const _FieldLabel('Kategori'),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: _shareCategories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('Jumlah Porsi'),
                        TextFormField(
                          controller: _portionController,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final parsed = int.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Minimal 1';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('Batas Ambil'),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickDeadline,
                          child: Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 18,
                                  color: AppColors.accentOrange,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatTime(_deadline),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: const Text(
                  'Bagikan Gratis',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: const Text(
                  'Nonaktifkan jika ingin memberi harga diskon',
                  style: TextStyle(fontSize: 12),
                ),
                value: _isFree,
                activeTrackColor: AppColors.primaryGreen,
                onChanged: (value) => setState(() => _isFree = value),
              ),
              if (!_isFree) ...[
                const _FieldLabel('Harga Hemat (Rp)'),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Contoh: 12000'),
                ),
                const SizedBox(height: 14),
              ],
              const _FieldLabel('Alamat Pengambilan'),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  hintText: 'Jl. Dharmawangsa No. 18, Surabaya',
                  suffixIcon: IconButton(
                    tooltip: 'Gunakan lokasi GPS saat ini',
                    icon: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.primaryGreen,
                    ),
                    onPressed: _useCurrentLocation,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat pengambilan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const _FieldLabel('Deskripsi Singkat'),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Ceritakan isi makanan, kondisi kemasan, atau alergen...',
                ),
              ),
              const SizedBox(height: 14),
              const _FieldLabel('URL Foto Makanan (Opsional)'),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(
                  hintText: 'Kosongkan untuk memakai foto default kategori',
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _submit,
                  icon: const Icon(Icons.publish_rounded),
                  label: const Text('Bagikan Sekarang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
