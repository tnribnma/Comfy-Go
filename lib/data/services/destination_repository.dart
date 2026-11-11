import 'package:flutter/material.dart';
import '../models/destination.dart';

class DestinationRepository {
  const DestinationRepository();

  static const List<String> categories = [
    'All',
    'Beach',
    'Mountain',
    'City',
    'Culture',
    'Nature',
    'Adventure',
  ];

  List<Destination> all() => _catalog;

  Destination? byId(String id) {
    for (final destination in _catalog) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  List<Destination> featured() => _catalog.take(5).toList();

  List<Destination> search({String query = '', String category = 'All'}) {
    final normalized = query.trim().toLowerCase();

    return _catalog.where((destination) {
      final matchesCategory =
          category == 'All' || destination.category == category;
      if (!matchesCategory) return false;
      if (normalized.isEmpty) return true;

      final haystack = [
        destination.name,
        destination.country,
        destination.region,
        destination.category,
        destination.summary,
        ...destination.tags,
      ].join(' ').toLowerCase();

      return haystack.contains(normalized);
    }).toList();
  }

  static const List<Destination> _catalog = [
    Destination(
      id: 'bali',
      name: 'Bali',
      country: 'Indonesia',
      region: 'Southeast Asia',
      category: 'Beach',
      summary: 'Rice terraces, temple mornings and surf at golden hour.',
      description:
          'Bali pairs laid-back beach towns with a lush interior of rice '
          'terraces and temples. Days move slowly here — sunrise hikes, long '
          'lunches in Ubud, and sunsets in Uluwatu. It is as good for a quiet '
          'reset as it is for a first solo trip.',
      highlights: [
        'Tegallalang rice terraces at sunrise',
        'Uluwatu temple and cliffside sunset',
        'Snorkeling around Nusa Penida',
        'A slow day of cafés in Canggu',
      ],
      tags: ['Island', 'Surfing', 'Temples', 'Slow travel'],
      rating: 4.8,
      reviews: 1284,
      bestSeason: 'April – October',
      priceLevel: 1,
      gradientIndex: 0,
      icon: Icons.beach_access_outlined,
    ),
    Destination(
      id: 'kyoto',
      name: 'Kyoto',
      country: 'Japan',
      region: 'East Asia',
      category: 'Culture',
      summary: 'Quiet gardens, wooden lanes and centuries of craft.',
      description:
          'Kyoto rewards early risers. Walk the stone lanes before the crowds, '
          'wander between moss gardens and small workshops, then end the day '
          'with a bowl of tea over the hills in Uji. Every season has its own '
          'character, from cherry blossom to deep autumn red.',
      highlights: [
        'Fushimi Inari shrine walk',
        'Arashiyama bamboo grove at dawn',
        'Tea ceremony in Uji',
        'Nishiki market food crawl',
      ],
      tags: ['Temples', 'Food', 'Gardens', 'History'],
      rating: 4.7,
      reviews: 2143,
      bestSeason: 'March – May, October – November',
      priceLevel: 2,
      gradientIndex: 4,
      icon: Icons.temple_buddhist_outlined,
    ),
    Destination(
      id: 'santorini',
      name: 'Santorini',
      country: 'Greece',
      region: 'Mediterranean',
      category: 'Beach',
      summary: 'Whitewashed villages perched above a deep blue caldera.',
      description:
          'Santorini is at its best away from the postcard crowd: a swim at '
          'Vlychada, a slow lunch in Pyrgos, and a sunset walk along the '
          'caldera edge. Boat trips leave Oia throughout the day for the '
          'volcanic hot springs.',
      highlights: [
        'Sunset in Oia',
        'Caldera boat trip and hot springs',
        'Wine tasting in Pyrgos',
        'Swim at Vlychada beach',
      ],
      tags: ['Island', 'Sunsets', 'Wine', 'Sailing'],
      rating: 4.6,
      reviews: 1897,
      bestSeason: 'May – June, September',
      priceLevel: 3,
      gradientIndex: 2,
      icon: Icons.sailing_outlined,
    ),
    Destination(
      id: 'interlaken',
      name: 'Interlaken',
      country: 'Switzerland',
      region: 'Central Europe',
      category: 'Mountain',
      summary: 'Two lakes, alpine trains and hikes above the clouds.',
      description:
          'Interlaken is a basecamp for the Bernese Oberland. Ride the train '
          'to Lauterbrunnen, hike to a viewpoint above the valley, or take '
          'the cable car up to Jungfraujoch. Trails are well marked, and lake '
          'swims in summer are wonderfully cold and clear.',
      highlights: [
        'Lauterbrunnen valley waterfalls',
        'Train to Jungfraujoch',
        'Hike the Harder Kulm ridge',
        'Lake Brienz by kayak',
      ],
      tags: ['Alps', 'Hiking', 'Trains', 'Lakes'],
      rating: 4.9,
      reviews: 964,
      bestSeason: 'June – September',
      priceLevel: 3,
      gradientIndex: 5,
      icon: Icons.landscape_outlined,
    ),
    Destination(
      id: 'lisbon',
      name: 'Lisbon',
      country: 'Portugal',
      region: 'Southern Europe',
      category: 'City',
      summary: 'Tiled facades, hilltop views and custard tarts.',
      description:
          'Lisbon is a city best explored on foot and by tram. Climb to the '
          'miradouros for evening views, listen to fado in Alfama, and take a '
          'day trip to Sintra when the city feels too busy. Seafood and coffee '
          'are consistently excellent.',
      highlights: [
        'Tram 28 through Alfama',
        'Sunset at Miradouro da Graça',
        'Day trip to Sintra',
        'Pastéis de Belém',
      ],
      tags: ['Food', 'Architecture', 'Trams', 'Nightlife'],
      rating: 4.5,
      reviews: 1523,
      bestSeason: 'April – October',
      priceLevel: 2,
      gradientIndex: 6,
      icon: Icons.location_city_outlined,
    ),
    Destination(
      id: 'marrakech',
      name: 'Marrakech',
      country: 'Morocco',
      region: 'North Africa',
      category: 'Culture',
      summary: 'Spice markets, riad courtyards and warm desert evenings.',
      description:
          'Marrakech is a feast for the senses inside the medina, and calm '
          'the moment you step into a riad courtyard. Spend mornings in the '
          'souks, afternoons in the Majorelle garden, and evenings on a '
          'rooftop listening to the call to prayer.',
      highlights: [
        'Jemaa el-Fnaa at dusk',
        'Le Jardin Majorelle',
        'Souk shopping in the medina',
        'Agafay desert dinner',
      ],
      tags: ['Markets', 'Food', 'Desert', 'Architecture'],
      rating: 4.4,
      reviews: 834,
      bestSeason: 'March – May, September – November',
      priceLevel: 1,
      gradientIndex: 7,
      icon: Icons.mosque_outlined,
    ),
    Destination(
      id: 'queenstown',
      name: 'Queenstown',
      country: 'New Zealand',
      region: 'Oceania',
      category: 'Adventure',
      summary: 'Lake views, mountain trails and the home of the bungy.',
      description:
          'Queenstown packs an absurd amount of outdoors into a small town. '
          'Hike the Ben Lomond track, take the gondola up for sunset, or '
          'spend a day wine tasting in Gibbston Valley. In winter, the '
          'ski fields are minutes from town.',
      highlights: [
        'Ben Lomond track hike',
        'Skyline gondola at sunset',
        'Milford Sound day trip',
        'Gibbston Valley wineries',
      ],
      tags: ['Hiking', 'Skiing', 'Lakes', 'Wine'],
      rating: 4.8,
      reviews: 742,
      bestSeason: 'December – February, June – August',
      priceLevel: 3,
      gradientIndex: 3,
      icon: Icons.paragliding_outlined,
    ),
    Destination(
      id: 'cape-town',
      name: 'Cape Town',
      country: 'South Africa',
      region: 'Southern Africa',
      category: 'Nature',
      summary: 'A mountain in the city, penguins and long ocean drives.',
      description:
          'Cape Town is framed by Table Mountain and the Atlantic. Hike '
          'Lion\'s Head for sunrise, drive Chapman\'s Peak at golden hour, and '
          'spend a day in the Winelands. The food scene is diverse and '
          'genuinely affordable.',
      highlights: [
        'Table Mountain cableway',
        'Chapman\'s Peak drive',
        'Boulders Beach penguins',
        'Stellenbosch wine tasting',
      ],
      tags: ['Hiking', 'Ocean', 'Wine', 'Wildlife'],
      rating: 4.7,
      reviews: 1105,
      bestSeason: 'November – March',
      priceLevel: 2,
      gradientIndex: 0,
      icon: Icons.terrain_outlined,
    ),
    Destination(
      id: 'reykjavik',
      name: 'Reykjavík',
      country: 'Iceland',
      region: 'Northern Europe',
      category: 'Nature',
      summary: 'Northern lights, hot springs and dramatic coastal roads.',
      description:
          'Reykjavík makes a comfortable base for Iceland\'s south coast. '
          'Chase waterfalls along the Ring Road, soak in a geothermal pool, '
          'and keep evenings free for aurora hunting in winter. Summer brings '
          'nearly endless daylight.',
      highlights: [
        'Golden Circle drive',
        'Blue Lagoon at sunset',
        'Northern lights tour',
        'Snorkeling Silfra fissure',
      ],
      tags: ['Northern lights', 'Waterfalls', 'Hot springs', 'Road trip'],
      rating: 4.6,
      reviews: 688,
      bestSeason: 'September – March',
      priceLevel: 3,
      gradientIndex: 2,
      icon: Icons.water_outlined,
    ),
    Destination(
      id: 'hanoi',
      name: 'Hanoi',
      country: 'Vietnam',
      region: 'Southeast Asia',
      category: 'City',
      summary: 'Old Quarter alleys, egg coffee and street-side pho.',
      description:
          'Hanoi is loud, warm and endlessly walkable once you learn to cross '
          'the road. Start the day with pho, wander the Old Quarter, and end '
          'at Hoan Kiem lake with an egg coffee. Ha Long Bay is an easy '
          'overnight escape.',
      highlights: [
        'Old Quarter street food walk',
        'Egg coffee by Hoan Kiem lake',
        'Temple of Literature',
        'Overnight trip to Ha Long Bay',
      ],
      tags: ['Street food', 'History', 'Coffee', 'Markets'],
      rating: 4.5,
      reviews: 1376,
      bestSeason: 'October – April',
      priceLevel: 1,
      gradientIndex: 6,
      icon: Icons.ramen_dining_outlined,
    ),
    Destination(
      id: 'banff',
      name: 'Banff',
      country: 'Canada',
      region: 'North America',
      category: 'Mountain',
      summary: 'Turquoise lakes and pine forests in the Canadian Rockies.',
      description:
          'Banff is a national park town surrounded by postcard scenery. '
          'Canoe on Lake Louise early before the crowds, hike the Plain of '
          'Six Glaciers, and drive the Icefields Parkway if you have time. '
          'Wildlife sightings are common at dawn and dusk.',
      highlights: [
        'Canoe on Lake Louise',
        'Plain of Six Glaciers hike',
        'Icefields Parkway drive',
        'Banff Upper Hot Springs',
      ],
      tags: ['Lakes', 'Hiking', 'Wildlife', 'Road trip'],
      rating: 4.8,
      reviews: 921,
      bestSeason: 'June – September',
      priceLevel: 2,
      gradientIndex: 5,
      icon: Icons.forest_outlined,
    ),
    Destination(
      id: 'maldives',
      name: 'Maldives',
      country: 'Maldives',
      region: 'Indian Ocean',
      category: 'Beach',
      summary: 'Overwater villas, coral reefs and nothing else to do.',
      description:
          'The Maldives is a place to do very little, beautifully. Snorkel '
          'straight off the deck, take a dhoni to a sandbank for lunch, and '
          'watch the reef come alive at dusk. Local islands offer a much '
          'more affordable way to experience the atolls.',
      highlights: [
        'Snorkeling the house reef',
        'Sandbank picnic',
        'Sunset dolphin cruise',
        'Local island stay in Maafushi',
      ],
      tags: ['Island', 'Diving', 'Relaxation', 'Snorkeling'],
      rating: 4.9,
      reviews: 1452,
      bestSeason: 'November – April',
      priceLevel: 3,
      gradientIndex: 3,
      icon: Icons.scuba_diving_outlined,
    ),
  ];
}
