import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/services/service.dart';

abstract class Repository {
  Future<List<Chapter>> chapters();
}

class RepositoryImpl implements Repository {
  RepositoryImpl({
    required this.service,
  });
  final Service service;

  @override
  Future<List<Chapter>> chapters() => service.chapters();
}
