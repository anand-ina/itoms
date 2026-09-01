import '../../data/models/package_file_item_model.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../../device_management/data/models/merchant_item_model.dart';
import '../../../device_management/data/models/store_item_model.dart';
import '../../../home/data/models/model_count_report_model.dart';

abstract class MerchantState {}

class MerchantInitial extends MerchantState {}

class MerchantLoading extends MerchantState {}

class MerchantLoaded extends MerchantState {
  final List<MerchantItemModel> merchants;
  final List<StoreItemModel> allStores;
  final MerchantItemModel? selectedMerchant;
  final StoreItemModel? selectedStore;
  final List<StoreItemModel> selectedMerchantStores;
  final List<ModelCountItem> selectedMerchantModels;
  final List<DeviceItemModel> selectedMerchantDevices;
  final List<PackageFileItemModel> selectedMerchantPackageFiles;
  final Set<String> expandedMerchantIds;
  final int selectedTab;
  final String searchQuery;
  final bool isDetailsLoading;

  MerchantLoaded({
    required this.merchants,
    required this.allStores,
    this.selectedMerchant,
    this.selectedStore,
    this.selectedMerchantStores = const [],
    this.selectedMerchantModels = const [],
    this.selectedMerchantDevices = const [],
    this.selectedMerchantPackageFiles = const [],
    this.expandedMerchantIds = const {},
    this.selectedTab = 0,
    this.searchQuery = '',
    this.isDetailsLoading = false,
  });

  List<MerchantItemModel> get filteredMerchants {
    if (searchQuery.isEmpty) return merchants;
    final q = searchQuery.toLowerCase();
    return merchants.where((m) => m.name.toLowerCase().contains(q)).toList();
  }

  MerchantLoaded copyWith({
    List<MerchantItemModel>? merchants,
    List<StoreItemModel>? allStores,
    MerchantItemModel? selectedMerchant,
    StoreItemModel? selectedStore,
    bool clearSelectedStore = false,
    List<StoreItemModel>? selectedMerchantStores,
    List<ModelCountItem>? selectedMerchantModels,
    List<DeviceItemModel>? selectedMerchantDevices,
    List<PackageFileItemModel>? selectedMerchantPackageFiles,
    Set<String>? expandedMerchantIds,
    int? selectedTab,
    String? searchQuery,
    bool? isDetailsLoading,
  }) {
    return MerchantLoaded(
      merchants: merchants ?? this.merchants,
      allStores: allStores ?? this.allStores,
      selectedMerchant: selectedMerchant ?? this.selectedMerchant,
      selectedStore: clearSelectedStore ? null : (selectedStore ?? this.selectedStore),
      selectedMerchantStores: selectedMerchantStores ?? this.selectedMerchantStores,
      selectedMerchantModels: selectedMerchantModels ?? this.selectedMerchantModels,
      selectedMerchantDevices: selectedMerchantDevices ?? this.selectedMerchantDevices,
      selectedMerchantPackageFiles: selectedMerchantPackageFiles ?? this.selectedMerchantPackageFiles,
      expandedMerchantIds: expandedMerchantIds ?? this.expandedMerchantIds,
      selectedTab: selectedTab ?? this.selectedTab,
      searchQuery: searchQuery ?? this.searchQuery,
      isDetailsLoading: isDetailsLoading ?? this.isDetailsLoading,
    );
  }
}

class MerchantError extends MerchantState {
  final String message;

  MerchantError(this.message);
}
