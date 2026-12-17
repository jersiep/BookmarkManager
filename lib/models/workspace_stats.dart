class WorkspaceStats {
  const WorkspaceStats({
    required this.collectionCount,
    required this.totalItemCount,
    required this.visibleItemCount,
    this.oldestDate,
    this.newestDate,
  });

  final int collectionCount;
  final int totalItemCount;
  final int visibleItemCount;
  final DateTime? oldestDate;
  final DateTime? newestDate;
}
