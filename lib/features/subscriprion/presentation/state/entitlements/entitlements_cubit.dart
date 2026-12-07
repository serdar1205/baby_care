import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'entitlements_state.dart';

class EntitlementsCubit extends Cubit<EntitlementsState> {
  EntitlementsCubit() : super(EntitlementsInitial());
}
