/// Verified real Unsplash photography & motorcycle fleet catalog for TransitFlow SL.
/// Real Black rider portraits and commercial commuter motorcycle photography.
class BikeTypeSpec {
  final String id;
  final String typeName;
  final String make;
  final String model;
  final String engineSpec;
  final String seatCapacity;
  final String typicalColor;
  final String description;
  final String imageUrl;

  const BikeTypeSpec({
    required this.id,
    required this.typeName,
    required this.make,
    required this.model,
    required this.engineSpec,
    required this.seatCapacity,
    required this.typicalColor,
    required this.description,
    required this.imageUrl,
  });

  factory BikeTypeSpec.fromJson(Map<String, dynamic> json) {
    return BikeTypeSpec(
      id: json['slug'] as String? ?? json['id'] as String? ?? 'standard',
      typeName: json['type_name'] as String? ?? 'Standard Commuter',
      make: json['make'] as String? ?? 'Bajaj',
      model: json['model'] as String? ?? 'Bajaj Boxer 150',
      engineSpec: json['engine_spec'] as String? ?? '150cc',
      seatCapacity: json['seat_capacity'] as String? ?? 'Rider + 1 Passenger',
      typicalColor: json['typical_color'] as String? ?? 'Red',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ??
          'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80',
    );
  }
}

class BikeFleetSpec {
  final String code;
  final String make;
  final String model;
  final String bikeType;
  final String color;
  final int year;
  final String engineSpec;
  final String seatCapacity;
  final String inspectionStatus;
  final String zoneName;
  final String imageUrl;
  final String description;

  const BikeFleetSpec({
    required this.code,
    required this.make,
    required this.model,
    required this.bikeType,
    required this.color,
    required this.year,
    required this.engineSpec,
    required this.seatCapacity,
    required this.inspectionStatus,
    required this.zoneName,
    required this.imageUrl,
    required this.description,
  });
}

class BikeCatalog {
  // Real Unsplash Rider & Street Operations Hero Images
  static const String heroRiderStreet =
      'https://images.unsplash.com/photo-1757697589382-f8ce560b21b6?auto=format&fit=crop&w=1000&q=80';
  static const String heroRiderHelmet =
      'https://images.unsplash.com/photo-1568791385231-da274942d1a5?auto=format&fit=crop&w=1000&q=80';
  static const String heroCommuterCity =
      'https://images.unsplash.com/photo-1617347454431-f49d7ff5c3b1?auto=format&fit=crop&w=1000&q=80';
  static const String heroStationTraffic =
      'https://images.unsplash.com/photo-1757049548894-4758a0251f27?auto=format&fit=crop&w=1000&q=80';

  // Verified Unsplash Portraits of Black Riders & Union Members
  static const List<Map<String, String>> riderPortraitPresets = [
    {
      'label': 'Alhaji',
      'url':
          'https://images.unsplash.com/photo-1506277886164-e25aa3f4ef7f?w=400&h=400&fit=crop&crop=faces&q=80',
    },
    {
      'label': 'Siddiq',
      'url':
          'https://images.unsplash.com/photo-1531384441138-2736e62e0919?w=400&h=400&fit=crop&crop=faces&q=80',
    },
    {
      'label': 'Ibrahim',
      'url':
          'https://images.unsplash.com/photo-1522529599102-193c0d76b5b6?w=400&h=400&fit=crop&crop=faces&q=80',
    },
    {
      'label': 'Osman',
      'url':
          'https://images.unsplash.com/photo-1566492031773-4f4e44671857?w=400&h=400&fit=crop&crop=faces&q=80',
    },
    {
      'label': 'Mariama',
      'url':
          'https://images.unsplash.com/photo-1507152832244-10d45c7eda57?w=400&h=400&fit=crop&crop=faces&q=80',
    },
    {
      'label': 'Aminata',
      'url':
          'https://images.unsplash.com/photo-1523824921871-d6f1a15151f1?w=400&h=400&fit=crop&crop=faces&q=80',
    },
  ];

  // Commercial Motorcycle Types & Real Images (6 core categories)
  static const List<BikeTypeSpec> bikeTypes = [
    BikeTypeSpec(
      id: 'standard-commuter',
      typeName: 'Standard Commuter',
      make: 'Bajaj',
      model: 'Bajaj Boxer 150',
      engineSpec: '144.8cc • 4-Speed',
      seatCapacity: 'Rider + 1 Passenger',
      typicalColor: 'Red',
      description:
          'Heavy-duty commuter frame built for Freetown hills, rough feeder roads, and daily passenger runs.',
      imageUrl:
          'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=1000&q=80',
    ),
    BikeTypeSpec(
      id: 'heavy-duty-taxi',
      typeName: 'Heavy-Duty Taxi',
      make: 'TVS',
      model: 'TVS Star HLX',
      engineSpec: '124.5cc • Dual Shock',
      seatCapacity: 'Rider + 1 Passenger',
      typicalColor: 'Blue',
      description:
          'Reinforced suspension and extended padded saddle suited for high-frequency central terminal routes.',
      imageUrl:
          'https://images.unsplash.com/photo-1594333039869-a430070803d8?auto=format&fit=crop&w=1000&q=80',
    ),
    BikeTypeSpec(
      id: 'urban-street',
      typeName: 'Urban Street',
      make: 'TVS',
      model: 'TVS Star',
      engineSpec: '109.7cc • Fuel Saver',
      seatCapacity: 'Rider + 1 Passenger',
      typicalColor: 'Black',
      description:
          'Lightweight nimble commuter designed for congested downtown corridors and low fuel consumption.',
      imageUrl:
          'https://images.unsplash.com/photo-1723507297977-423316adff87?auto=format&fit=crop&w=1000&q=80',
    ),
    BikeTypeSpec(
      id: 'utility-cargo',
      typeName: 'Utility & Cargo',
      make: 'Haojue',
      model: 'Haojue 125',
      engineSpec: '124cc • Rear Rack',
      seatCapacity: 'Rider + Cargo / 1 Pax',
      typicalColor: 'Silver',
      description:
          'Balanced chassis with durable rear carrier mount for market goods and cross-station transit.',
      imageUrl:
          'https://images.unsplash.com/photo-1588627541420-fce3f661b779?auto=format&fit=crop&w=1000&q=80',
    ),
    BikeTypeSpec(
      id: 'light-step-through',
      typeName: 'Light Step-Through',
      make: 'TVS',
      model: 'TVS XL 100',
      engineSpec: '99.7cc • Automatic',
      seatCapacity: 'Rider + Parcel Deck',
      typicalColor: 'Black',
      description:
          'Easy step-through utility moped ideal for short urban hops, dual-helmet passenger trips, and parcel delivery.',
      imageUrl:
          'https://images.unsplash.com/photo-1568791385231-da274942d1a5?auto=format&fit=crop&w=1000&q=80',
    ),
    BikeTypeSpec(
      id: 'long-range-touring',
      typeName: 'Long-Range Touring',
      make: 'Honda',
      model: 'Honda Ace 125',
      engineSpec: '125cc • Long Wheelbase',
      seatCapacity: 'Rider + 1 Passenger',
      typicalColor: 'Red',
      description:
          'Smooth highway stability for Lumley-to-Wellington and outer Western Area corridors.',
      imageUrl:
          'https://images.unsplash.com/photo-1653064098555-ae5a6e81ec05?auto=format&fit=crop&w=1000&q=80',
    ),
  ];

  // 84 Varied Fleet Entries & Specs across makes, models, colors, engines, and inspection statuses
  static final List<BikeFleetSpec> fleetSpecs = _buildFleetSpecs();

  static List<BikeFleetSpec> _buildFleetSpecs() {
    const modelTemplates = [
      (
        make: 'Bajaj',
        model: 'Bajaj Boxer 150',
        type: 'Standard Commuter',
        engines: ['144.8cc • 4-Speed', '144.8cc • Heavy Duty', '150cc • Reinforced Frame'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Hill-climb torque and durable twin-spring rear suspension built for daily Freetown routes.',
      ),
      (
        make: 'Bajaj',
        model: 'Bajaj Boxer BM 125',
        type: 'Standard Commuter',
        engines: ['124.5cc • 4-Speed', '124.5cc • Eco Drive'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1653064098555-ae5a6e81ec05?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1710071334256-5c0bc0575b35?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Fuel-efficient 125cc commuter tuned for steady terminal-to-terminal passenger dispatch.',
      ),
      (
        make: 'TVS',
        model: 'TVS Star HLX',
        type: 'Heavy-Duty Taxi',
        engines: ['124.5cc • Dual Shock', '125cc • EcoThrust', '147cc • Taxi Spec'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1594333039869-a430070803d8?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Extended padded saddle and reinforced shock absorbers engineered for high-frequency taxi service.',
      ),
      (
        make: 'TVS',
        model: 'TVS Star',
        type: 'Urban Street',
        engines: ['109.7cc • Fuel Saver', '110cc • City Gear'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1723507297977-423316adff87?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1491132810535-af0f774b5974?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Agile urban commuter offering low fuel burn across dense downtown traffic corridors.',
      ),
      (
        make: 'Haojue',
        model: 'Haojue 125',
        type: 'Utility & Cargo',
        engines: ['124cc • Rear Rack', '125cc • Carrier Spec'],
        seat: 'Rider + Cargo / 1 Pax',
        images: [
          'https://images.unsplash.com/photo-1588627541420-fce3f661b779?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1594333039869-a430070803d8?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Reinforced rear rack and wide steel mudguards built for market cargo and passenger runs.',
      ),
      (
        make: 'TVS',
        model: 'TVS XL 100',
        type: 'Light Step-Through',
        engines: ['99.7cc • Automatic', '99.7cc • Heavy Duty'],
        seat: 'Rider + Parcel Deck',
        images: [
          'https://images.unsplash.com/photo-1568791385231-da274942d1a5?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1617347454431-f49d7ff5c3b1?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Step-through commercial utility frame with dual-helmet readiness and express parcel deck.',
      ),
      (
        make: 'Honda',
        model: 'Honda Ace 125',
        type: 'Long-Range Touring',
        engines: ['125cc • Long Wheelbase', '125cc • 5-Speed'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1653064098555-ae5a6e81ec05?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1757697589382-f8ce560b21b6?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Balanced long-wheelbase stability built for Lumley-to-Wellington and outer Western Area corridors.',
      ),
      (
        make: 'Honda',
        model: 'Honda CB125F',
        type: 'Urban Street',
        engines: ['124.7cc • 5-Speed', '124.7cc • PGM-FI'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1723507297977-423316adff87?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Modern fuel-injected street commuter with crisp handling and bright LED road lighting.',
      ),
      (
        make: 'Daylong',
        model: 'Daylong 150',
        type: 'Heavy-Duty Taxi',
        engines: ['149cc • 5-Speed', '149cc • Twin Shock'],
        seat: 'Rider + 1 Passenger',
        images: [
          'https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1588627541420-fce3f661b779?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'High-displacement commuter taxi suited for steep hillside feeder corridors across Western Area.',
      ),
      (
        make: 'Lifan',
        model: 'Lifan CG125',
        type: 'Utility & Cargo',
        engines: ['124cc • Pushrod', '125cc • Cargo Carrier'],
        seat: 'Rider + Cargo / 1 Pax',
        images: [
          'https://images.unsplash.com/photo-1617347454431-f49d7ff5c3b1?auto=format&fit=crop&w=1000&q=80',
          'https://images.unsplash.com/photo-1568791385231-da274942d1a5?auto=format&fit=crop&w=1000&q=80',
        ],
        desc: 'Simple, serviceable overhead-valve engine built for heavy daily station operations.',
      ),
    ];

    const colors = ['Red', 'Teal', 'Blue', 'Black', 'Silver', 'Yellow', 'White', 'Maroon'];
    const statuses = ['PASSED', 'PASSED', 'PASSED', 'PENDING', 'PASSED', 'FLAGGED'];
    const zones = [
      'Lumley Junction',
      'Wellington Station',
      'Kissy Road Station',
      'Aberdeen Station',
      'Congo Cross',
      'Central Station',
    ];
    const years = [2021, 2022, 2023, 2024, 2025];

    final list = <BikeFleetSpec>[];
    for (int i = 0; i < 84; i++) {
      final tpl = modelTemplates[i % modelTemplates.length];
      final color = colors[(i * 3 + (i ~/ modelTemplates.length)) % colors.length];
      final status = statuses[i % statuses.length];
      final zone = zones[(i + 2) % zones.length];
      final year = years[i % years.length];
      final engine = tpl.engines[i % tpl.engines.length];
      final img = tpl.images[i % tpl.images.length];
      final code = 'TF-${(101 + i).toString().padLeft(3, '0')}';

      list.add(
        BikeFleetSpec(
          code: code,
          make: tpl.make,
          model: tpl.model,
          bikeType: tpl.type,
          color: color,
          year: year,
          engineSpec: engine,
          seatCapacity: tpl.seat,
          inspectionStatus: status,
          zoneName: zone,
          imageUrl: img,
          description: tpl.desc,
        ),
      );
    }
    return List<BikeFleetSpec>.unmodifiable(list);
  }

  static List<BikeTypeSpec> _remoteBikeTypes = [];

  static List<BikeTypeSpec> get activeBikeTypes =>
      _remoteBikeTypes.isNotEmpty ? _remoteBikeTypes : bikeTypes;

  static void setRemoteBikeTypes(List<BikeTypeSpec> specs) {
    if (specs.isNotEmpty) {
      _remoteBikeTypes = List<BikeTypeSpec>.unmodifiable(specs);
    }
  }

  static BikeTypeSpec resolveSpecForBike(String make, String model) {
    final lowerModel = model.toLowerCase();
    final lowerMake = make.toLowerCase();
    final catalog = activeBikeTypes;
    for (final spec in catalog) {
      if (lowerModel.contains(spec.model.toLowerCase()) ||
          spec.model.toLowerCase().contains(lowerModel)) {
        return spec;
      }
    }
    for (final spec in catalog) {
      if (lowerMake == spec.make.toLowerCase()) {
        return spec;
      }
    }
    return catalog.first;
  }

  static String resolveBikeImage(String make, String model, [String? explicitUrl]) {
    if (explicitUrl != null && explicitUrl.trim().isNotEmpty) {
      return explicitUrl;
    }
    return resolveSpecForBike(make, model).imageUrl;
  }
}
