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
  final String storeSearchQuery;
  final String terminalSearchQuery;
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
    this.storeSearchQuery = '',
    this.terminalSearchQuery = '',
    this.isDetailsLoading = false,
  });

  List<MerchantItemModel> get filteredMerchants {
    if (searchQuery.trim().isEmpty) return merchants;
    final q = searchQuery.trim().toLowerCase();
    return merchants
        .where((m) =>
            m.name.toLowerCase().contains(q) ||
            m.merchantGivenId.toLowerCase().contains(q))
        .toList();
  }

  List<StoreItemModel> get filteredStores {
    if (storeSearchQuery.trim().isEmpty) return selectedMerchantStores;
    final q = storeSearchQuery.trim().toLowerCase();
    return selectedMerchantStores.where((s) {
      return s.name.toLowerCase().contains(q) ||
          s.contactName.toLowerCase().contains(q) ||
          s.merchantName.toLowerCase().contains(q) ||
          s.status.toLowerCase().contains(q);
    }).toList();
  }

  List<DeviceItemModel> get filteredDevices {
    if (terminalSearchQuery.trim().isEmpty) return selectedMerchantDevices;
    final q = terminalSearchQuery.trim().toLowerCase();
    return selectedMerchantDevices.where((d) {
      return d.serialNumber.toLowerCase().contains(q) ||
          d.terminalId.toLowerCase().contains(q) ||
          d.modelName.toLowerCase().contains(q) ||
          d.storeName.toLowerCase().contains(q);
    }).toList();
  }

  MerchantLoaded copyWith({
    List<MerchantItemModel>? merchants,
    List<StoreItemModel>? allStores,
    MerchantItemModel? selectedMerchant,
    bool clearSelectedMerchant = false,
    StoreItemModel? selectedStore,
    bool clearSelectedStore = false,
    List<StoreItemModel>? selectedMerchantStores,
    List<ModelCountItem>? selectedMerchantModels,
    List<DeviceItemModel>? selectedMerchantDevices,
    List<PackageFileItemModel>? selectedMerchantPackageFiles,
    Set<String>? expandedMerchantIds,
    int? selectedTab,
    String? searchQuery,
    String? storeSearchQuery,
    String? terminalSearchQuery,
    bool? isDetailsLoading,
  }) {
    return MerchantLoaded(
      merchants: merchants ?? this.merchants,
      allStores: allStores ?? this.allStores,
      selectedMerchant: clearSelectedMerchant ? null : (selectedMerchant ?? this.selectedMerchant),
      selectedStore: clearSelectedStore ? null : (selectedStore ?? this.selectedStore),
      selectedMerchantStores: selectedMerchantStores ?? this.selectedMerchantStores,
      selectedMerchantModels: selectedMerchantModels ?? this.selectedMerchantModels,
      selectedMerchantDevices: selectedMerchantDevices ?? this.selectedMerchantDevices,
      selectedMerchantPackageFiles: selectedMerchantPackageFiles ?? this.selectedMerchantPackageFiles,
      expandedMerchantIds: expandedMerchantIds ?? this.expandedMerchantIds,
      selectedTab: selectedTab ?? this.selectedTab,
      searchQuery: searchQuery ?? this.searchQuery,
      storeSearchQuery: storeSearchQuery ?? this.storeSearchQuery,
      terminalSearchQuery: terminalSearchQuery ?? this.terminalSearchQuery,
      isDetailsLoading: isDetailsLoading ?? this.isDetailsLoading,
    );
  }
}

class MerchantError extends MerchantState {
  final String message;

  MerchantError(this.message);
}
