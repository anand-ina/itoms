import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../constants/acquirers_constants.dart';
import '../../data/models/acquirer_item_model.dart';
import '../../data/repositories/acquirers_repository.dart';
import '../cubit/acquirers_cubit.dart';
import '../cubit/acquirers_state.dart';

class AcquirersScreen extends StatelessWidget {
  const AcquirersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AcquirersRepository(apiClient: ApiClient());

    return BlocProvider<AcquirersCubit>(
      create: (_) => AcquirersCubit(repository: repository)..fetchAcquirers(),
      child: const _AcquirersView(),
    );
  }
}

class _AcquirersView extends StatefulWidget {
  const _AcquirersView();

  @override
  State<_AcquirersView> createState() => _AcquirersViewState();
}

class _AcquirersViewState extends State<_AcquirersView> {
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
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 250) {
      context.read<AcquirersCubit>().loadMoreAcquirers();
    }
  }

  void _showAddEditAcquirerDialog(BuildContext parentContext, {AcquirerItemModel? acquirer}) {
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
      builder: (_) => _AddEditAcquirerDialogContent(
        parentContext: parentContext,
        acquirer: acquirer,
      ),
    );
  }

  void _showVisibleColumnsDialog(BuildContext parentContext, AcquirersLoaded state) {
    final cubit = parentContext.read<AcquirersCubit>();

    showModalBottomSheet<void>(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<AcquirersCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is AcquirersLoaded
                  ? cubit.state as AcquirersLoaded
                  : state;

              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            AcquirersConstants.visibleColumnsTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2A2F3B),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Color(0xFF6B7385)),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const Divider(),
                      CheckboxListTile(
                        title: const Text(
                          AcquirersConstants.acquirerNameColumn,
                          style: TextStyle(fontSize: 14),
                        ),
                        value: currentState.showAcquirerName,
                        activeColor: const Color(0xFF1090F0),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(showAcquirerName: val);
                          setModalState(() {});
                        },
                      ),
                      CheckboxListTile(
                        title: const Text(
                          AcquirersConstants.acquirerConnectionColumn,
                          style: TextStyle(fontSize: 14),
                        ),
                        value: currentState.showAcquirerConnection,
                        activeColor: const Color(0xFF1090F0),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(showAcquirerConnection: val);
                          setModalState(() {});
                        },
                      ),
                      CheckboxListTile(
                        title: const Text(
                          AcquirersConstants.createdDateColumn,
                          style: TextStyle(fontSize: 14),
                        ),
                        value: currentState.showCreatedDate,
                        activeColor: const Color(0xFF1090F0),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(showCreatedDate: val);
                          setModalState(() {});
                        },
                      ),
                      CheckboxListTile(
                        title: const Text(
                          AcquirersConstants.editColumn,
                          style: TextStyle(fontSize: 14),
                        ),
                        value: currentState.showEdit,
                        activeColor: const Color(0xFF1090F0),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(showEdit: val);
                          setModalState(() {});
                        },
                      ),
                      CheckboxListTile(
                        title: const Text(
                          AcquirersConstants.deleteColumn,
                          style: TextStyle(fontSize: 14),
                        ),
                        value: currentState.showDelete,
                        activeColor: const Color(0xFF1090F0),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(showDelete: val);
                          setModalState(() {});
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(BuildContext parentContext, AcquirerItemModel acquirer) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 24),
                    SizedBox(width: 8),
                    Text(
                      AcquirersConstants.deleteDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2A2F3B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  AcquirersConstants.deleteDialogMessage,
                  style: TextStyle(fontSize: 14, color: Color(0xFF6B7385)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2A2F3B),
                        side: const BorderSide(color: Color(0xFFC3C8D3)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(AcquirersConstants.cancelBtn),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final success =
                            await parentContext.read<AcquirersCubit>().deleteAcquirerRecord(acquirer.id);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Acquirer deleted successfully'
                                    : 'Failed to delete acquirer',
                              ),
                              backgroundColor: success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(AcquirersConstants.deleteBtn),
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

  void _showUploadAcquirersDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFF6F7F9),
          surfaceTintColor: const Color(0xFFF6F7F9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                            color: const Color(0xFF1090F0).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.cloud_upload_rounded,
                            color: Color(0xFF1090F0),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload Acquirers',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF181B24),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Import acquirer batch records (.xlsx)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7385),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 18, color: Color(0xFF6B7385)),
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFDDE0E7), height: 1),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFC3C8D3), style: BorderStyle.solid),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.cloud_upload_outlined, size: 42, color: Color(0xFF1090F0)),
                      SizedBox(height: 10),
                      Text(
                        'Upload File',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2A2F3B),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Click to choose file (only .xlsx file)',
                        style: TextStyle(fontSize: 12, color: Color(0xFF6B7385)),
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
                      foregroundColor: const Color(0xFF3E4453),
                      side: const BorderSide(color: Color(0xFFC3C8D3)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(AcquirersConstants.cancelBtn, style: TextStyle(fontWeight: FontWeight.w600)),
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
      currentRoute: AppRoutes.acquirer,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumbs (matching web)
          const Row(
            children: [
              Text(
                AcquirersConstants.breadcrumbParent,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.primaryBlueDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 16, color: AppTheme.chevronColor),
              SizedBox(width: 4),
              Text(
                AcquirersConstants.breadcrumbChild,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Action Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AcquirersConstants.pageTitle,
                      style: AppTheme.headingStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textHeading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Manage payment processor connections and gateways',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search Bar with Visible Columns Filter Button
          BlocBuilder<AcquirersCubit, AcquirersState>(
            builder: (context, state) {
              return Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDE0E7)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF181B24).withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.only(left: 14, right: 4),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 20, color: Color(0xFF6B7385)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          context.read<AcquirersCubit>().searchAcquirers(val);
                        },
                        decoration: const InputDecoration(
                          hintText: AcquirersConstants.searchHint,
                          hintStyle: TextStyle(color: Color(0xFF9199A9), fontSize: 13),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 13, color: Color(0xFF2A2F3B)),
                      ),
                    ),
                    IconButton(
                      tooltip: AcquirersConstants.visibleColumnsTitle,
                      icon: const Icon(Icons.tune_rounded, size: 20, color: Color(0xFF1090F0)),
                      onPressed: () {
                        if (state is AcquirersLoaded) {
                          _showVisibleColumnsDialog(context, state);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Action Cards (Upload Acquirers & Add Acquirer)
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 86,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDDE0E7)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF181B24).withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => _showUploadAcquirersDialog(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.cloud_upload_outlined, size: 24, color: Color(0xFF1090F0)),
                        SizedBox(height: 6),
                        Text(
                          AcquirersConstants.uploadBtn,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1090F0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  height: 86,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1090F0), Color(0xFF0B6FC4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1090F0).withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => _showAddEditAcquirerDialog(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_circle_outline_rounded, size: 24, color: Colors.white),
                        SizedBox(height: 6),
                        Text(
                          AcquirersConstants.addBtn,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Acquirers Cards List
          BlocBuilder<AcquirersCubit, AcquirersState>(
            builder: (context, state) {
              if (state is AcquirersLoading || state is AcquirersInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(message: 'Loading acquirers...'),
                );
              } else if (state is AcquirersError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
                        const SizedBox(height: 16),
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.read<AcquirersCubit>().fetchAcquirers(),
                          child: const Text(AcquirersConstants.btnRetry),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is AcquirersLoaded) {
                if (state.displayedAcquirers.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDDE0E7)),
                    ),
                    child: const Text(
                      'No acquirers found.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7385)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.displayedAcquirers.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    if (index == state.displayedAcquirers.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CustomDualRingLoader(size: 36)),
                      );
                    }

                    final acquirer = state.displayedAcquirers[index];

                    return _AnimatedAcquirerCard(
                      acquirer: acquirer,
                      state: state,
                      index: index,
                      onEdit: () => _showAddEditAcquirerDialog(context, acquirer: acquirer),
                      onDelete: () => _showDeleteConfirmationDialog(context, acquirer),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// Top-Level Add / Edit Acquirer Dialog Content
class _AddEditAcquirerDialogContent extends StatefulWidget {
  final BuildContext parentContext;
  final AcquirerItemModel? acquirer;

  const _AddEditAcquirerDialogContent({
    required this.parentContext,
    this.acquirer,
  });

  @override
  State<_AddEditAcquirerDialogContent> createState() => _AddEditAcquirerDialogContentState();
}

class _AddEditAcquirerDialogContentState extends State<_AddEditAcquirerDialogContent> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _idCtrl;
  late final TextEditingController _connectionCtrl;
  late final TextEditingController _requesterIdCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _countryCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCodeCtrl;
  late final TextEditingController _pinCodeCtrl;

  bool _isSubmitting = false;
  bool _hasChanges = false;

  late final String _initialConnection;
  late final String _initialRequesterId;
  late final String _initialAddress;
  late final String _initialCountry;
  late final String _initialCity;
  late final String _initialStateCode;
  late final String _initialPinCode;

  @override
  void initState() {
    super.initState();
    final acq = widget.acquirer;
    _nameCtrl = TextEditingController(text: acq?.ppName ?? '');
    _idCtrl = TextEditingController(text: acq?.ppId.toString() ?? '');
    _connectionCtrl = TextEditingController(text: acq?.ppBaseUrl ?? '');
    _requesterIdCtrl = TextEditingController(text: acq?.ppMwRequesterId ?? '');
    _addressCtrl = TextEditingController(text: acq?.address ?? '');
    _countryCtrl = TextEditingController(text: acq?.country ?? '');
    _cityCtrl = TextEditingController(text: acq?.city ?? '');
    _stateCodeCtrl = TextEditingController(text: acq?.state ?? '');
    _pinCodeCtrl = TextEditingController(text: acq?.pinCode ?? '');

    _initialConnection = _connectionCtrl.text;
    _initialRequesterId = _requesterIdCtrl.text;
    _initialAddress = _addressCtrl.text;
    _initialCountry = _countryCtrl.text;
    _initialCity = _cityCtrl.text;
    _initialStateCode = _stateCodeCtrl.text;
    _initialPinCode = _pinCodeCtrl.text;

    if (acq != null) {
      for (final ctrl in [
        _connectionCtrl,
        _requesterIdCtrl,
        _addressCtrl,
        _countryCtrl,
        _cityCtrl,
        _stateCodeCtrl,
        _pinCodeCtrl,
      ]) {
        ctrl.addListener(_onFieldChanged);
      }
    }
  }

  void _onFieldChanged() {
    final changed = _connectionCtrl.text != _initialConnection ||
        _requesterIdCtrl.text != _initialRequesterId ||
        _addressCtrl.text != _initialAddress ||
        _countryCtrl.text != _initialCountry ||
        _cityCtrl.text != _initialCity ||
        _stateCodeCtrl.text != _initialStateCode ||
        _pinCodeCtrl.text != _initialPinCode;
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  @override
  void dispose() {
    for (final ctrl in [
      _connectionCtrl,
      _requesterIdCtrl,
      _addressCtrl,
      _countryCtrl,
      _cityCtrl,
      _stateCodeCtrl,
      _pinCodeCtrl,
    ]) {
      ctrl.removeListener(_onFieldChanged);
    }
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _connectionCtrl.dispose();
    _requesterIdCtrl.dispose();
    _addressCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _stateCodeCtrl.dispose();
    _pinCodeCtrl.dispose();
    super.dispose();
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
      isDense: true,
      errorMaxLines: 2,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFF6B7385)) : null,
      labelStyle: const TextStyle(color: AppTheme.textBody, fontSize: 13, fontWeight: FontWeight.w600),
      hintStyle: const TextStyle(color: AppTheme.textPlaceholder, fontSize: 12.5, fontWeight: FontWeight.w400),
      filled: true,
      fillColor: disabled ? AppTheme.backgroundColor : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.primaryBlueFocus, width: 1.5),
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
    final isEdit = widget.acquirer != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.88;
    final canSubmit = !_isSubmitting && (!isEdit || _hasChanges);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.96, end: 1.0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, scale, sheetChild) {
            return Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: sheetChild,
            );
          },
          child: Container(
            constraints: BoxConstraints(maxWidth: 560, maxHeight: maxSheetHeight),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7F9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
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
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC3C8D3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1090F0).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: Color(0xFF1090F0),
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
                                      ? AcquirersConstants.editModalTitle
                                      : AcquirersConstants.addModalTitle,
                                  style: AppTheme.modalTitleStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textHeading,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  AcquirersConstants.modalSubtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                            icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7385)),
                          ),
                        ],
                      ),
                      const Divider(color: Color(0xFFDDE0E7), height: 22),

                      // Row 1: Acquirer Name * & Acquirer ID * (read-only on edit)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nameCtrl,
                              enabled: !isEdit,
                              textCapitalization: TextCapitalization.words,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: TextStyle(
                                fontSize: 13,
                                color: isEdit ? const Color(0xFF6B7385) : const Color(0xFF181B24),
                              ),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.nameLabel,
                                prefixIcon: Icons.account_balance_outlined,
                                hintText: AcquirersConstants.hintName,
                                disabled: isEdit,
                              ),
                              validator: isEdit
                                  ? null
                                  : (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Acquirer name is required';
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
                              controller: _idCtrl,
                              enabled: !isEdit,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(8),
                              ],
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: TextStyle(
                                fontSize: 13,
                                color: isEdit ? const Color(0xFF6B7385) : const Color(0xFF181B24),
                              ),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.idLabel,
                                prefixIcon: Icons.fingerprint_rounded,
                                hintText: AcquirersConstants.hintId,
                                disabled: isEdit,
                              ),
                              validator: isEdit
                                  ? null
                                  : (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Acquirer ID is required';
                                      }
                                      if (int.tryParse(val.trim()) == null) {
                                        return 'Enter valid numeric ID';
                                      }
                                      return null;
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 2: Acquirer Connection * & Requester ID *
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _connectionCtrl,
                              keyboardType: TextInputType.url,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.connectionLabel,
                                prefixIcon: Icons.link_rounded,
                                hintText: AcquirersConstants.hintConnection,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Connection URL is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _requesterIdCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(36),
                              ],
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.requesterIdLabel,
                                prefixIcon: Icons.badge_outlined,
                                hintText: AcquirersConstants.hintRequesterId,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Requester ID is required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 3: Address * (full width)
                      TextFormField(
                        controller: _addressCtrl,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                        decoration: _dialogInputDecoration(
                          AcquirersConstants.addressLabel,
                          prefixIcon: Icons.location_on_outlined,
                          hintText: AcquirersConstants.hintAddress,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Address is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Row 4: Country * & City *
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _countryCtrl,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.countryLabel,
                                prefixIcon: Icons.public_rounded,
                                hintText: AcquirersConstants.hintCountry,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Country is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _cityCtrl,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.cityLabel,
                                prefixIcon: Icons.location_city_rounded,
                                hintText: AcquirersConstants.hintCity,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'City is required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 5: State Code * & Pin Code *
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _stateCodeCtrl,
                              textCapitalization: TextCapitalization.characters,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(2),
                              ],
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.stateCodeLabel,
                                prefixIcon: Icons.map_outlined,
                                hintText: AcquirersConstants.hintStateCode,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'State code is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pinCodeCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                              decoration: _dialogInputDecoration(
                                AcquirersConstants.pinCodeLabel,
                                prefixIcon: Icons.pin_drop_outlined,
                                hintText: AcquirersConstants.hintPinCode,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Pin code is required';
                                }
                                if (val.trim().length != 6) {
                                  return 'Enter 6-digit pin code';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Action Buttons (Cancel & Save changes / Add acquirer)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF3E4453),
                              side: const BorderSide(color: Color(0xFFC3C8D3)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              AcquirersConstants.cancelBtn,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: !canSubmit
                                ? null
                                : () async {
                                    if (!_formKey.currentState!.validate()) return;
                                    final messenger = ScaffoldMessenger.of(widget.parentContext);
                                    final cubit = widget.parentContext.read<AcquirersCubit>();
                                    setState(() => _isSubmitting = true);

                                    final parsedPpId = isEdit
                                        ? widget.acquirer!.ppId
                                        : (int.tryParse(_idCtrl.text.trim()) ?? _idCtrl.text.trim());
                                    final payload = {
                                      'ppName': isEdit ? widget.acquirer!.ppName : _nameCtrl.text.trim(),
                                      'ppBaseUrl': _connectionCtrl.text.trim(),
                                      'ppId': parsedPpId,
                                      'ppMwRequesterId': _requesterIdCtrl.text.trim(),
                                      'serviceDataProtocol': widget.acquirer?.serviceDataProtocol ?? 'JSON',
                                      'serviceAuthType': widget.acquirer?.serviceAuthType ?? 'JWT',
                                      'serviceAuthEnabled': widget.acquirer?.serviceAuthEnabled ?? true,
                                      'connectivityType': widget.acquirer?.connectivityType ?? 'MTLS',
                                      'pinTransRequired': widget.acquirer?.pinTransRequired ?? 3,
                                      'dataEncRequired': widget.acquirer?.dataEncRequired ?? 3,
                                      'macCheckRequired': widget.acquirer?.macCheckRequired ?? 0,
                                      'address': _addressCtrl.text.trim(),
                                      'city': _cityCtrl.text.trim(),
                                      'state': _stateCodeCtrl.text.trim(),
                                      'country': _countryCtrl.text.trim(),
                                      'pinCode': _pinCodeCtrl.text.trim(),
                                    };

                                    final success = isEdit
                                        ? await cubit.updateAcquirerDetails(widget.acquirer!.id, payload)
                                        : await cubit.createAcquirer(payload);

                                    if (!mounted) return;
                                    _dismissKeyboardAndPop();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(
                                              success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                success
                                                    ? (isEdit
                                                        ? 'Acquirer Details updated successfully'
                                                        : 'Acquirer added successfully')
                                                    : 'Failed to save acquirer',
                                                style: const TextStyle(fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: success
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFEF4444),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1090F0),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFF93C5FD),
                              disabledForegroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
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
                                      Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        isEdit
                                            ? AcquirersConstants.saveChangesBtn
                                            : AcquirersConstants.addSubmitBtn,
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

// Top-Level Animated Acquirer Card Item Widget (Banking Institution Style)
class _AnimatedAcquirerCard extends StatefulWidget {
  final AcquirerItemModel acquirer;
  final AcquirersLoaded state;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimatedAcquirerCard({
    required this.acquirer,
    required this.state,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_AnimatedAcquirerCard> createState() => _AnimatedAcquirerCardState();
}

class _AnimatedAcquirerCardState extends State<_AnimatedAcquirerCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const List<List<Color>> _bankingGradients = [
    [Color(0xFF1E3A8A), Color(0xFF1090F0)], // Sapphire Blue
    [Color(0xFF064E3B), Color(0xFF059669)], // Emerald Wealth
    [Color(0xFF581C87), Color(0xFF7C3AED)], // Royal Purple
    [Color(0xFF78350F), Color(0xFFD97706)], // Premium Gold
    [Color(0xFF181B24), Color(0xFF334155)], // Midnight Navy
    [Color(0xFF881337), Color(0xFFE11D48)], // Crimson Reserve
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + (widget.index % 5) * 60),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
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

  String _getBankInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'BK';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final acquirer = widget.acquirer;
    final state = widget.state;
    final initials = _getBankInitials(acquirer.ppName);
    final hashVal = acquirer.ppName.isNotEmpty ? acquirer.ppName.hashCode.abs() : widget.index;
    final gradientColors = _bankingGradients[hashVal % _bankingGradients.length];
    final showActions = state.showEdit || state.showDelete;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDDE0E7), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF181B24).withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Left Banking Accent Strip
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradientColors,
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Header Row: Bank Avatar, Name, Tags & Actions
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bank Avatar Circle with Initials
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: gradientColors,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: gradientColors.first.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Bank Name & Metadata Tags
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (state.showAcquirerName) ...[
                                    Text(
                                      acquirer.ppName.isNotEmpty ? acquirer.ppName : 'Bank Institution',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF181B24),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (acquirer.ppMwRequesterId.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEEF7FF),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: const Color(0xFFD9EDFF)),
                                          ),
                                          child: Text(
                                            'ID: ${acquirer.ppMwRequesterId}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF1090F0),
                                            ),
                                          ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: const Color(0xFFA7F3D0)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF059669)),
                                            SizedBox(width: 3),
                                            Text(
                                              'Active Gateway',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF059669),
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
                          ],
                        ),

                        // Secure Financial Endpoint Container
                        if (state.showAcquirerConnection) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFDDE0E7)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.lock_outline_rounded, size: 15, color: Color(0xFF1090F0)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    acquirer.ppBaseUrl.isNotEmpty ? acquirer.ppBaseUrl : 'No Base URL configured',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF1090F0),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),

                        const Divider(color: Color(0xFFECEEF2), height: 1),
                        const SizedBox(height: 10),

                        // Bottom Row: Location/Date & Explicit Action Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Location & Date Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF6B7385)),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          '${acquirer.city}, ${acquirer.country}'.trim().replaceAll(RegExp(r'^,\s*|,\s*$'), '').isNotEmpty
                                              ? '${acquirer.city}, ${acquirer.country}'.trim().replaceAll(RegExp(r'^,\s*|,\s*$'), '')
                                              : 'Global Gateway',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF3E4453),
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (state.showCreatedDate) ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, size: 12, color: Color(0xFF9199A9)),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            acquirer.formattedEnteredDate,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF6B7385),
                                              fontWeight: FontWeight.w400,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Explicit Financial Action Buttons (Edit & Delete)
                            if (showActions) ...[
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (state.showEdit)
                                    InkWell(
                                      onTap: widget.onEdit,
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEEF7FF),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFD9EDFF)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Icon(Icons.edit_note_rounded, size: 16, color: Color(0xFF1090F0)),
                                            SizedBox(width: 4),
                                            Text(
                                              'Edit',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1090F0),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (state.showEdit && state.showDelete)
                                    const SizedBox(width: 8),
                                  if (state.showDelete)
                                    InkWell(
                                      onTap: widget.onDelete,
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFFECACA)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
                                            SizedBox(width: 4),
                                            Text(
                                              'Delete',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFEF4444),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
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
