import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../../../shared_widgets/model_logo_thumbnail.dart';
import '../../../device_management/data/models/model_item_model.dart';
import '../../constants/model_constants.dart';
import '../../data/repositories/model_management_repository.dart';
import '../cubit/model_management_cubit.dart';
import '../cubit/model_management_state.dart';

class ModelManagementScreen extends StatelessWidget {
  const ModelManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ModelManagementRepository(apiClient: ApiClient());

    return BlocProvider<ModelManagementCubit>(
      create: (_) =>
          ModelManagementCubit(repository: repository)..fetchModels(),
      child: const _ModelManagementView(),
    );
  }
}

class _ModelManagementView extends StatefulWidget {
  const _ModelManagementView();

  @override
  State<_ModelManagementView> createState() => _ModelManagementViewState();
}

class _ModelManagementViewState extends State<_ModelManagementView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 250) {
      context.read<ModelManagementCubit>().loadMoreModels();
    }
  }

  void _showAddEditModelDialog(
    BuildContext parentContext, {
    ModelItemModel? model,
  }) {
    showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 340),
        reverseDuration: Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      ),
      builder: (_) => _AddEditModelDialogContent(
        parentContext: parentContext,
        model: model,
      ),
    );
  }

  void _showDeleteConfirmationDialog(
    BuildContext parentContext,
    ModelItemModel model,
  ) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFEF4444),
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      ModelConstants.deleteDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  ModelConstants.deleteDialogMessage,
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(ModelConstants.cancelBtn),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(parentContext);
                        final response = await parentContext
                            .read<ModelManagementCubit>()
                            .deleteModelRecord(model.id);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                response.isSuccess
                                    ? (response.message.isNotEmpty
                                          ? response.message
                                          : 'Model deleted successfully')
                                    : response.message,
                              ),
                              backgroundColor: response.isSuccess
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(ModelConstants.deleteBtn),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVisibleColumnsDialog(
    BuildContext parentContext,
    ModelManagementLoaded state,
  ) {
    final cubit = parentContext.read<ModelManagementCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<ModelManagementCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is ModelManagementLoaded
                  ? cubit.state as ModelManagementLoaded
                  : state;

              final visibleCols = currentState.visibleColumns;
              final allSelected =
                  visibleCols.length ==
                  ModelManagementLoaded.defaultColumns.length;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          ModelConstants.visibleColumnsTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFF64748B),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFE2E8F0)),
                    CheckboxListTile(
                      title: const Text(
                        ModelConstants.selectAllOption,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      value: allSelected,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleAllColumns(val ?? false);
                        setModalState(() {});
                      },
                    ),
                    ...ModelManagementLoaded.defaultColumns.map((col) {
                      return CheckboxListTile(
                        title: Text(col, style: const TextStyle(fontSize: 14)),
                        value: visibleCols.contains(col),
                        activeColor: const Color(0xFF2563EB),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(col);
                          setModalState(() {});
                        },
                      );
                    }),
                    const SizedBox(height: 12),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showUploadModelsDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFF8FAFC),
          surfaceTintColor: const Color(0xFFF8FAFC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.cloud_upload_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Upload Models',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFE2E8F0), height: 20),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 36,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFCBD5E1),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    children: const [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 40,
                        color: Color(0xFF2563EB),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Upload File',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Click to choose file (only .xlsx file)',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.model,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumbs
          Row(
            children: const [
              Text(
                ModelConstants.breadcrumbParent,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
              SizedBox(width: 6),
              Text(
                ModelConstants.breadcrumbChild,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Action Title
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ModelConstants.pageTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 2),
              Text(
                ModelConstants.pageSubtitle,
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Search Bar
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      context.read<ModelManagementCubit>().searchModels(val);
                    },
                    decoration: const InputDecoration(
                      hintText: ModelConstants.searchHint,
                      hintStyle: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                      filled: false,
                      fillColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                BlocBuilder<ModelManagementCubit, ModelManagementState>(
                  builder: (context, state) {
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: AppTheme.primaryBlue,
                      ),
                      onPressed: () {
                        if (state is ModelManagementLoaded) {
                          _showVisibleColumnsDialog(context, state);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Compact Action Buttons (Upload Models & Add Model)
          BlocBuilder<ModelManagementCubit, ModelManagementState>(
            builder: (context, state) {
              final isLoaded = state is ModelManagementLoaded;

              return Row(
                children: [
                  Expanded(
                    child: _CompactActionButton(
                      icon: Icons.cloud_upload_outlined,
                      label: ModelConstants.uploadBtn,
                      outlined: true,
                      onTap: () => _showUploadModelsDialog(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CompactActionButton(
                      icon: Icons.add_circle_outline_rounded,
                      label: ModelConstants.addBtn,
                      outlined: false,
                      onTap: isLoaded
                          ? () => _showAddEditModelDialog(context)
                          : null,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),

          // Model Cards List
          BlocBuilder<ModelManagementCubit, ModelManagementState>(
            builder: (context, state) {
              if (state is ModelManagementLoading ||
                  state is ModelManagementInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: CustomLoader(message: ModelConstants.loadingModels),
                );
              } else if (state is ModelManagementError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 42,
                          color: Color(0xFFEF4444),
                        ),
                        const SizedBox(height: 12),
                        Text(state.message),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context
                              .read<ModelManagementCubit>()
                              .fetchModels(),
                          child: const Text(AppStrings.retry),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is ModelManagementLoaded) {
                if (state.displayedModels.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(32),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      ModelConstants.noRecordsFound,
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount:
                      state.displayedModels.length +
                      (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == state.displayedModels.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CustomDualRingLoader(size: 36)),
                      );
                    }

                    final modelItem = state.displayedModels[index];

                    return _AnimatedModelCard(
                      model: modelItem,
                      state: state,
                      index: index,
                      onEdit: () =>
                          _showAddEditModelDialog(context, model: modelItem),
                      onDelete: () =>
                          _showDeleteConfirmationDialog(context, modelItem),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Top-Level Add / Edit Model Dialog Content
class _AddEditModelDialogContent extends StatefulWidget {
  final BuildContext parentContext;
  final ModelItemModel? model;

  const _AddEditModelDialogContent({required this.parentContext, this.model});

  @override
  State<_AddEditModelDialogContent> createState() =>
      _AddEditModelDialogContentState();
}

class _AddEditModelDialogContentState
    extends State<_AddEditModelDialogContent> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _oemCtrl;
  late final TextEditingController _descCtrl;

  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedFileName;
  String? _selectedFilePath;
  Uint8List? _selectedFileBytes;
  String? _imageError;
  String? _submitError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final model = widget.model;
    _nameCtrl = TextEditingController(text: model?.name ?? '');
    _oemCtrl = TextEditingController(text: model?.oem ?? '');
    _descCtrl = TextEditingController(text: model?.description ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _oemCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      String? fileName;
      String? filePath;
      Uint8List? bytes;

      try {
        final pickedFile = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: const ['png', 'jpg', 'jpeg'],
        );
        if (pickedFile == null) return;
        fileName = pickedFile.name;
        filePath = pickedFile.path;
        bytes = await pickedFile.readAsBytes();
      } on MissingPluginException {
        rethrow;
      } catch (filePickerError) {
        debugPrint('FilePicker fallback to ImagePicker: $filePickerError');
        final picked = await _imagePicker.pickImage(
          source: ImageSource.gallery,
        );
        if (picked == null) return;
        fileName = picked.name;
        filePath = picked.path;
        bytes = await picked.readAsBytes();
      }

      final lower = fileName.toLowerCase();
      final isSupported = lower.endsWith('.png') ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg');
      if (!isSupported) {
        if (!mounted) return;
        setState(() => _imageError = ModelConstants.invalidImageTypeError);
        return;
      }

      if (!mounted) return;
      setState(() {
        _selectedFileName = fileName;
        _selectedFilePath = filePath;
        _selectedFileBytes = bytes;
        _imageError = null;
      });
    } on MissingPluginException catch (e) {
      debugPrint('Image picker plugin not registered: $e');
      if (!mounted) return;
      setState(
        () => _imageError = ModelConstants.imagePickerRebuildError,
      );
    } catch (e) {
      debugPrint('Image pick error: $e');
      if (!mounted) return;
      setState(() => _imageError = ModelConstants.imagePickFailedError);
    }
  }

  void _clearImage() {
    setState(() {
      _selectedFileName = null;
      _selectedFilePath = null;
      _selectedFileBytes = null;
      _imageError = null;
    });
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  InputDecoration _dialogInputDecoration(
    String label, {
    IconData? prefixIcon,
    String? hintText,
    bool disabled = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 18, color: const Color(0xFF64748B))
          : null,
      labelStyle: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      filled: true,
      fillColor: disabled ? const Color(0xFFF1F5F9) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.model != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.96, end: 1.0),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                alignment: Alignment.bottomCenter,
                child: child,
              );
            },
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Header with Icon Badge & Properly Aligned Title/Subtitle
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.category_rounded,
                              color: AppTheme.primaryBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEdit
                                      ? ModelConstants.editModalTitle
                                      : ModelConstants.addModalTitle,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  ModelConstants.modalSubtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: _isSubmitting
                                ? null
                                : _dismissKeyboardAndPop,
                            icon: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 18,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Color(0xFFE2E8F0), height: 1),
                      const SizedBox(height: 16),
                      if (_submitError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Color(0xFFEF4444),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _submitError!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFB91C1C),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Row 1: Model Name & OEM
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              decoration: _dialogInputDecoration(
                                ModelConstants.modelNameLabel,
                                prefixIcon: Icons.category_outlined,
                                hintText: 'e.g. A920 Pro',
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Model name is required';
                                }
                                if (val.trim().length < 2) {
                                  return 'Must be at least 2 characters';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _oemCtrl,
                              enabled: !isEdit,
                              textCapitalization: TextCapitalization.words,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              decoration: _dialogInputDecoration(
                                ModelConstants.modelOemLabel,
                                prefixIcon:
                                    Icons.precision_manufacturing_outlined,
                                hintText: 'e.g. PAX Technology',
                                disabled: isEdit,
                              ),
                              style: TextStyle(
                                color: isEdit
                                    ? const Color(0xFF64748B)
                                    : const Color(0xFF0F172A),
                              ),
                              validator: isEdit
                                  ? null
                                  : (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Model OEM is required';
                                      }
                                      return null;
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 2: Model Description
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: _dialogInputDecoration(
                          ModelConstants.modelDescLabel,
                          prefixIcon: Icons.description_outlined,
                          hintText:
                              'Enter hardware specifications and features',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Model description is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Row 3: Image Picker Container
                      _ModelImagePickerField(
                        fileName: _selectedFileName,
                        fileBytes: _selectedFileBytes,
                        existingLogoUrl: widget.model?.modelLogoUrl,
                        errorText: _imageError,
                        isEdit: isEdit,
                        onTap: _isSubmitting ? null : _pickImage,
                        onClear: _isSubmitting ? null : _clearImage,
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons (Cancel & Submit)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: _isSubmitting
                                ? null
                                : _dismissKeyboardAndPop,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF475569),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              ModelConstants.cancelBtn,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _isSubmitting
                                ? null
                                : () async {
                                    final formValid =
                                        _formKey.currentState!.validate();
                                    final hasImage = _selectedFileBytes != null ||
                                        (_selectedFilePath?.isNotEmpty ??
                                            false);
                                    if (!isEdit && !hasImage) {
                                      setState(() {
                                        _imageError =
                                            ModelConstants.imageRequiredError;
                                      });
                                    }
                                    if (!formValid || (!isEdit && !hasImage)) {
                                      return;
                                    }

                                    final orig = widget.model;
                                    final nameVal = _nameCtrl.text.trim();
                                    final oemVal = _oemCtrl.text.trim();
                                    final descVal = _descCtrl.text.trim();

                                    final hasTextChanges = orig != null &&
                                        (nameVal != orig.name ||
                                            descVal != orig.description);

                                    if (isEdit &&
                                        !hasTextChanges &&
                                        !hasImage) {
                                      setState(() {
                                        _submitError =
                                            ModelConstants.noChangesError;
                                      });
                                      return;
                                    }

                                    setState(() {
                                      _isSubmitting = true;
                                      _submitError = null;
                                    });

                                    final messenger = ScaffoldMessenger.of(
                                      widget.parentContext,
                                    );
                                    final cubit = widget.parentContext
                                        .read<ModelManagementCubit>();
                                    final response = isEdit
                                        ? await cubit.updateModelRecord(
                                            id: orig!.id,
                                            name: nameVal,
                                            description: descVal,
                                            filePath: _selectedFilePath,
                                            fileBytes: _selectedFileBytes,
                                            fileName: _selectedFileName,
                                          )
                                        : await cubit.createModelRecord(
                                            name: nameVal,
                                            oem: oemVal,
                                            description: descVal,
                                            filePath: _selectedFilePath,
                                            fileBytes: _selectedFileBytes,
                                            fileName: _selectedFileName,
                                          );

                                    if (!mounted) return;
                                    if (!response.isSuccess) {
                                      setState(() {
                                        _isSubmitting = false;
                                        _submitError = response.message.isNotEmpty
                                            ? response.message
                                            : 'Failed to save model';
                                      });
                                      return;
                                    }

                                    _dismissKeyboardAndPop();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                response.message.isNotEmpty
                                                    ? response.message
                                                    : (isEdit
                                                          ? 'Model Details updated successfully'
                                                          : 'Model Details added successfully'),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: const Color(0xFF10B981),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shadowColor: const Color(0xFF2563EB)
                                  .withValues(alpha: 0.3),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting
                                ? const CustomDualRingLoader(
                                    size: 20,
                                    onDarkBackground: true,
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isEdit
                                            ? Icons.save_rounded
                                            : Icons.add_rounded,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        ModelConstants.submitBtn,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Top-Level Animated Model Card Item Widget - NO CHECKBOX
class _AnimatedModelCard extends StatefulWidget {
  final ModelItemModel model;
  final ModelManagementLoaded state;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimatedModelCard({
    required this.model,
    required this.state,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_AnimatedModelCard> createState() => _AnimatedModelCardState();
}

class _AnimatedModelCardState extends State<_AnimatedModelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const List<List<Color>> _modelGradients = [
    [Color(0xFF2563EB), Color(0xFF3B82F6)], // Sapphire Blue
    [Color(0xFF7C3AED), Color(0xFF8B5CF6)], // Royal Purple
    [Color(0xFF059669), Color(0xFF10B981)], // Emerald Green
    [Color(0xFFD97706), Color(0xFFF59E0B)], // Amber Gold
    [Color(0xFF4F46E5), Color(0xFF6366F1)], // Deep Indigo
    [Color(0xFF0284C7), Color(0xFF38BDF8)], // Sky Cyan
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + (widget.index % 5) * 60),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modelItem = widget.model;
    final state = widget.state;
    final visibleCols = state.visibleColumns;

    final showName = visibleCols.contains('Model Name');
    final showOem = visibleCols.contains('OEM');
    final showDesc = visibleCols.contains('Description');
    final showCreatedDate = visibleCols.contains('Created Date');

    final hashVal = modelItem.name.isNotEmpty
        ? modelItem.name.hashCode.abs()
        : widget.index;
    final gradientColors = _modelGradients[hashVal % _modelGradients.length];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: gradientColors.first, width: 4),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _ModelCardAvatar(
                        logoUrl: modelItem.modelLogoUrl,
                        gradientColors: gradientColors,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (showName)
                              Text(
                                modelItem.name.isNotEmpty
                                    ? modelItem.name
                                    : '-',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            if (showOem && modelItem.oem.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Text(
                                  '${ModelConstants.oemPrefix}${modelItem.oem}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (showDesc && modelItem.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      modelItem.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                  const Divider(color: Color(0xFFF1F5F9), height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (showCreatedDate) ...[
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              modelItem.formattedCreatedDate,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          _CardActionChip(
                            icon: Icons.edit_note_rounded,
                            label: ModelConstants.editLabel,
                            color: AppTheme.primaryBlue,
                            backgroundColor: const Color(0xFFEFF6FF),
                            borderColor: const Color(0xFFBFDBFE),
                            onTap: widget.onEdit,
                          ),
                          const SizedBox(width: 6),
                          _CardActionChip(
                            icon: Icons.delete_outline_rounded,
                            label: ModelConstants.deleteLabel,
                            color: const Color(0xFFEF4444),
                            backgroundColor: const Color(0xFFFEF2F2),
                            borderColor: const Color(0xFFFECACA),
                            onTap: widget.onDelete,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool outlined;
  final VoidCallback? onTap;

  const _CompactActionButton({
    required this.icon,
    required this.label,
    required this.outlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = outlined ? AppTheme.primaryBlue : Colors.white;
    return Material(
      color: outlined ? Colors.white : AppTheme.primaryBlue,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: outlined ? Border.all(color: AppTheme.primaryBlue) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _CardActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelImagePickerField extends StatelessWidget {
  final String? fileName;
  final Uint8List? fileBytes;
  final String? existingLogoUrl;
  final String? errorText;
  final bool isEdit;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  const _ModelImagePickerField({
    required this.fileName,
    required this.fileBytes,
    this.existingLogoUrl,
    required this.errorText,
    required this.isEdit,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasNewFile = fileName != null && fileName!.isNotEmpty;
    final hasExistingUrl =
        existingLogoUrl != null && existingLogoUrl!.trim().isNotEmpty;
    final borderColor = errorText != null
        ? const Color(0xFFEF4444)
        : (hasNewFile ? AppTheme.primaryBlue : const Color(0xFFCBD5E1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                if (fileBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      fileBytes!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  )
                else if (hasExistingUrl)
                  ModelLogoThumbnail(
                    url: existingLogoUrl!.trim(),
                    fallback: const _UploadPlaceholderIcon(),
                  )
                else
                  const _UploadPlaceholderIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasNewFile
                            ? fileName!
                            : (hasExistingUrl
                                ? ModelConstants.currentModelLogo
                                : ModelConstants.chooseImageBtn),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: hasNewFile || hasExistingUrl
                              ? AppTheme.primaryBlue
                              : const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEdit
                            ? ModelConstants.imagePickerEditSubtext
                            : ModelConstants.imagePickerSubtext,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasNewFile)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF64748B),
                    ),
                    onPressed: onClear,
                  ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFFEF4444),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _UploadPlaceholderIcon extends StatelessWidget {
  const _UploadPlaceholderIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.cloud_upload_rounded,
        color: AppTheme.primaryBlue,
        size: 20,
      ),
    );
  }
}

class _ModelCardAvatar extends StatelessWidget {
  final String logoUrl;
  final List<Color> gradientColors;

  const _ModelCardAvatar({
    required this.logoUrl,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(
        Icons.point_of_sale_rounded,
        color: Colors.white,
        size: 19,
      ),
    );

    if (logoUrl.trim().isEmpty) return fallback;
    return ModelLogoThumbnail(
      url: logoUrl.trim(),
      size: 38,
      fallback: fallback,
    );
  }
}
