import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';

List<Food> buildSeedFoods() {
  final now = DateTime(2026, 12, 24, 9, 0);
  return [
    Food(
      id: 'seed-1',
      title: 'Nasi Campur Rumahan',
      sellerName: 'Dapur Bu Rini',
      category: 'Makanan Berat',
      image:
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=900&q=80',
      isFree: true,
      distanceKm: 0.8,
      remainingPortion: 4,
      pickupDeadline: '20.00',
      description:
          'Nasi campur hangat sisa katering siang dengan ayam goreng, telur balado, tumis sayur, dan sambal. Dikemas bersih dalam kotak food-grade.',
      pickupAddress: 'Jl. Dharmawangsa No. 18, Gubeng, Surabaya',
      price: 0,
      latitude: -7.2625,
      longitude: 112.7575,
      createdAt: now,
    ),
    Food(
      id: 'seed-2',
      title: 'Paket Roti Sourdough & Croissant',
      sellerName: 'Bakery Pagi Sore',
      category: 'Roti & Kue',
      image:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=900&q=80',
      isFree: false,
      distanceKm: 1.4,
      remainingPortion: 6,
      pickupDeadline: '21.00',
      description:
          'Roti artisan panggang pagi hari yang masih empuk dan wangi. Berisi 1 sourdough mini dan 2 croissant butter.',
      pickupAddress: 'Jl. Raya Darmo No. 45, Wonokromo, Surabaya',
      price: 15000,
      latitude: -7.2698,
      longitude: 112.7412,
      createdAt: now.subtract(const Duration(minutes: 25)),
    ),
    Food(
      id: 'seed-3',
      title: 'Kotak Buah & Sayur Segar',
      sellerName: 'Pasar Organik Tenggilis',
      category: 'Buah & Sayur',
      image:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=900&q=80',
      isFree: true,
      distanceKm: 2.1,
      remainingPortion: 3,
      pickupDeadline: '19.30',
      description:
          'Campuran bayam, tomat, wortel, pisang, dan jeruk segar yang sedikit tidak seragam ukurannya namun sangat layak konsumsi.',
      pickupAddress: 'Jl. Tenggilis Mejoyo No. 9, Surabaya',
      price: 0,
      latitude: -7.3195,
      longitude: 112.7681,
      createdAt: now.subtract(const Duration(minutes: 50)),
    ),
    Food(
      id: 'seed-4',
      title: 'Es Kopi Susu & Teh Melati',
      sellerName: 'Kedai Sudut Kampus',
      category: 'Minuman',
      image:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=900&q=80',
      isFree: false,
      distanceKm: 1.1,
      remainingPortion: 5,
      pickupDeadline: '20.30',
      description:
          'Sisa batch minuman dingin botolan 250 ml yang belum pernah dibuka dan selalu disimpan dalam chiller.',
      pickupAddress: 'Jl. Airlangga No. 12, Gubeng, Surabaya',
      price: 8000,
      latitude: -7.2610,
      longitude: 112.7550,
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
    Food(
      id: 'seed-5',
      title: 'Soto Ayam Lamongan Hangat',
      sellerName: 'Warung Pak Slamet',
      category: 'Makanan Berat',
      image:
          'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=900&q=80',
      isFree: true,
      distanceKm: 1.9,
      remainingPortion: 3,
      pickupDeadline: '21.30',
      description:
          'Kuah soto bening kaya rempah lengkap dengan suwiran ayam, soun, kol, dan koya. Cocok untuk makan malam keluarga.',
      pickupAddress: 'Jl. Ngagel Jaya Selatan No. 32, Surabaya',
      price: 0,
      latitude: -7.2912,
      longitude: 112.7538,
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
  ];
}

List<AppNotification> buildSeedNotifications() {
  final now = DateTime(2026, 12, 24, 9, 15);
  return [
    AppNotification(
      id: 'notif-1',
      title: 'Makanan gratis di dekatmu!',
      body: 'Nasi Campur Rumahan dari Dapur Bu Rini (0,8 km) masih tersedia 4 porsi.',
      createdAt: now,
      isRead: false,
    ),
    AppNotification(
      id: 'notif-2',
      title: 'Selamat datang di BungkusLagi',
      body: 'Setiap bungkus yang kamu selamatkan membantu mencegah limbah makanan di Surabaya.',
      createdAt: now.subtract(const Duration(hours: 3)),
      isRead: true,
    ),
  ];
}
