import 'package:cached_network_image/cached_network_image.dart';
// import removed - not needed
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/inbox_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/utils/DarkThemeProvider.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/utils/profile_image_helper.dart';
import 'package:driver/widget/firebase_pagination/src/firestore_pagination.dart';
import 'package:driver/widget/firebase_pagination/src/models/view_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final userId = await ApiService.instance.getUserId();
    setState(() {
      _userId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [
          SizedBox(
            height: Responsive.width(6, context),
            width: Responsive.width(100, context),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.background, borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
              child: Padding(
                padding: const EdgeInsets.only(top: 10,left: 10,right: 10),
                child: FirestorePagination(
                  //item builder type is compulsory.
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, documentSnapshots, index) {
                    final data = documentSnapshots[index].data() as Map<String, dynamic>?;
                    InboxModel inboxModel = InboxModel.fromJson(data!);
                    return InkWell(
                      onTap: () async {
                        final customer = await ApiRepository().getCustomer(inboxModel.customerId.toString());
                        final driver = await ApiRepository().getCurrentDriver();

                        Get.to(() => ChatScreens(
                          driverId: driver!.id,
                          customerId: customer!.id,
                          customerName: customer.fullName,
                          customerProfileImage: ProfileImageHelper.normalize(customer.profilePic),
                          driverName: driver.fullName,
                          driverProfileImage: ProfileImageHelper.normalize(driver.profilePic),
                          orderId: inboxModel.orderId,
                          token: customer.fcmToken,
                        ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: themeChange.getThem() ? AppColors.darkContainerBackground : AppColors.containerBackground,
                            borderRadius: const BorderRadius.all(Radius.circular(10)),
                            border: Border.all(color: themeChange.getThem() ? AppColors.darkContainerBorder : AppColors.containerBorder, width: 0.5),
                            boxShadow: themeChange.getThem()
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2), // changes position of shadow
                                    ),
                                  ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              leading: ClipOval(
                                child: _buildProfileImage(inboxModel.driverProfileImage),
                              ),
                              title: Row(
                                children: [
                                  Expanded(child: Text(inboxModel.customerName.toString(),style: GoogleFonts.poppins(fontWeight: FontWeight.w600),)),
                                  Text(Constant.dateFormatTimestamp(inboxModel.createdAt), style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400)),
                                ],
                              ),
                              subtitle: Text("Ride Id : #${inboxModel.orderId}".tr),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  shrinkWrap: true,
                  onEmpty:  Center(child: Text("No Conversion found".tr)),
                  // orderBy is compulsory to enable pagination
                  query: _userId != null
                      ? FirebaseFirestore.instance.collection(CollectionName.chat).where("driverId", isEqualTo: _userId).orderBy('createdAt', descending: true)
                      : FirebaseFirestore.instance.collection(CollectionName.chat).limit(0),
                  //Change types customerId
                  viewType: ViewType.list,
                  initialLoader: const CircularProgressIndicator(),
                  // to fetch real-time data
                  isLive: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build profile image widget with null handling
  Widget _buildProfileImage(String? imageUrl) {
    final url = imageUrl?.toString().trim();
    if (url == null || url.isEmpty || url == 'null') {
      return Image.network(
        Constant.userPlaceHolder,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 40,
          height: 40,
          color: Colors.grey[300],
          child: const Icon(Icons.person, color: Colors.grey),
        ),
      );
    }

    return CachedNetworkImage(
      width: 40,
      height: 40,
      imageUrl: url,
      imageBuilder: (context, imageProvider) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
        ),
      ),
      placeholder: (context, url) => Container(
        width: 40,
        height: 40,
        color: Colors.grey[300],
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, url, error) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Image.network(
          Constant.userPlaceHolder,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 40,
            height: 40,
            color: Colors.grey[300],
            child: const Icon(Icons.person, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
