import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:developer';
import 'package:audioplayers/audioplayers.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/utils/ringtone_service.dart';

/// Ola/Uber Style New Ride Bottom Sheet
/// Shows when a new ride request comes in with 30-second countdown
class NewRideBottomSheet extends StatefulWidget {
  final OrderModel order;
  final Function(OrderModel) onAccept;
  final Function(OrderModel) onReject;

  const NewRideBottomSheet({
    Key? key,
    required this.order,
    required this.onAccept,
    required this.onReject,
  }) : super(key: key);

  @override
  State<NewRideBottomSheet> createState() => _NewRideBottomSheetState();
}

class _NewRideBottomSheetState extends State<NewRideBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  late Timer _timer;
  int _secondsRemaining = 30;
  bool _isAccepting = false;
  UserModel? _customerModel;
  bool _isLoadingCustomer = true;
  final ApiRepository _api = ApiRepository();

  @override
  void initState() {
    super.initState();

    // Setup animation controller for progress bar
    _animationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    // Start countdown
    _animationController.forward();
    _startCountdown();

    // Start continuous ringtone (like Uber - plays continuously until accept/reject)
    RingtoneService.startRinging();

    // Haptic feedback
    HapticFeedback.heavyImpact();
    
    // Load customer information
    _loadCustomerData();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsRemaining--;

        // Haptic feedback at 10, 5, 3, 2, 1 seconds
        if ([10, 5, 3, 2, 1].contains(_secondsRemaining)) {
          HapticFeedback.mediumImpact();
        }

        if (_secondsRemaining <= 0) {
          timer.cancel();
          _autoReject();
        }
      });
    });
  }

  Future<void> _loadCustomerData() async {
    if (widget.order.userId == null || widget.order.userId!.isEmpty) {
      setState(() {
        _isLoadingCustomer = false;
      });
      return;
    }
    
    try {
      log('📞 [NewRideBottomSheet] Loading customer data for userId: ${widget.order.userId}');
      final customer = await _api.getCustomer(widget.order.userId!);
      if (mounted) {
        setState(() {
          _customerModel = customer;
          _isLoadingCustomer = false;
        });
        log('✅ [NewRideBottomSheet] Customer data loaded: ${customer?.fullName}');
      }
    } catch (e) {
      log('❌ [NewRideBottomSheet] Error loading customer: $e');
      if (mounted) {
        setState(() {
          _isLoadingCustomer = false;
        });
      }
    }
  }

  void _autoReject() {
    if (!_isAccepting) {
      widget.onReject(widget.order);
      Navigator.pop(context);
      _showSnackBar('Ride request timed out', Colors.orange);
    }
  }

  Future<void> _handleAccept() async {
    if (_isAccepting) return;

    setState(() => _isAccepting = true);
    _timer.cancel();
    _animationController.stop();
    
    // Stop ringtone when accepting
    await RingtoneService.stopRinging();

    HapticFeedback.heavyImpact();

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Accepting ride...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      await widget.onAccept(widget.order);
      
      if (mounted) {
        // Close loading dialog
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        
        // Close bottom sheet
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        
        // Don't navigate to /ride-details route - let HomeController handle tab switching
        // The order notification handler will switch to active orders tab
        
        _showSnackBar('Ride accepted! Navigate to pickup', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        // Close loading dialog safely
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        setState(() => _isAccepting = false);
        
        String message = 'Ride already accepted by another driver';
        if (e.toString().contains('RIDE_ALREADY_ACCEPTED')) {
          message = 'Ride already accepted by another driver';
        } else if (e.toString().contains('ORDER_NOT_FOUND')) {
          message = 'Ride no longer available';
        } else if (e.toString().contains('SERVICE_MISMATCH')) {
          message = 'You are not eligible for this service type';
        } else if (e.toString().contains('DRIVER_OFFLINE')) {
          message = 'Please go online to accept rides';
        }
        
        _showSnackBar(message, Colors.red);
        
        // Close bottom sheet after showing error
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) Navigator.pop(context);
        });
      }
    }
  }

  void _handleReject() async {
    _timer.cancel();
    _animationController.stop();
    
    // Stop ringtone when rejecting
    await RingtoneService.stopRinging();
    
    widget.onReject(widget.order);
    Navigator.pop(context);
    _showSnackBar('Ride rejected', Colors.grey);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _animationController.dispose();
    // Stop ringtone when bottom sheet is disposed
    RingtoneService.stopRinging();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return WillPopScope(
      onWillPop: () async => false, // Prevent dismissing by swipe/back
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor,
                    theme.primaryColor.withBlue(255),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'NEW RIDE REQUEST',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.white, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '$_secondsRemaining s',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Progress bar
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _progressAnimation.value,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _secondsRemaining <= 10 ? Colors.red : theme.primaryColor,
                  ),
                  minHeight: 4,
                );
              },
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pickup distance badge
                    _buildDistanceBadge(),
                    const SizedBox(height: 16),

                    // Locations
                    _buildLocationCard(
                      icon: Icons.my_location,
                      iconColor: Colors.green,
                      label: 'PICKUP',
                      address: widget.order.sourceLocationName ?? '',
                      distance: '', // Pickup distance not available in OrderModel
                    ),
                    const SizedBox(height: 12),
                    
                    // Route line
                    Padding(
                      padding: const EdgeInsets.only(left: 24),
                      child: Column(
                        children: List.generate(
                          3,
                          (index) => Container(
                            width: 2,
                            height: 8,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildLocationCard(
                      icon: Icons.location_on,
                      iconColor: Colors.red,
                      label: 'DROP-OFF',
                      address: widget.order.destinationLocationName ?? '',
                      distance: '', // Ride distance not available in OrderModel
                    ),
                    const SizedBox(height: 16),

                    // Fare and details
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.attach_money,
                            label: 'FARE',
                            value: '₹${widget.order.finalRate ?? '0'}',
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.access_time,
                            label: 'DURATION',
                            value: widget.order.duration ?? '0 min',
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.payment,
                            label: 'PAYMENT',
                            value: (widget.order.paymentType ?? 'cash').toUpperCase(),
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInfoCard(
                            icon: Icons.directions_car,
                            label: 'SERVICE',
                            value: widget.order.service?.title?.firstWhere(
                              (t) => t.type == 'en',
                              orElse: () => widget.order.service!.title!.first,
                            ).title ?? 'Service',
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Customer info
                    _buildCustomerCard(),
                  ],
                ),
              ),
            ),

            // Action buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isAccepting ? null : _handleReject,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.close, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'REJECT',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isAccepting ? null : _handleAccept,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child: _isAccepting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    'ACCEPT RIDE',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistanceBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[500]!],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.near_me, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            '${widget.order.distance ?? '0'} ${widget.order.distanceType ?? 'km'} away',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
    String? distance,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (distance != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                distance,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    // Calculate customer rating
    double customerRating = 5.0;
    if (_customerModel != null && 
        _customerModel!.reviewsCount != null && 
        _customerModel!.reviewsSum != null) {
      try {
        final reviewsCount = double.tryParse(_customerModel!.reviewsCount ?? '0') ?? 0;
        final reviewsSum = double.tryParse(_customerModel!.reviewsSum ?? '0') ?? 0;
        if (reviewsCount > 0) {
          customerRating = reviewsSum / reviewsCount;
        }
      } catch (e) {
        log('Error calculating rating: $e');
      }
    }
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple[50]!, Colors.blue[50]!],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple[100]!),
      ),
      child: _isLoadingCustomer
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            )
          : Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.purple[200],
                  backgroundImage: _customerModel?.profilePic != null && 
                                   _customerModel!.profilePic!.isNotEmpty
                      ? NetworkImage(_customerModel!.profilePic!)
                      : null,
                  child: _customerModel?.profilePic == null || 
                         _customerModel!.profilePic!.isEmpty
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _customerModel?.fullName ?? 'Customer',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _customerModel != null && 
                        _customerModel!.phoneNumber != null
                            ? '${_customerModel!.countryCode ?? ''} ${_customerModel!.phoneNumber}'
                            : 'N/A',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      customerRating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Helper function to show the bottom sheet
void showNewRideBottomSheet({
  required BuildContext context,
  required OrderModel order,
  required Function(OrderModel) onAccept,
  required Function(OrderModel) onReject,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (context) => NewRideBottomSheet(
      order: order,
      onAccept: onAccept,
      onReject: onReject,
    ),
  );
}


