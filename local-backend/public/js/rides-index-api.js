/**
 * Example: Migrated rides/index.blade.php to use API instead of Firestore
 * 
 * This is a reference implementation showing how to migrate the rides index page.
 * Replace the Firestore code in rides/index.blade.php with this pattern.
 */

$(document).ready(async function() {
    const urlParams = new URLSearchParams(window.location.search);
    
    // Build query parameters based on URL params
    const params = {};
    
    if (urlParams.has('today')) {
        const today = new Date();
        const startOfDay = new Date(today.setHours(0, 0, 0, 0));
        const endOfDay = new Date(today.setHours(23, 59, 59, 999));
        params.date_from = startOfDay.toISOString().split('T')[0];
        params.date_to = endOfDay.toISOString().split('T')[0];
    } else if (urlParams.has('today_earning')) {
        const today = new Date();
        const startOfDay = new Date(today.setHours(0, 0, 0, 0));
        const endOfDay = new Date(today.setHours(23, 59, 59, 999));
        params.date_from = startOfDay.toISOString().split('T')[0];
        params.date_to = endOfDay.toISOString().split('T')[0];
        params.status = 'Completed';
    } else if (urlParams.has('ride_placed')) {
        const today = new Date();
        const startOfDay = new Date(today.setHours(0, 0, 0, 0));
        const endOfDay = new Date(today.setHours(23, 59, 59, 999));
        params.date_from = startOfDay.toISOString().split('T')[0];
        params.date_to = endOfDay.toISOString().split('T')[0];
        params.status = 'Ride Placed';
    } else if (urlParams.has('total_placed')) {
        params.status = 'Ride Placed';
    } else if (urlParams.has('total_active')) {
        params.status = 'Ride Active';
    } else if (urlParams.has('total_completed')) {
        params.status = 'Ride Completed';
    } else if (urlParams.has('total_canceled')) {
        params.status = 'Ride Canceled';
    } else if (urlParams.has('total_earning')) {
        params.status = 'Ride Completed';
    }
    
    // Load zones and services for filters
    try {
        const [zonesResponse, servicesResponse] = await Promise.all([
            window.apiService.getZones({ is_active: true }),
            window.apiService.getServices({ is_enabled: true })
        ]);
        
        // Populate zone dropdown
        if (zonesResponse.success) {
            zonesResponse.data.forEach(function(zone) {
                const name = zone.name || (zone.name_translations && zone.name_translations[0]?.name) || 'Zone';
                $('.zone_selector').append(`<option value="${zone.id}">${name}</option>`);
            });
        }
        
        // Populate service dropdown
        if (servicesResponse.success) {
            servicesResponse.data.forEach(function(service) {
                const title = service.title || (service.title_translations && service.title_translations[0]?.title) || 'Service';
                $('.service_type_selector').append(`<option value="${service.id}">${title}</option>`);
            });
        }
    } catch (error) {
        console.error('Error loading filters:', error);
    }
    
    // Load orders
    try {
        jQuery("#overlay").show();
        
        params.per_page = 1000; // Get all for now (can be paginated later)
        
        const response = await window.apiService.getOrders(params);
        
        if (response.success) {
            const orders = response.data;
            const filteredRecords = [];
            
            // Process orders
            orders.forEach(function(order) {
                const childData = {
                    id: order.firebase_id || order.id,
                    orderId: order.order_id,
                    userId: order.customer_id,
                    userName: order.customer?.full_name || '',
                    driverId: order.driver_id,
                    driverName: order.driver?.full_name || '',
                    serviceId: order.service_id,
                    serviceName: order.service?.title || '',
                    zoneId: order.zone_id,
                    zoneName: order.zone?.name || '',
                    status: order.status,
                    amount: order.final_rate || 0,
                    createdDate: order.created_at,
                    // ... map other fields
                };
                
                filteredRecords.push(childData);
            });
            
            // Update counters
            const totalRecords = filteredRecords.length;
            $('.order_count').text(totalRecords);
            $('.total_ride').text(totalRecords);
            
            const active_ride = filteredRecords.filter(o => o.status === 'Ride Active').length;
            const placed_ride = filteredRecords.filter(o => o.status === 'Ride Placed').length;
            const completed_ride = filteredRecords.filter(o => o.status === 'Ride Completed').length;
            
            $('.active_ride').text(active_ride);
            $('.placed_ride').text(placed_ride);
            $('.completed_ride').text(completed_ride);
            
            // Build DataTable
            const tableData = filteredRecords.map(function(order) {
                return buildHTML(order);
            });
            
            // Initialize DataTables
            const table = $('#ordersTable').DataTable({
                data: tableData,
                // ... existing DataTables config
            });
            
            // Subscribe to real-time updates
            window.apiService.subscribe('orders.new', 'order.created', function(data) {
                // Add new order to table
                table.row.add(buildHTML(data)).draw();
                // Update counters
                updateCounters();
            });
            
            window.apiService.subscribe('orders', 'order.updated', function(data) {
                // Update order in table
                const row = table.rows().nodes().to$().filter(function() {
                    return $(this).find('a').text().includes(data.order_id?.substring(0, 7));
                });
                
                if (row.length) {
                    table.row(row).data(buildHTML(data)).draw();
                }
                // Update counters
                updateCounters();
            });
        }
        
        jQuery("#overlay").hide();
    } catch (error) {
        console.error('Error loading orders:', error);
        jQuery("#overlay").hide();
    }
    
    // Filter handlers
    $('.filteredRecords').on('change', async function() {
        const zoneId = $('.zone_selector').val();
        const status = $('.status_selector').val();
        const serviceId = $('.service_type_selector').val();
        
        const filterParams = { ...params };
        if (zoneId) filterParams.zone_id = zoneId;
        if (status) filterParams.status = status;
        if (serviceId) filterParams.service_id = serviceId;
        
        try {
            jQuery("#overlay").show();
            const response = await window.apiService.getOrders(filterParams);
            if (response.success) {
                // Reload table with filtered data
                table.clear();
                response.data.forEach(function(order) {
                    table.row.add(buildHTML(order));
                });
                table.draw();
            }
            jQuery("#overlay").hide();
        } catch (error) {
            console.error('Error filtering orders:', error);
            jQuery("#overlay").hide();
        }
    });
});

function buildHTML(order) {
    // Same as existing buildHTML function
    // Just use order object instead of Firestore doc.data()
    // ...
}







