class PackageFileDetailModel {
  final String fileId;
  final String fileName;
  final String sha256;
  final String fileUrl;
  final String extensionType;
  final double fileSizeInMB;

  PackageFileDetailModel({
    required this.fileId,
    required this.fileName,
    required this.sha256,
    required this.fileUrl,
    required this.extensionType,
    required this.fileSizeInMB,
  });

  factory PackageFileDetailModel.fromJson(Map<String, dynamic> json) {
    return PackageFileDetailModel(
      fileId: json['fileId'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      sha256: json['sha256'] as String? ?? '',
      fileUrl: json['fileUrl'] as String? ?? '',
      extensionType: json['extensionType'] as String? ?? '',
      fileSizeInMB: (json['fileSizeInMB'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PackageFileItemModel {
  final String id;
  final String merchantId;
  final String fileType;
  final List<PackageFileDetailModel> filesDataList;
  final int createdTs;
  final int updatedTs;

  PackageFileItemModel({
    required this.id,
    required this.merchantId,
    required this.fileType,
    required this.filesDataList,
    required this.createdTs,
    required this.updatedTs,
  });

  factory PackageFileItemModel.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['filesDataList'];
    final List<PackageFileDetailModel> files = [];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map<String, dynamic>) {
          files.add(PackageFileDetailModel.fromJson(f));
        }
      }
    }

    return PackageFileItemModel(
      id: json['id'] as String? ?? '',
      merchantId: json['merchantId'] as String? ?? '',
      fileType: json['fileType'] as String? ?? '',
      filesDataList: files,
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
    );
  }
}
