import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/package_file_item_model.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../../device_management/data/models/merchant_item_model.dart';
import '../../../device_management/data/models/store_item_model.dart';
import '../../../home/data/models/model_count_report_model.dart';
import '../../domain/repositories/i_merchant_repository.dart';
import 'merchant_state.dart';

class MerchantCubit extends Cubit<MerchantState> {
  final IMerchantRepository repository;

  MerchantCubit({required this.repository}) : super(MerchantInitial());

  Future<void> fetchInitialData() async {
    emit(MerchantLoading());
    try {
      final results = await Future.wait([
        repository.fetchAllMerchants(),
        repository.fetchAllStores(),
      ]);

      final merchants = results[0] as dynamic;
      final stores = results[1] as dynamic;

      final loadedState = MerchantLoaded(
        merchants: merchants,
        allStores: stores,
      );
      emit(loadedState);

      if (merchants.isNotEmpty) {
        final firstMerchant = merchants.first;
        await selectMerchant(firstMerchant.id);
      }
    } catch (e) {
      emit(MerchantError(
        e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim(),
      ));
    }
  }

  Future<void> selectMerchant(String merchantId) async {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(
        isDetailsLoading: true,
        clearSelectedStore: true,
        selectedTab: 0,
        storeSearchQuery: '',
        terminalSearchQuery: '',
      ));
      try {
        final results = await Future.wait([
          repository.fetchMerchantById(merchantId),
          repository.fetchMerchantAssociatedStores(merchantId),
          repository.fetchMerchantAssociatedModels(merchantId),
          repository.fetchMerchantDevices(merchantId),
          repository.fetchPackageFilesByMerchantId(merchantId),
        ]);

        final merchantDetail = results[0] as MerchantItemModel?;
        final stores = results[1] as List<StoreItemModel>;
        final models = results[2] as List<ModelCountItem>;
        final devices = results[3] as List<DeviceItemModel>;
        final packageFiles = results[4] as List<PackageFileItemModel>;

        // Fallback to merchant in list if merchant/get returns null
        final targetMerchant = merchantDetail ?? currentState.merchants.firstWhere(
          (m) => m.id == merchantId,
          orElse: () => currentState.merchants.first,
        );

        emit((state as MerchantLoaded).copyWith(
          selectedMerchant: targetMerchant,
          clearSelectedStore: true,
          selectedMerchantStores: stores,
          selectedMerchantModels: models,
          selectedMerchantDevices: devices,
          selectedMerchantPackageFiles: packageFiles,
          selectedTab: 0,
          isDetailsLoading: false,
        ));
      } catch (_) {
        emit((state as MerchantLoaded).copyWith(isDetailsLoading: false));
      }
    }
  }

  Future<void> selectStore(StoreItemModel store) async {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(
        isDetailsLoading: true,
        selectedStore: store,
        selectedTab: 0,
        terminalSearchQuery: '',
      ));
      try {
        final results = await Future.wait([
          repository.fetchMerchantById(store.merchantId),
          repository.fetchDevicesByStoreId(store.id),
          repository.fetchModelsByStoreId(store.id),
          repository.fetchPackageFilesByMerchantId(store.merchantId),
        ]);

        final merchantDetail = results[0] as MerchantItemModel?;
        final devices = results[1] as List<DeviceItemModel>;
        final models = results[2] as List<ModelCountItem>;
        final packageFiles = results[3] as List<PackageFileItemModel>;

        final targetMerchant = merchantDetail ?? currentState.selectedMerchant;

        emit((state as MerchantLoaded).copyWith(
          selectedMerchant: targetMerchant,
          selectedStore: store,
          selectedMerchantDevices: devices,
          selectedMerchantModels: models,
          selectedMerchantPackageFiles: packageFiles,
          selectedTab: 0,
          isDetailsLoading: false,
        ));
      } catch (_) {
        emit((state as MerchantLoaded).copyWith(isDetailsLoading: false));
      }
    }
  }

  Future<void> toggleMerchantExpansion(String merchantId) async {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      final newExpanded = Set<String>.from(currentState.expandedMerchantIds);
      if (newExpanded.contains(merchantId)) {
        newExpanded.remove(merchantId);
        emit(currentState.copyWith(expandedMerchantIds: newExpanded));
      } else {
        newExpanded.add(merchantId);
        emit(currentState.copyWith(expandedMerchantIds: newExpanded));
        await selectMerchant(merchantId);
      }
    }
  }

  void searchMerchants(String query) {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(searchQuery: query));
    }
  }

  void searchStores(String query) {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(storeSearchQuery: query));
    }
  }

  void searchTerminals(String query) {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(terminalSearchQuery: query));
    }
  }

  void changeTab(int index) {
    if (state is MerchantLoaded) {
      final currentState = state as MerchantLoaded;
      emit(currentState.copyWith(selectedTab: index));
    }
  }

  Future<({bool success, String message})> createNewMerchant({
    required String name,
    required String email,
    required String phone,
    required String merchantGivenId,
    required String contactName,
    required String isOtpRequired,
    required String maxDeviceCount,
    required String maxRkiCount,
  }) async {
    final result = await repository.addMerchant(
      name: name,
      email: email,
      phone: phone,
      merchantGivenId: merchantGivenId,
      contactName: contactName,
      isOtpRequired: isOtpRequired,
      maxDeviceCount: maxDeviceCount,
      maxRkiCount: maxRkiCount,
    );

    if (result.success) {
      final updatedMerchants = await repository.fetchAllMerchants();
      if (state is MerchantLoaded) {
        emit((state as MerchantLoaded).copyWith(merchants: updatedMerchants));
      }
    }
    return result;
  }

  Future<({bool success, String message})> updateMerchantDetails({
    required String id,
    required String phone,
    required String contactName,
    required String isOtpRequired,
  }) async {
    final result = await repository.updateMerchant(
      id: id,
      phone: phone,
      contactName: contactName,
      isOtpRequired: isOtpRequired,
    );

    if (result.success) {
      final updatedMerchants = await repository.fetchAllMerchants();
      if (state is MerchantLoaded) {
        emit((state as MerchantLoaded).copyWith(merchants: updatedMerchants));
        await selectMerchant(id);
      }
    }
    return result;
  }

  Future<({bool success, String message})> deleteMerchant(String id) async {
    final result = await repository.deleteMerchant(id);

    if (result.success) {
      final updatedMerchants = await repository.fetchAllMerchants();
      if (state is MerchantLoaded) {
        final currentState = state as MerchantLoaded;
        final newExpanded = Set<String>.from(currentState.expandedMerchantIds)..remove(id);
        emit(currentState.copyWith(
          merchants: updatedMerchants,
          expandedMerchantIds: newExpanded,
          clearSelectedMerchant: true,
          clearSelectedStore: true,
          selectedMerchantStores: const [],
          selectedMerchantModels: const [],
          selectedMerchantDevices: const [],
          selectedMerchantPackageFiles: const [],
        ));
        if (updatedMerchants.isNotEmpty) {
          await selectMerchant(updatedMerchants.first.id);
        }
      }
    }
    return result;
  }

  Future<({bool success, String message})> changeMaxDeviceLimit({
    required String merchantId,
    required int requestedLimit,
  }) async {
    final result = await repository.createMaxDeviceCountRequest(
      merchantId: merchantId,
      requestedDeviceMaxCount: requestedLimit,
    );

    if (result.success) {
      await selectMerchant(merchantId);
    }
    return result;
  }

  Future<({bool success, String message})> changeMaxRkiLimit({
    required String merchantId,
    required int requestedLimit,
  }) async {
    final result = await repository.createMaxRkiCountRequest(
      merchantId: merchantId,
      requestedRkiMaxCount: requestedLimit,
    );

    if (result.success) {
      await selectMerchant(merchantId);
    }
    return result;
  }

  Future<({bool success, String message})> createNewStore({
    required String name,
    required String contactEmail,
    required String contactPhone,
    required String contactName,
    required String merchantId,
    required String merchantName,
    required String area,
    required String pinCode,
    required String state,
    required String locality,
    required String heartBeatTimeInterval,
    required String maxDeviceCount,
  }) async {
    final result = await repository.addStore(
      name: name,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      contactName: contactName,
      merchantId: merchantId,
      merchantName: merchantName,
      area: area,
      pinCode: pinCode,
      state: state,
      locality: locality,
      heartBeatTimeInterval: heartBeatTimeInterval,
      maxDeviceCount: maxDeviceCount,
    );

    if (result.success && merchantId.isNotEmpty) {
      final updatedStores = await repository.fetchMerchantAssociatedStores(merchantId);
      if (state is MerchantLoaded) {
        emit((state as MerchantLoaded).copyWith(selectedMerchantStores: updatedStores));
      }
    }
    return result;
  }
}
