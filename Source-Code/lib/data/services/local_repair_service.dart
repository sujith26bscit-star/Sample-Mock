import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/local_repair_shop.dart';

class LocalRepairsResponse {
  const LocalRepairsResponse({
    required this.shops,
    required this.isFromFirebase,
    this.statusNote,
  });

  final List<LocalRepairShop> shops;
  final bool isFromFirebase;
  final String? statusNote;
}

abstract class LocalRepairService {
  Future<LocalRepairsResponse> fetchLocalRepairs();
  Future<({LocalRepairShop shop, bool savedToFirebase})> submitLocalRepair(
    LocalRepairShop shop,
  );
}

/// Fetches local repair shop recommendations from Cloud Firestore's
/// `local_repairs` collection, falling back cleanly to curated local
/// recommendations when Firebase is not yet configured or unreachable.
class FirestoreLocalRepairService implements LocalRepairService {
  const FirestoreLocalRepairService({this.collectionName = 'local_repairs'});

  final String collectionName;

  @override
  Future<LocalRepairsResponse> fetchLocalRepairs() async {
    if (Firebase.apps.isEmpty) {
      return LocalRepairsResponse(
        shops: sampleShops,
        isFromFirebase: false,
        statusNote:
            'Firestore ready • Showing curated local shops until google-services.json is configured.',
      );
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .orderBy('distanceKm')
          .limit(30)
          .get();

      if (snapshot.docs.isEmpty) {
        return LocalRepairsResponse(
          shops: sampleShops,
          isFromFirebase: false,
          statusNote:
              'Connected to Firestore, but "$collectionName" is empty — showing curated local shops.',
        );
      }

      final shops = snapshot.docs
          .map((doc) => LocalRepairShop.fromMap(doc.id, doc.data()))
          .toList();

      return LocalRepairsResponse(
        shops: shops,
        isFromFirebase: true,
        statusNote: 'Live recommendations loaded from Cloud Firestore.',
      );
    } catch (_) {
      return LocalRepairsResponse(
        shops: sampleShops,
        isFromFirebase: false,
        statusNote:
            'Offline or unable to reach Firestore — showing curated local shops.',
      );
    }
  }

  @override
  Future<({LocalRepairShop shop, bool savedToFirebase})> submitLocalRepair(
    LocalRepairShop shop,
  ) async {
    if (Firebase.apps.isEmpty) {
      return (shop: shop, savedToFirebase: false);
    }

    try {
      final docRef = await FirebaseFirestore.instance
          .collection(collectionName)
          .add(shop.toMap());
      return (
        shop: LocalRepairShop.fromMap(docRef.id, shop.toMap()),
        savedToFirebase: true,
      );
    } catch (_) {
      return (shop: shop, savedToFirebase: false);
    }
  }

  static const List<LocalRepairShop> sampleShops = [
    LocalRepairShop(
      id: 'shop-bytefix',
      name: 'BlueLine Mobile & Tech Lab',
      categoryIds: ['mobile', 'laptop'],
      specialty: 'Screen & battery swaps, USB-C ports, water damage',
      address: '214 Market Street, Suite B',
      neighborhood: 'Downtown',
      distanceKm: 0.9,
      rating: 4.9,
      reviewCount: 318,
      phone: '+1 555 214 8810',
      hours: 'Open until 7:30 PM',
      isOpenNow: true,
      priceRange: '\$\$',
      latitude: 37.7795,
      longitude: -122.4120,
    ),
    LocalRepairShop(
      id: 'shop-precision-pc',
      name: 'Precision Laptop Studio',
      categoryIds: ['laptop', 'electrical'],
      specialty: 'Thermal repasting, SSD/RAM upgrades, motherboard repair',
      address: '88 Oakridge Avenue',
      neighborhood: 'Midtown',
      distanceKm: 1.6,
      rating: 4.8,
      reviewCount: 204,
      phone: '+1 555 309 4412',
      hours: 'Open until 6:30 PM',
      isOpenNow: true,
      priceRange: '\$\$',
      latitude: 37.7688,
      longitude: -122.4325,
    ),
    LocalRepairShop(
      id: 'shop-apex-auto',
      name: 'Apex Roadside & Auto Care',
      categoryIds: ['vehicle', 'electrical'],
      specialty: '12V batteries, alternators, brakes & diagnostics',
      address: '450 West Harbor Road',
      neighborhood: 'Harborview',
      distanceKm: 2.3,
      rating: 4.7,
      reviewCount: 412,
      phone: '+1 555 882 1904',
      hours: 'Open until 8:00 PM',
      isOpenNow: true,
      priceRange: '\$\$',
      latitude: 37.7595,
      longitude: -122.3932,
    ),
    LocalRepairShop(
      id: 'shop-rapid-plumb',
      name: 'Harbor Rapid Plumbing Co.',
      categoryIds: ['plumbing'],
      specialty: 'Emergency leak repair, water heaters & drain clearing',
      address: '719 Cedar Lane',
      neighborhood: 'Northside',
      distanceKm: 2.8,
      rating: 4.8,
      reviewCount: 186,
      phone: '+1 555 643 2219',
      hours: '24/7 Emergency Service',
      isOpenNow: true,
      priceRange: '\$\$',
      latitude: 37.7962,
      longitude: -122.4112,
    ),
    LocalRepairShop(
      id: 'shop-brightwire',
      name: 'BrightWire Electrical Pros',
      categoryIds: ['electrical', 'hvac'],
      specialty: 'Breaker panels, GFCI outlets, lighting & thermostats',
      address: '1325 Pinecrest Blvd',
      neighborhood: 'Eastside',
      distanceKm: 3.4,
      rating: 4.9,
      reviewCount: 274,
      phone: '+1 555 771 5082',
      hours: 'Opens tomorrow at 8:00 AM',
      isOpenNow: false,
      priceRange: '\$\$\$',
      latitude: 37.7782,
      longitude: -122.3812,
    ),
    LocalRepairShop(
      id: 'shop-cellcraft',
      name: 'CellCraft Express Repair',
      categoryIds: ['mobile'],
      specialty: 'Same-hour display replacement & audio cleaning',
      address: '590 Summit Plaza',
      neighborhood: 'Westgate',
      distanceKm: 4.1,
      rating: 4.6,
      reviewCount: 149,
      phone: '+1 555 418 7320',
      hours: 'Open until 9:00 PM',
      isOpenNow: true,
      priceRange: '\$',
      latitude: 37.7618,
      longitude: -122.4638,
    ),
  ];
}
