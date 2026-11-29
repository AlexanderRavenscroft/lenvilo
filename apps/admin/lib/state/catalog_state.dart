enum _CatalogStatus { initial, loading, loadFailed, ready, saving, removing }

final class CatalogState<T extends Object> {
  final _CatalogStatus _status;
  final T? data;

  const CatalogState._(this._status, [this.data]);

  const CatalogState.initial() : this._(_CatalogStatus.initial);
  const CatalogState.loading() : this._(_CatalogStatus.loading);
  const CatalogState.loadFailed() : this._(_CatalogStatus.loadFailed);
  const CatalogState.ready(T data) : this._(_CatalogStatus.ready, data);
  const CatalogState.saving(T data) : this._(_CatalogStatus.saving, data);
  const CatalogState.removing(T data) : this._(_CatalogStatus.removing, data);

  bool get hasLoadFailed => _status == _CatalogStatus.loadFailed;
  bool get canLoad => _status == _CatalogStatus.initial || hasLoadFailed;
  bool get isSaving => _status == _CatalogStatus.saving;
  bool get isRemoving => _status == _CatalogStatus.removing;
  T? get readyData => _status == _CatalogStatus.ready ? data : null;
}
