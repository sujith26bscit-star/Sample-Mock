# Cloud Firestore Schema (`local_repairs`)

Mendora's `FirestoreLocalRepairService` reads local repair shop recommendations from the `local_repairs` collection ordered by `distanceKm`.

## Document Fields

```json
{
  "name": "BlueLine Mobile & Tech Lab",
  "categoryIds": ["mobile", "laptop"],
  "specialty": "Screen & battery swaps, USB-C ports, water damage",
  "address": "214 Market Street, Suite B",
  "neighborhood": "Downtown",
  "distanceKm": 0.9,
  "rating": 4.9,
  "reviewCount": 318,
  "phone": "+1 555 214 8810",
  "hours": "Open until 7:30 PM",
  "isOpenNow": true,
  "isVerified": true,
  "priceRange": "$$"
}
```
