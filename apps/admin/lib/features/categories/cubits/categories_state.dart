import 'package:lenvilo_catalog/lenvilo_catalog.dart' show Category;

sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoadFailed extends CategoriesState {
  const CategoriesLoadFailed();
}

final class CategoriesLoaded extends CategoriesState {
  final List<Category> categories;

  const CategoriesLoaded(this.categories);
}

final class CategoriesSaving extends CategoriesState {
  final List<Category> categories;

  const CategoriesSaving(this.categories);
}

final class CategoriesRemoving extends CategoriesState {
  final List<Category> categories;

  const CategoriesRemoving(this.categories);
}
