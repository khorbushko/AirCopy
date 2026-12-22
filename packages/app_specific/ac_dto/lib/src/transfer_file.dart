import 'package:equatable/equatable.dart';

/// A file on this device that the user picked for sending.
final class LocalFile extends Equatable {
  const LocalFile({required this.path, required this.name, required this.size});

  final String path;
  final String name;
  final int size;

  @override
  List<Object?> get props => [path, name, size];
}

/// A file described by the sender, not yet received.
final class OfferedFile extends Equatable {
  const OfferedFile({required this.name, required this.size});

  final String name;
  final int size;

  @override
  List<Object?> get props => [name, size];
}
