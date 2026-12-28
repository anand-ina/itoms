class DeviceConstants {
  static const String pageTitle = 'Device Management';
  static const String pageSubtitle =
      'Manage POS terminal devices, status, and merchant assignments';
  static const String breadcrumbText = 'Device Management > Devices';
  static const String breadcrumbParent = 'Device Management';
  static const String breadcrumbChild = 'Devices';

  static const String searchHint = 'Search across all fields.';
  static const String deleteBtn = 'Delete';
  static const String blockUnblockBtn = 'Block or Unblock';
  static const String uploadBtn = 'Upload Devices';
  static const String addBtn = 'Add Device';
  static const String loadingDevices = 'Loading devices...';
  static const String noRecordsFound = 'No device records found.';
  static const String editLabel = 'Edit';
  static const String swapLabel = 'Swap';
  static const String tidPrefix = 'TID: ';
  static const String clearSelectionLabel = 'Clear';
  static String selectedCountLabel(int count) => '$count selected';

  static const String blockStatusLabel = 'Block Status';

  // Modal Titles & Field Labels
  static const String addModalTitle = 'Add Device';
  static const String editModalTitle = 'Edit Device';
  static const String modalSubtitle =
      'Configure POS terminal hardware and merchant mapping';
  static const String swapModalTitle = 'Swap Device';
  static const String swapModalSubtitle =
      'Update serial number or 8-digit terminal ID to swap device';
  static const String swapEmptyFieldsError =
      'Serial Number and Terminal ID cannot be empty.';
  static const String swapTerminalLengthError =
      'Terminal ID must contain exactly 8 digits.';
  static const String swapSuccessDefault = 'Device swapped successfully';
  static const String swapFailedDefault = 'Failed to swap device';
  static const String serialTitle = 'SERIAL NUMBER';
  static const String tidShortLabel = 'TID';
  static const String modelShortLabel = 'Model';
  static const String merchantShortLabel = 'Merchant';
  static const String serialNumberLabel = 'Serial Number *';
  static const String terminalIdLabel = 'Terminal ID *';
  static const String acquirerLabel = 'Acquirer';
  static const String merchantLabel = 'Merchant *';
  static const String storeLabel = 'Store *';
  static const String deviceModelLabel = 'Device Model';
  static const String selectAcquirerTitle = 'Select Acquirer';
  static const String selectMerchantTitle = 'Select Merchant';
  static const String selectStoreTitle = 'Select Store';
  static const String selectModelTitle = 'Select Device Model';
  static const String selectMerchantFirstHint = 'Select merchant first';
  static const String loadingStoresHint = 'Loading stores...';
  static const String searchOptionsHint = 'Search...';
  static const String noOptionsFound = 'No options found.';
  static const String deviceCreatedSuccess = 'Device is added Successfully';
  static const String deviceUpdatedSuccess = 'Device details updated successfully';
  static const String deviceSaveFailed = 'Failed to save device';

  // Dialog Titles & Messages
  static const String blockDialogTitle = 'Device Status!';
  static const String blockDialogMessage = 'Are you sure you want to proceed with blocking this device?';
  static const String unblockDialogMessage = 'Are you sure you want to proceed with unblocking this device?';
  static const String deleteDialogTitle = 'Delete Device !';
  static const String deleteDialogMessage = 'Are you sure you want to Delete this Device?';
  static const String deleteDevicesDialogTitle = 'Delete Devices!';
  static String deleteDevicesDialogMessage(int count) =>
      'Are you sure you want to delete $count selected devices? If you have any scheduled records, those will also be deleted.';
  static const String swapDeviceValidationText =
      'During a device swap, the serial number or terminal ID must be updated.';

  static const String visibleColumnsTitle = 'Visible Columns';
  static const String selectAllOption = 'Select';

  static const String cancelBtn = 'Cancel';
  static const String submitBtn = 'Submit';
  static const String confirmBtn = 'Confirm';

  // Additional Button & Message Constants
  static const String btnBlock = 'Block';
  static const String btnUnblock = 'Unblock';
  static const String btnRetry = 'Retry';
  static const String selectDeviceToDelete = 'Please select at least one device to delete.';
  static const String selectDeviceToBlock = 'Please select at least one device to block or unblock.';
  static const String hintSerialNumber = 'e.g. SN98827391';
  static const String hintTerminalId = '8-digit TID';
  static const String noDevicesFound = 'No devices found.';
}
