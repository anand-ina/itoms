class MerchantConstants {
  // Titles & Headers
  static const String pageTitle = 'Administration';
  static const String breadcrumb = 'Administration > Merchant Management';
  static const String merchantsHeader = 'Merchants';
  static const String searchPlaceholder = 'Search Merchants...';
  static const String merchantInformationHeader = 'Merchant Information';

  // Sub-tabs
  static const String tabOverview = 'Overview';
  static const String tabStores = 'Stores';
  static const String tabTerminal = 'Terminal';
  static const String tabParameters = 'Parameters';
  static const String tabConfigFiles = 'Config Files';
  static const String tabPackageFiles = 'Package Files';
  static const String tabRKI = 'RKI';
  static const String tabScheduleParameters = 'Schedule Parameters';
  static const String tabScheduleConfigFiles = 'Schedule Config Files';
  static const String tabSchedulePackageFiles = 'Schedule Package Files';
  static const String tabScheduleRKI = 'Schedule RKI';

  // Labels
  static const String labelMerchant = 'Merchant';
  static const String labelMaxDeviceCount = 'Max Device Count';
  static const String labelAvailableDeviceCount = 'Available Device Count';
  static const String labelMaxRkiCount = 'Max Rki Count';
  static const String labelAvailableRkiCount = 'Available Rki Count';
  static const String labelStoreCount = 'Store';
  static const String labelTerminalCount = 'Terminal';
  static const String labelCount = 'Count';
  static const String labelCreationDate = 'Creation Date';
  static const String labelUpdateDate = 'Update Date';

  // Empty & Loading States
  static const String noMerchantsFound = 'No merchants found.';
  static const String noStoresFound = 'No associated stores found.';
  static const String selectMerchantPrompt = 'Select a merchant to view details.';

  // Add / Edit Merchant Dialog Labels
  static const String addMerchantTitle = 'Add New Merchant';
  static const String editMerchantTitle = 'Edit Merchant';
  static const String addMerchantSubtitle = 'Enter merchant details to create a new merchant.';
  static const String editMerchantSubtitle = 'Update contact details and MFA requirement.';
  static const String labelMerchantNameInput = 'Merchant Name *';
  static const String labelMerchantNameReadOnly = 'Merchant Name';
  static const String labelMerchantIdInput = 'Merchant Id *';
  static const String labelMerchantIdReadOnly = 'Merchant Id';
  static const String labelMerchantEmailInput = 'Merchant Email *';
  static const String labelMerchantPhoneInput = 'Merchant Phone *';
  static const String labelContactNameInput = 'Contact Name *';
  static const String labelMfaRequiredInput = 'MFA Required *';
  static const String labelMaxDeviceCountInput = 'Max Device Count *';
  static const String labelMaxRkiCountInput = 'Max RKI Count *';
  static const String hintMerchantName = 'Example: ABC_Store or Reliance Trends';
  static const String hintMerchantId = 'Enter 15-digit merchant ID';
  static const String hintMerchantEmail = 'Enter email address';
  static const String hintMerchantPhone = 'Enter 10-digit phone number';
  static const String hintContactName = 'Enter contact name';
  static const String hintSelectMfa = 'Select MFA';
  static const String hintMaxDeviceCount = 'Enter device limit';
  static const String hintMaxRkiCount = 'Enter RKI limit';
  static const String btnCancel = 'Cancel';
  static const String btnSubmit = 'Submit';
  static const String btnConfirm = 'Confirm';
  static const String btnUpload = 'Upload';

  // Upload & Delete Merchant Dialogs
  static const String uploadMerchantsTitle = 'Upload Merchants';
  static const String uploadMerchantsSubtitle = 'Import multiple records from an Excel spreadsheet.';
  static const String deleteMerchantTitle = 'Delete Merchant!';
  static const String deleteMerchantMessage = 'Are you sure you want to delete this Merchant?';

  // Update Max RKI Count Dialog
  static const String updateMaxRkiTitle = 'Update Max RKI Count';
  static const String labelCurrentMaxRkiCount = 'Current Max RKI Count';
  static const String labelNewMaxRkiCount = 'New Max RKI Count';

  // Stores Tab
  static const String searchStoresPlaceholder = 'Search stores...';
  static const String btnRefresh = 'Refresh';
  static const String btnAddStore = '+ Add Store';
  static const String labelActivationDate = 'Activation Date';
  static const String statusActive = 'Status: Active';

  // Validations & Messages
  static const String errMerchantIdLength = 'Merchant Id must be exactly 15 digits';
  static const String merchantCreatedSuccess = 'Merchant Created Successfully';

  // Sub-tabs Empty State Messages & Buttons
  static const String noTerminalsFound = 'No Terminals Found';
  static const String btnAddTerminals = 'Add terminals to get started';

  static const String noParametersFound =
      'No Parameter has been configured in this Merchant. Please click below to start Configuring the parameter Template';
  static const String btnDesignParameters = 'Design Parameters';

  static const String noConfigFilesFound =
      'No Config Files has been added in this Merchant. Please click below to start adding configuration files';
  static const String btnAddConfigFiles = 'Add Config Files';

  static const String noPackageFilesFound =
      'No Package Files have been added for this Merchant. Please click below to start adding Files.';
  static const String btnAddPackageFiles = 'Add Package Files';

  static const String noRkiFound =
      'No RKI Keys have been added for this Merchant. Please click below to start adding RKI Keys.';
  static const String btnAddRki = 'Add RKI Keys';

  // Change Device Limit Dialog
  static const String changeDeviceLimitTitle = 'Change device limit';
  static const String labelActiveDevicesNow = 'Active devices now:';
  static const String labelNewDeviceLimit = 'New device limit';
  static const String btnSaveLimit = 'Save Limit';

  // Associated Device Models Section
  static const String associatedDeviceModelsHeader = 'Associated Device Models';
  static const String noAssociatedModels = 'No associated device models found.';

  // Additional Action Labels & Tooltips
  static const String schedulePackageFilesTitle = 'Schedule Package Files';
  static const String btnAddPackageFile = 'Add Package File';
  static const String tooltipDownloadFile = 'Download File';
  static const String labelTransactions = 'TRANSACTIONS:';
  static const String labelCard = 'Card';
  static const String labelUpi = 'UPI';
  static const String tooltipViewAssets = 'View Assets';
  static const String tooltipCopyId = 'Copy ID';
  static const String tooltipConfigure = 'Configure';
  static const String tooltipQuickView = 'Quick View';
  static const String btnLogs = 'Logs';
  static const String btnEdit = 'Edit';
  static const String btnDelete = 'Delete';
  static const String labelHeartBeat = 'Heart Beat';
  static const String labelMaxDevices = 'Max Devices';
  static const String labelActiveDevices = 'Active Devices';
}
