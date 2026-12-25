import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/period_store.dart';

class LocalStores {
  const LocalStores({required this.documents, required this.periods});

  final DocumentStore documents;
  final PeriodStore periods;
}
