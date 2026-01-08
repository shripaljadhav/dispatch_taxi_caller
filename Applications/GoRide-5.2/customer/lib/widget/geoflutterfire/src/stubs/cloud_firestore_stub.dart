// Stub file for cloud_firestore types - replaced with MySQL backend
// These are minimal stubs to allow code to compile

class QueryDocumentSnapshot<T> {
  final String id;
  final T _data;
  QueryDocumentSnapshot({required this.id, required T data}) : _data = data;
  T data() => _data;
  bool get exists => true;
}

class DocumentSnapshot<T> {
  final String id;
  final T? _data;
  final bool exists;
  DocumentSnapshot({required this.id, T? data, this.exists = true}) : _data = data;
  T? data() => _data;
  
  // Allow conversion from QueryDocumentSnapshot
  factory DocumentSnapshot.fromQuery(QueryDocumentSnapshot<T> queryDoc) {
    return DocumentSnapshot<T>(id: queryDoc.id, data: queryDoc.data(), exists: true);
  }
}

class QuerySnapshot<T> {
  final List<QueryDocumentSnapshot<T>> docs;
  QuerySnapshot({required this.docs});
}

class DocumentReference<T> {
  final String id;
  DocumentReference({required this.id});
  Future<void> set(T data) async {}
  Future<void> delete() async {}
}

class CollectionReference<T> extends Query<T> {
  CollectionReference() : super();
  Future<DocumentReference<T>> add(T data) async {
    return DocumentReference<T>(id: '');
  }
}

class Query<T> {
  Query();
  Stream<QuerySnapshot<T>> snapshots() {
    return Stream.value(QuerySnapshot<T>(docs: []));
  }
  Query<T> orderBy(String field) => this;
  Query<T> startAt(List<dynamic> values) => this;
  Query<T> endAt(List<dynamic> values) => this;
  Query<T> where(String field, {dynamic isEqualTo}) => this;
  Query<T> limit(int limit) => this;
  Query<T> startAtDocument(DocumentSnapshot doc) => this;
  Query<T> endBeforeDocument(DocumentSnapshot doc) => this;
}

class DocumentChange {
  final String type;
  DocumentChange({required this.type});
}

class DocumentChangeType {
  static const String added = 'added';
  static const String modified = 'modified';
  static const String removed = 'removed';
}

class GeoPoint {
  final double latitude;
  final double longitude;
  GeoPoint(this.latitude, this.longitude);
}

