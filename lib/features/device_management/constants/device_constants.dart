class DeviceConstants {
  static const String pageTitle = 'Device Management';
  static const String breadcrumbText = 'Device Management > Devices';
  static const String breadcrumbParent = 'Device Management';
  static const String breadcrumbChild = 'Devices';

  static const String searchHint = 'Search across all fields.';
  static const String deleteBtn = 'Delete';
  static const String blockUnblockBtn = 'Block or Unblock';
  static const String uploadBtn = 'Upload Devices';
  static const String addBtn = 'Add Device';

  static const String blockStatusLabel = 'Block Status';

  // Modal Titles & Field Labels
  static const String addModalTitle = 'Add Device';
  static const String editModalTitle = 'Edit Device';
  static const String swapModalTitle = 'Swap Device';
  static const String serialNumberLabel = 'Serial Number *';
  static const String terminalIdLabel = 'Terminal ID *';
  static const String acquirerLabel = 'Acquirer';
  static const String merchantLabel = 'Merchant *';
  static const String storeLabel = 'Store *';
  static const String deviceModelLabel = 'Device Model';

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
