import 'package:permission_handler/permission_handler.dart' as perm;

class AppPermissions {
  // Vérifie et demande la permission de la caméra
  static Future<bool> checkAndRequestCameraPermission() async {
    final status = await perm.Permission.camera.status;
    if (status.isDenied) {
      final result = await perm.Permission.camera.request();
      return result.isGranted;
    } else {
      return status.isGranted;
    }
  }

  // Vérifie et demande la permission de stockage
  static Future<bool> checkAndRequestStoragePermission() async {
    if (await perm.Permission.storage.isRestricted) {
      return false;
    }
    
    final status = await perm.Permission.storage.status;
    if (status.isDenied) {
      final result = await perm.Permission.storage.request();
      return result.isGranted;
    } else {
      return status.isGranted;
    }
  }

  // Vérifie et demande toutes les permissions nécessaires
  static Future<Map<perm.Permission, perm.PermissionStatus>> requestAllPermissions() async {
    final permissions = [
      perm.Permission.camera,
      perm.Permission.storage,
    ];
    
    if (!await perm.Permission.photos.isRestricted) {
      permissions.add(perm.Permission.photos);
    }
    
    // Demander les permissions de manière séquentielle
    final results = <perm.Permission, perm.PermissionStatus>{};
    
    for (final permission in permissions) {
      final status = await permission.request();
      results[permission] = status;
    }
    
    return results;
  }

  // Vérifie si toutes les permissions nécessaires sont accordées
  static Future<bool> hasAllRequiredPermissions() async {
    final cameraStatus = await perm.Permission.camera.status;
    final storageStatus = await perm.Permission.storage.status;
    
    return cameraStatus.isGranted && storageStatus.isGranted;
  }

  // Ouvre les paramètres de l'application pour que l'utilisateur puisse accorder les permissions manuellement
  static Future<void> openAppSettings() async {
    await perm.openAppSettings();
  }
}
