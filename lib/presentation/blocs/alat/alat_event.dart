import 'package:equatable/equatable.dart';
import '../../../../domain/models/alat.dart';abstract class AlatEvent extends Equatable {
  const AlatEvent();  @override
  List<Object?> get props => [];
}class LoadAlat extends AlatEvent {}class RefreshAlat extends AlatEvent {}class CreateAlat extends AlatEvent {
  final Alat alat;
  const CreateAlat(this.alat);
  @override
  List<Object?> get props => [alat];
}class UpdateAlat extends AlatEvent {
  final Alat alat;
  const UpdateAlat(this.alat);
  @override
  List<Object?> get props => [alat];
}class DeleteAlat extends AlatEvent {
  final String id;
  const DeleteAlat(this.id);
  @override
  List<Object?> get props => [id];
}
