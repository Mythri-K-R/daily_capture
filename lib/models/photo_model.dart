class Photo {
  final int? id; // Unique ID for the photo entry in the database
  final String date; // Date in 'YYYY-MM-DD' format
  final String path; // Local file path of the photo

  Photo({this.id, required this.date, required this.path});

  // Convert a Photo object into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'path': path,
    };
  }

  // Convert a Map into a Photo object.
  factory Photo.fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map['id'],
      date: map['date'],
      path: map['path'],
    );
  }

  @override
  String toString() {
    return 'Photo{id: $id, date: $date, path: $path}';
  }
}
