import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../domain/category.dart';
import '../providers/category_provider.dart';
import '../utils/category_style.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../../core/l10n/locale_provider.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryType _selectedType = CategoryType.expense;

  @override
  Widget build(BuildContext context) {
    final categoriesState = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildTypeControl(),
              const SizedBox(height: 20),
              Expanded(
                child: categoriesState.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text('Error: $error')),
                  data: (categories) {
                    final filtered = categories
                        .where((category) => category.type == _selectedType)
                        .toList();

                    if (filtered.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 32),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return _buildCategoryCard(filtered[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        if (Navigator.of(context).canPop()) ...[
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.appSurfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.appBorderColor),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: context.appPrimaryTextColor,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            'Categories',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: context.appPrimaryTextColor,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _showCategorySheet(),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.appActionColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.add, color: context.appOnActionColor, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeControl() {
    return SegmentedButton<CategoryType>(
      style: SegmentedButton.styleFrom(
        backgroundColor: context.appSurfaceColor,
        foregroundColor: context.appMutedTextColor,
        selectedForegroundColor: context.appOnActionColor,
        selectedBackgroundColor: context.appActionColor,
        side: BorderSide(color: context.appBorderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      segments: const [
        ButtonSegment(
          value: CategoryType.expense,
          label: Text('Expense'),
          icon: Icon(Icons.arrow_upward_rounded, size: 16),
        ),
        ButtonSegment(
          value: CategoryType.income,
          label: Text('Income'),
          icon: Icon(Icons.arrow_downward_rounded, size: 16),
        ),
      ],
      selected: {_selectedType},
      onSelectionChanged: (selection) {
        setState(() => _selectedType = selection.first);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.category_rounded, size: 64, color: context.appBorderColor),
          const SizedBox(height: 16),
          Text(
            'No categories yet',
            style: TextStyle(color: context.appHintTextColor, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Category category) {
    final color = CategoryStyle.colorFor(category.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appSurfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appBorderColor),
        boxShadow: context.appSoftShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              CategoryStyle.iconFor(category.iconCode),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.appPrimaryTextColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  category.type == CategoryType.expense ? 'Expense' : 'Income',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (category.type == CategoryType.expense) ...[
                  const SizedBox(height: 4),
                  Text(
                    category.budgetLimit == null || category.budgetLimit == 0
                        ? 'No monthly budget'
                        : 'Budget ${CurrencyFormatter.formatShortRupiah(category.budgetLimit!)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appMutedTextColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: context.appHintTextColor),
            onSelected: (value) {
              if (value == 'edit') {
                _showCategorySheet(category: category);
              } else if (value == 'delete') {
                _showDeleteConfirmation(category);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCategorySheet({Category? category}) {
    final nameController = TextEditingController(text: category?.name ?? '');
    final budgetController = TextEditingController(
      text: category?.budgetLimit == null || category?.budgetLimit == 0
          ? ''
          : NumberFormat.decimalPattern(
              'id_ID',
            ).format(category!.budgetLimit!.round()),
    );
    var selectedType = category?.type ?? _selectedType;
    var selectedIcon = category?.iconCode ?? _defaultIconFor(selectedType);
    var selectedColor = category?.colorValue ?? _defaultColorFor(selectedType);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: context.appSurfaceColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 5,
                        decoration: BoxDecoration(
                          color: context.appHandleColor,
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      category == null ? 'New Category' : 'Edit Category',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.appPrimaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Category name',
                        hintStyle: TextStyle(color: context.appHintTextColor),
                        filled: true,
                        fillColor: context.appControlColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<CategoryType>(
                      style: SegmentedButton.styleFrom(
                        backgroundColor: context.appSurfaceColor,
                        foregroundColor: context.appMutedTextColor,
                        selectedForegroundColor: context.appOnActionColor,
                        selectedBackgroundColor: context.appActionColor,
                        side: BorderSide(color: context.appBorderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: CategoryType.expense,
                          label: Text('Expense'),
                        ),
                        ButtonSegment(
                          value: CategoryType.income,
                          label: Text('Income'),
                        ),
                      ],
                      selected: {selectedType},
                      onSelectionChanged: (selection) {
                        setModalState(() {
                          selectedType = selection.first;
                          selectedIcon = _defaultIconFor(selectedType);
                          selectedColor = _defaultColorFor(selectedType);
                        });
                      },
                    ),
                    if (selectedType == CategoryType.expense) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: budgetController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [CurrencyInputFormatter()],
                        style: TextStyle(
                          color: context.appPrimaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Monthly Budget Limit',
                          hintStyle: TextStyle(color: context.appHintTextColor),
                          filled: true,
                          fillColor: context.appControlColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 0,
                            minHeight: 0,
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 18, right: 8),
                            child: Text(
                              'Rp',
                              style: TextStyle(
                                color: context.appMutedTextColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Icon',
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: CategoryStyle.iconOptions.entries.map((entry) {
                        return _buildIconOption(
                          code: entry.key,
                          icon: entry.value,
                          isSelected: selectedIcon == entry.key,
                          selectedColor: Color(selectedColor),
                          onTap: () => setModalState(() {
                            selectedIcon = entry.key;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Color',
                      style: TextStyle(
                        color: context.appPrimaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: CategoryStyle.colorOptions.map((colorValue) {
                        return _buildColorOption(
                          colorValue: colorValue,
                          isSelected: selectedColor == colorValue,
                          onTap: () => setModalState(() {
                            selectedColor = colorValue;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.appActionColor,
                        foregroundColor: context.appOnActionColor,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        final budgetLimit = selectedType == CategoryType.expense
                            ? CurrencyInputFormatter.parse(
                                budgetController.text,
                              )
                            : 0.0;
                        final normalizedBudget = budgetLimit > 0
                            ? budgetLimit
                            : null;

                        if (category == null) {
                          ref
                              .read(categoriesProvider.notifier)
                              .addCategory(
                                name: name,
                                type: selectedType,
                                budgetLimit: normalizedBudget,
                                iconCode: selectedIcon,
                                colorValue: selectedColor,
                              );
                        } else {
                          ref
                              .read(categoriesProvider.notifier)
                              .updateCategory(
                                category.copyWith(
                                  name: name,
                                  type: selectedType,
                                  budgetLimit: normalizedBudget,
                                  clearBudgetLimit: normalizedBudget == null,
                                  iconCode: selectedIcon,
                                  colorValue: selectedColor,
                                ),
                              );
                        }
                        Navigator.of(context).pop();
                        context.showToast(
                          message: category == null
                              ? context.tr('category_added_success')
                              : context.tr('category_updated_success'),
                        );
                      },
                      child: Text(
                        category == null
                            ? 'Create Category'
                            : 'Update Category',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      budgetController.dispose();
    });
  }

  Widget _buildIconOption({
    required String code,
    required IconData icon,
    required bool isSelected,
    required Color selectedColor,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: CategoryStyle.labelFor(code),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isSelected
                ? selectedColor.withValues(alpha: 0.12)
                : context.appControlColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? selectedColor : context.appBorderColor,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Icon(
            icon,
            color: isSelected ? selectedColor : context.appMutedTextColor,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildColorOption({
    required int colorValue,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = Color(colorValue);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? context.appPrimaryTextColor
                : context.appSurfaceColor,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isSelected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : null,
      ),
    );
  }

  void _showDeleteConfirmation(Category category) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${category.name}" from your categories?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(categoriesProvider.notifier).deleteCategory(category.id);
              Navigator.of(context).pop();
              context.showToast(
                message: context.tr('category_deleted_success'),
                type: ToastType.error,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _defaultIconFor(CategoryType type) {
    return type == CategoryType.income ? 'salary' : 'food';
  }

  int _defaultColorFor(CategoryType type) {
    return type == CategoryType.income ? 0xFF43A047 : 0xFFFF7043;
  }
}
