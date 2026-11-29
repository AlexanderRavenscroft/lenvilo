import 'package:admin/features/orders/order.dart';
import 'package:admin/features/orders/orders_repository.dart';
import 'package:admin/state/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';

final class OrdersCubit extends Cubit<CatalogState<List<Order>>> {
  final OrdersRepository _repository;

  OrdersCubit(this._repository) : super(const CatalogState.initial());

  Future<void> load() async {
    if (!state.canLoad) return;
    emit(const CatalogState.loading());
    try {
      final orders = await _repository.load();
      if (!isClosed) emit(CatalogState.ready(orders));
    } catch (error, stackTrace) {
      log.e('Could not load orders', error: error, stackTrace: stackTrace);
      if (!isClosed) emit(const CatalogState.loadFailed());
    }
  }

  Future<Order?> save(Order order, FulfillmentStatus status) async {
    final previous = state;
    final orders = previous.readyData;
    if (orders == null || status == order.fulfillmentStatus) return null;
    emit(CatalogState.saving(orders));
    try {
      final saved = await _repository.updateFulfillmentStatus(order, status);
      if (!isClosed) {
        emit(
          CatalogState.ready(
            List<Order>.unmodifiable([
              for (final existing in orders)
                existing.id == saved.id ? saved : existing,
            ]),
          ),
        );
      }
      return saved;
    } catch (error, stackTrace) {
      log.e(
        'Could not update fulfillment status',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
