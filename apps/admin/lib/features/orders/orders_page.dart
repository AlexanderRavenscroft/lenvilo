import 'package:admin/features/orders/order.dart';
import 'package:admin/features/orders/orders_cubit.dart';
import 'package:admin/features/orders/orders_repository.dart';
import 'package:admin/features/orders/widgets/order_editor.dart';
import 'package:admin/features/orders/widgets/order_list.dart';
import 'package:admin/widgets/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => OrdersCubit(context.read<OrdersRepository>())..load(),
    child: const _OrdersView(),
  );
}

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  ({Order? order})? _selection;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<OrdersCubit>();
    final state = cubit.state;
    final orders = state.data;
    if (orders == null) {
      return CatalogLoading(
        errorLabel: 'Could not load orders.',
        onRetry: state.hasLoadFailed ? cubit.load : null,
      );
    }

    return CatalogPage(
      title: 'Orders',
      emptyEditorLabel: 'Select an order to view its details.',
      builder: (isWide) {
        final selected = _selection == null && isWide
            ? orders.firstOrNull
            : _selection?.order;
        return (
          list: OrderList(
            orders: orders,
            selectedId: selected?.id,
            onSelect: state.isSaving ? null : _select,
          ),
          editor: selected == null
              ? null
              : OrderEditor(
                  key: ObjectKey(selected),
                  order: selected,
                  saving: state.isSaving,
                  onSave: (status) => saveCatalogItem(
                    context,
                    save: () => cubit.save(selected, status),
                    onSaved: _select,
                    successMessage: 'Fulfillment status updated.',
                  ),
                  onCancel: () => _select(null),
                ),
          onAdd: null,
        );
      },
    );
  }

  void _select(Order? order) => setState(() => _selection = (order: order));
}
