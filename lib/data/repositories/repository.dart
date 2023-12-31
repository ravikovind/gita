import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/data/services/service.dart';

abstract class Repository {
  Future<List<Chapter>> chapters();
  Future<Shloka> sholka(
    int ch,
    int sk,
  );
}

class RepositoryImpl implements Repository {
  RepositoryImpl({
    required this.service,
  });
  final Service service;

  @override
  Future<List<Chapter>> chapters() => service.chapters();

  @override
  Future<Shloka> sholka(
    int ch,
    int sk,
  ) =>
      service.sholka(
        ch,
        sk,
      );
}
