import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/category_event.dart';
import 'package:mnyet/domain/bloc/category_state.dart';
import 'package:mnyet/repository/catagory.dart';
import 'package:mnyet/repository/user.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({CategoryRepository? repository})
    : _repository = repository ?? categoryRepository,
      super(
        CategoryState(
          categories: (repository ?? categoryRepository).cachedCategories
              .where((c) => c.isActive)
              .toList(),
        ),
      ) {
    on<CategoriesRequested>(_onCategoriesRequested);
    on<SubcategoriesRequested>(_onSubcategoriesRequested);
    on<SubcategoriesCleared>(_onSubcategoriesCleared);
  }

  final CategoryRepository _repository;

  Future<void> _onCategoriesRequested(
    CategoriesRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(isLoadingCategories: true, clearError: true));
    try {
      final fetched = await _repository.fetchCategories(
        parentId: event.parentId,
      );
      emit(
        state.copyWith(
          categories: fetched.where((c) => c.isActive).toList(),
          isLoadingCategories: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingCategories: false,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onSubcategoriesRequested(
    SubcategoriesRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(
      state.copyWith(
        subcategories: const [],
        isLoadingSubcategories: true,
        clearSubcategoryError: true,
      ),
    );
    try {
      final fetched = await _repository.fetchCategories(
        parentId: event.parentId,
      );
      emit(
        state.copyWith(
          subcategories: fetched.where((c) => c.isActive).toList(),
          isLoadingSubcategories: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingSubcategories: false,
          subcategoryError: getErrorMessage(e),
        ),
      );
    }
  }

  void _onSubcategoriesCleared(
    SubcategoriesCleared event,
    Emitter<CategoryState> emit,
  ) {
    emit(
      state.copyWith(
        subcategories: const [],
        isLoadingSubcategories: false,
        clearSubcategoryError: true,
      ),
    );
  }
}
