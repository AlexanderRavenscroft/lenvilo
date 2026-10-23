part of 'categories_cubit.dart';

@immutable
sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  final List<Category> categories;

  const CategoriesLoaded(this.categories);
}

final class CategoriesFailure extends CategoriesState {
  final StoreExceptionCode code;

  const CategoriesFailure(this.code);
}
