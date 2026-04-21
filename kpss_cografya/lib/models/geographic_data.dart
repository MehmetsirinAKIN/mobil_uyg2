class City {
  final int id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final int population;
  final int plateNumber;
  final String difficulty;

  City({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.population,
    required this.plateNumber,
    required this.difficulty,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      population: json['population'],
      plateNumber: json['plateNumber'],
      difficulty: json['difficulty'],
    );
  }
}

class Mountain {
  final int id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final int height;
  final String difficulty;
  final String description;

  Mountain({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.height,
    required this.difficulty,
    required this.description,
  });

  factory Mountain.fromJson(Map<String, dynamic> json) {
    return Mountain(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      height: json['height'],
      difficulty: json['difficulty'],
      description: json['description'],
    );
  }
}

class River {
  final int id;
  final String name;
  final String region;
  final int length;
  final String source;
  final String mouth;
  final String difficulty;
  final String description;

  River({
    required this.id,
    required this.name,
    required this.region,
    required this.length,
    required this.source,
    required this.mouth,
    required this.difficulty,
    required this.description,
  });

  factory River.fromJson(Map<String, dynamic> json) {
    return River(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      length: json['length'],
      source: json['source'],
      mouth: json['mouth'],
      difficulty: json['difficulty'],
      description: json['description'],
    );
  }
}

class Lake {
  final int id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final double area;
  final String type;
  final String difficulty;
  final String description;

  Lake({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.area,
    required this.type,
    required this.difficulty,
    required this.description,
  });

  factory Lake.fromJson(Map<String, dynamic> json) {
    return Lake(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      area: json['area'].toDouble(),
      type: json['type'],
      difficulty: json['difficulty'],
      description: json['description'],
    );
  }
}

class Plateau {
  final int id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final int elevation;
  final int area;
  final String difficulty;
  final String description;

  Plateau({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.elevation,
    required this.area,
    required this.difficulty,
    required this.description,
  });

  factory Plateau.fromJson(Map<String, dynamic> json) {
    return Plateau(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      elevation: json['elevation'],
      area: json['area'],
      difficulty: json['difficulty'],
      description: json['description'],
    );
  }
}

class Plain {
  final int id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
  final int area;
  final List<String> rivers;
  final String difficulty;
  final String description;

  Plain({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.area,
    required this.rivers,
    required this.difficulty,
    required this.description,
  });

  factory Plain.fromJson(Map<String, dynamic> json) {
    return Plain(
      id: json['id'],
      name: json['name'],
      region: json['region'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      area: json['area'],
      rivers: List<String>.from(json['rivers']),
      difficulty: json['difficulty'],
      description: json['description'],
    );
  }
}