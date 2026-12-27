sealed class CategoryEvent {
  const CategoryEvent();
}

final class CategoriesRequested extends CategoryEvent {
  const CategoriesRequested({this.parentId = 'root'});

  final String parentId;
}

final class SubcategoriesRequested extends CategoryEvent {
  const SubcategoriesRequested({required this.parentId});

  final String parentId;
}

final class SubcategoriesCleared extends CategoryEvent {
  const SubcategoriesCleared();
}
