/**
 * WebSocket Integration for Dispatch Console
 * Replaces polling with real-time WebSocket updates
 */

class DispatchWebSocket {
    constructor() {
        this.apiService = window.apiService || null;
        this.channels = {};
        this.isConnected = false;
    }

    /**
     * Initialize WebSocket connections
     */
    init() {
        if (!this.apiService || !this.apiService.pusher) {
            console.warn('[DISPATCH] WebSocket not available, falling back to polling');
            return false;
        }

        console.log('[DISPATCH] Initializing WebSocket connections...');
        
        // Subscribe to order channels
        this.subscribeToOrders();
        this.subscribeToDriverUpdates();
        
        this.isConnected = true;
        return true;
    }

    /**
     * Subscribe to order channels
     */
    subscribeToOrders() {
        // Public channel for all orders
        const ordersChannel = this.apiService.subscribe('orders', 'order.created', (data) => {
            console.log('[DISPATCH] New order created:', data);
            this.handleNewOrder(data);
        });

        // Subscribe to order updates
        this.apiService.subscribe('orders', 'order.updated', (data) => {
            console.log('[DISPATCH] Order updated:', data);
            this.handleOrderUpdate(data);
        });

        // Subscribe to new orders channel
        this.apiService.subscribe('orders.new', 'order.created', (data) => {
            console.log('[DISPATCH] New order on orders.new channel:', data);
            this.handleNewOrder(data);
        });
    }

    /**
     * Subscribe to driver status updates
     */
    subscribeToDriverUpdates() {
        // Subscribe to driver location updates if available
        if (typeof window.driverChannels !== 'undefined') {
            window.driverChannels.forEach(driverId => {
                const channelName = `driver.${driverId}`;
                this.apiService.subscribe(channelName, 'driver.location.updated', (data) => {
                    console.log(`[DISPATCH] Driver ${driverId} location updated:`, data);
                    this.handleDriverLocationUpdate(data);
                });
            });
        }
    }

    /**
     * Handle new order event
     */
    handleNewOrder(data) {
        // Add order to bookings list if it matches filters
        if (typeof addBookingToMap === 'function') {
            addBookingToMap(data);
        }
        
        // Refresh bookings list
        if (typeof refreshBookingsList === 'function') {
            refreshBookingsList();
        }

        // Show notification
        if (data.status === 'Ride Placed') {
            this.showNotification('New Booking', `Order ${data.order_id} placed`, 'info');
        }
    }

    /**
     * Handle order update event
     */
    handleOrderUpdate(data) {
        // Update order in bookings list
        if (typeof updateBookingInMap === 'function') {
            updateBookingInMap(data);
        }

        // Update specific order if viewing it
        if (data.id && typeof updateOrderDetails === 'function') {
            updateOrderDetails(data.id, data);
        }

        // Show notification for status changes
        if (data.changes && data.changes.status) {
            const oldStatus = data.changes.status.old;
            const newStatus = data.changes.status.new;
            this.showNotification('Order Updated', `Status: ${oldStatus} → ${newStatus}`, 'info');
        }

        // Show notification for driver assignment
        if (data.changes && data.changes.driver_id && data.changes.driver_id.new) {
            this.showNotification('Driver Assigned', `Driver assigned to order ${data.order_id}`, 'success');
        }
    }

    /**
     * Handle driver location update
     */
    handleDriverLocationUpdate(data) {
        // Update driver marker on map
        if (typeof updateDriverMarker === 'function') {
            updateDriverMarker(data.driver_id, data.latitude, data.longitude);
        }
    }

    /**
     * Show notification
     */
    showNotification(title, message, type = 'info') {
        // Use existing notification system if available
        if (typeof showNotification === 'function') {
            showNotification(title, message, type);
        } else {
            console.log(`[${type.toUpperCase()}] ${title}: ${message}`);
        }
    }

    /**
     * Subscribe to specific order channel
     */
    subscribeToOrder(orderId) {
        const channelName = `orders.${orderId}`;
        this.apiService.subscribe(channelName, 'order.updated', (data) => {
            console.log(`[DISPATCH] Order ${orderId} updated:`, data);
            this.handleOrderUpdate(data);
        });
    }

    /**
     * Unsubscribe from order channel
     */
    unsubscribeFromOrder(orderId) {
        const channelName = `orders.${orderId}`;
        this.apiService.unsubscribe(channelName);
    }

    /**
     * Disconnect all channels
     */
    disconnect() {
        Object.keys(this.channels).forEach(channelName => {
            this.apiService.unsubscribe(channelName);
        });
        this.channels = {};
        this.isConnected = false;
        console.log('[DISPATCH] WebSocket disconnected');
    }
}

// Initialize WebSocket when page loads
if (typeof window !== 'undefined') {
    window.dispatchWebSocket = new DispatchWebSocket();
    
    // Initialize after API service is ready
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', () => {
            setTimeout(() => {
                window.dispatchWebSocket.init();
            }, 1000);
        });
    } else {
        setTimeout(() => {
            window.dispatchWebSocket.init();
        }, 1000);
    }
}







