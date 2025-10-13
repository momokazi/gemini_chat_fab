import 'package:get/get.dart';

class AppUser {
  final String userId;
  final String displayName;
  final String? profilePicture;
  AppUser({
    required this.userId,
    required this.displayName,
    this.profilePicture,
  });
}

class UserController extends GetxController {
  Rxn<AppUser> currentUser = Rxn<AppUser>();

  @override
  void onInit() {
    super.onInit();
    currentUser.value = AppUser(userId: 'me', displayName: 'You');
  }
}
