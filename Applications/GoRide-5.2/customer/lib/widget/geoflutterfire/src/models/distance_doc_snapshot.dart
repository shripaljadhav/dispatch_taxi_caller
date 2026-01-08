// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed - using MySQL backend
import '../stubs/cloud_firestore_stub.dart' as firestore;

class DistanceDocSnapshot<T> {
  final firestore.DocumentSnapshot<T> documentSnapshot;
  final double kmDistance;

  DistanceDocSnapshot({
    required this.documentSnapshot,
    required this.kmDistance,
  });
}
