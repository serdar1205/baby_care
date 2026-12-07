part of 'banner_cubit.dart';

enum LoadStatus { initial, loading, success, failure }

class BannerSlice extends Equatable {
  final LoadStatus status;
  final List<BannerModel> items;
  final String? error;

  const BannerSlice({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.error,
  });

  BannerSlice copyWith({
    LoadStatus? status,
    List<BannerModel>? items,
    String? error,
  }) {
    return BannerSlice(
      status: status ?? this.status,
      items: items ?? this.items,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, items, error];
}

class BannerState extends Equatable {
  final Map<String, BannerSlice> byType;

  const BannerState({this.byType = const {}});

  BannerSlice slice(String type) => byType[type] ?? const BannerSlice();

  BannerState copyWithType(String type, BannerSlice slice) {
    final next = Map<String, BannerSlice>.from(byType);
    next[type] = slice;
    return BannerState(byType: next);
  }

  @override
  List<Object?> get props => [byType];
}

// sealed class BannerState extends Equatable {
//   const BannerState();
//   @override
//   List<Object?> get props => [];
// }
//
// final class BannerInitial extends BannerState {
//   const BannerInitial();
// }
//
// final class BannerLoading extends BannerState {
//   const BannerLoading();
// }
//
// final class BannerLoaded extends BannerState {
//   final List<BannerModel> items;
//   const BannerLoaded(this.items);
//
//   @override
//   List<Object?> get props => [items];
// }
//
// final class BannerError extends BannerState {
//   final String message;
//   const BannerError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }
//
// final class BannerUnauthorized extends BannerState {
//   const BannerUnauthorized();
// }
