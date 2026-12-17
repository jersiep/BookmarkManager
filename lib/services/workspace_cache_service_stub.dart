import '../models/auth_user.dart';
import 'workspace_cache_models.dart';

class WorkspaceCacheService {
  const WorkspaceCacheService({Future<Object?> Function()? cacheDirectoryResolver});

  Future<CachedWorkspaceSnapshot?> load(AuthUser user) async => null;

  Future<void> save(CachedWorkspaceSnapshot snapshot) async {}

  Future<void> clear(String userId) async {}
}
