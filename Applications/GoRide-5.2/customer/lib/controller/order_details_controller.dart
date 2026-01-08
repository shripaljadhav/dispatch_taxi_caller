import 'package:customer/model/order_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/services/api_repository.dart';
import 'package:get/get.dart';

class OrderDetailsController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  @override
  void onInit() {
    // TODO: implement onInit
    getArgument();
    getUser();
    super.onInit();
  }

  Rx<UserModel> userModel = UserModel().obs;

  Rx<OrderModel> orderModel = OrderModel().obs;

  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      orderModel.value = argumentData['orderModel'];
    }
    update();
  }

  getUser() async {
    // Load user profile from API
    UserModel? profile = await _api.getCurrentUser();
    if (profile != null) {
      userModel.value = profile;
    }
  }
}
