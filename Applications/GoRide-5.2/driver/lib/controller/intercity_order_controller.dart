import 'package:driver/model/payment_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:get/get.dart';

class InterCityOrderController extends GetxController {
  final ApiRepository _api = ApiRepository();

  @override
  void onInit() {
    // TODO: implement onInit\
    getPayment();
    super.onInit();
  }
  Rx<PaymentModel> paymentModel = PaymentModel().obs;
  RxBool isLoading = true.obs;

  getPayment() async {
    final value = await _api.getPayment();
    if (value != null) {
      paymentModel.value = value;
      isLoading.value = false;
    }
  }
}
