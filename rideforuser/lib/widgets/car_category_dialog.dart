import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/car_category_model.dart';
import '../providers/car_category_provider.dart';


class _CarCategoryDialogState extends State<CarCategoryDialog> {
  Map<String, List<CarCategory>> expandableCategories = {};
  List<CarCategory> standaloneCategories = [];
  Map<String, bool> expandedStates = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CarCategoryProvider>(context, listen: false);
      if (provider.carCategories.isNotEmpty) {
        _groupCategoriesByPrefix(provider.carCategories);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Select Vehicle Type',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16.0),
            Consumer<CarCategoryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error loading vehicle types: ${provider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                );
              
                if (provider.carCategories.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No vehicle types available',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Group categories if not already done
                if (expandableCategories.isEmpty && standaloneCategories.isEmpty) {
                  _groupCategoriesByPrefix(provider.carCategories);
                }

                return Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Expandable Categories with Subcategories
                        ...expandableCategories.entries.map((entry) {
                          String categoryName = entry.key;
                          List<CarCategory> categories = entry.value;

                          return ExpansionTile(
                            key: Key(categoryName),
                            title: Row(
                              children: [
                                _getCategoryIcon(categoryName),
                                const SizedBox(width: 8),
                                Text(
                                  categoryName,
                                  style: TextStyle(
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            initiallyExpanded: expandedStates[categoryName] ?? false,
                            onExpansionChanged: (expanded) {
                              setState(() {
                                expandedStates[categoryName] = expanded;
                              });
                            },
                            children: categories.map((category) {
                              final isSelected = widget.selectedCategory?.id == category.id;

                              return Card(
                                margin: const EdgeInsets.only(left: 20, right: 0, top: 4, bottom: 4),
                                color: isSelected ? Colors.blue[50] : null,
                                child: ListTile(
                                  leading: Image.network(
                                          category.imageUrl,
                                          width: 40,
                                          height: 40,
                                          errorBuilder: (context, error, stackTrace) =>
                                              const Icon(Icons.directions_car, size: 40),
                                        ),
                                  title: Text(
                                    _getDisplayName(category.displayName ?? category.name),
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${category.description ?? ''}\nCapacity: ${category.capacity} people',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: isSelected
                                      ? const Icon(Icons.check_circle, color: Colors.green)
                                      : null,
                                  onTap: () {
                                    widget.onCategorySelected(category);
                                    Navigator.of(context).pop();
                                  },
                                ),
                              );
                            }).toList(),
                          );
                        }),

                        // Standalone Categories (no subcategories)
                        ...standaloneCategories.map((category) {
                          final isSelected = widget.selectedCategory?.id == category.id;

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4.0),
                            color: isSelected ? Colors.blue[50] : null,
                            child: ListTile(
                              leading: Image.network(
                                      category.imageUrl,
                                      width: 40,
                                      height: 40,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.directions_car, size: 40),
                                    ),
                              title: Text(
                                _getDisplayName(category.displayName ?? category.name),
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : null,
                                ),
                              ),
                              subtitle: Text(
                                '${category.description ?? ''}\nCapacity: ${category.capacity} people',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : null,
                              onTap: () {
                                widget.onCategorySelected(category);
                                Navigator.of(context).pop();
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16.0),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
          ],
        ),
      ),
    );
  }

  // Group categories by prefix-based categories
  void _groupCategoriesByPrefix(List<CarCategory> categories) {
    expandableCategories.clear();
    standaloneCategories.clear();
    expandedStates.clear();

    Map<String, List<CarCategory>> tempGroups = {};

    for (var category in categories) {
      String categoryName = category.name.toLowerCase();
      String baseCategory = _extractBaseCategory(categoryName);

      if (!tempGroups.containsKey(baseCategory)) {
        tempGroups[baseCategory] = [];
      }
      tempGroups[baseCategory]!.add(category);
    }

    // Separate into expandable and standalone categories
    tempGroups.forEach((category, items) {
      if (items.length > 1) {
        // Has subcategories - make expandable
        expandableCategories[category] = items;
        expandedStates[category] = false; // Start collapsed
      } else {
        // Standalone category
        standaloneCategories.addAll(items);
      }
    });

    // Sort categories and their items
    var sortedExpandableKeys = expandableCategories.keys.toList()..sort();
    Map<String, List<CarCategory>> sortedExpandable = {};
    for (var key in sortedExpandableKeys) {
      sortedExpandable[key] = expandableCategories[key]!;
      // Sort items within each category
      sortedExpandable[key]!.sort((a, b) => a.name.compareTo(b.name));
    }
    expandableCategories = sortedExpandable;

    // Sort standalone categories
    standaloneCategories.sort((a, b) => a.name.compareTo(b.name));
  }

  // Extract base category from category name using prefix logic
  String _extractBaseCategory(String categoryName) {
    // Check for underscore-separated prefixes (e.g., "car_economy" -> "car")
    if (categoryName.contains('_')) {
      String prefix = categoryName.split('_')[0];
      // Validate that the prefix represents a meaningful category
      if (_isValidCategoryPrefix(prefix)) {
        return _formatCategoryName(prefix);
      }
    }

    // Fallback to keyword-based categorization
    return _getCategoryFromKeywords(categoryName);
  }

  // Check if prefix represents a valid category
  bool _isValidCategoryPrefix(String prefix) {
    List<String> validPrefixes = ['car', 'bike', 'auto', 'truck', 'van', 'bus', 'taxi'];
    return validPrefixes.contains(prefix.toLowerCase());
  }

  // Get category from keywords (fallback method)
  String _getCategoryFromKeywords(String categoryName) {
    if (categoryName.contains('car') || categoryName.contains('taxi')) {
      return 'Car';
    } else if (categoryName.contains('bike') || categoryName.contains('motorcycle') || categoryName.contains('scooter')) {
      return 'Bike';
    } else if (categoryName.contains('auto') || categoryName.contains('rickshaw')) {
      return 'Auto';
    } else if (categoryName.contains('truck') || categoryName.contains('van')) {
      return 'Truck';
    } else if (categoryName.contains('bus')) {
      return 'Bus';
    } else {
      return categoryName[0].toUpperCase() + categoryName.substring(1);
    }
  }

  // Format category name for display
  String _formatCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'car':
        return 'Car';
      case 'bike':
        return 'Bike';
      case 'auto':
        return 'Auto';
      case 'truck':
        return 'Truck';
      case 'van':
        return 'Van';
      case 'bus':
        return 'Bus';
      case 'taxi':
        return 'Taxi';
      default:
        return category[0].toUpperCase() + category.substring(1);
    }
  }

  // Get display name for category (removes prefix, e.g., "car_economy" -> "Economy")
  String _getDisplayName(String fullName) {
    if (fullName.contains('_')) {
      String suffix = fullName.split('_').sublist(1).join('_');
      return suffix.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
    }
    return fullName[0].toUpperCase() + fullName.substring(1);
  }

  // Get appropriate icon for category
  Widget _getCategoryIcon(String categoryName) {
    IconData iconData;
    switch (categoryName.toLowerCase()) {
      case 'car':
        iconData = Icons.directions_car;
        break;
      case 'bike':
        iconData = Icons.motorcycle;
        break;
      case 'auto':
        iconData = Icons.directions_car_filled;
        break;
      case 'truck':
        iconData = Icons.local_shipping;
        break;
      case 'van':
        iconData = Icons.airport_shuttle;
        break;
      case 'bus':
        iconData = Icons.directions_bus;
        break;
      case 'taxi':
        iconData = Icons.local_taxi;
        break;
      default:
        iconData = Icons.directions_car;
    }

    return Icon(
      iconData,
      color: Theme.of(context).primaryColor,
      size: 24,
    );
  }
}

class CarCategoryDialog extends StatefulWidget {
  final Function(CarCategory) onCategorySelected;
  final CarCategory? selectedCategory;

  const CarCategoryDialog({
    Key? key,
    required this.onCategorySelected,
    this.selectedCategory,
  }) : super(key: key);

  @override
  State<CarCategoryDialog> createState() => _CarCategoryDialogState();


  static Future<CarCategory?> show(
    BuildContext context, {
    required Function(CarCategory) onCategorySelected,
    CarCategory? selectedCategory,
  }) {
    return showDialog<CarCategory>(
      context: context,
      builder: (context) => CarCategoryDialog(
        onCategorySelected: onCategorySelected,
        selectedCategory: selectedCategory,
      ),
    );
  }
}
