/**
 * Dispatch Panel Enhancements
 * 
 * This file contains all the new features for the dispatch console:
 * - Batch Assignment
 * - Advanced Filtering
 * - Driver Performance Dashboard
 * - Quick Actions Toolbar
 * - Real-Time Analytics Widget
 * - And more...
 */

// ============================================
// BATCH ASSIGNMENT
// ============================================

var selectedBookings = new Set();

function initBatchAssignment() {
    // Add batch actions toolbar if not exists
    if ($('#batch_actions_toolbar').length === 0) {
        const toolbar = $(`
            <div id="batch_actions_toolbar" class="mt-2" style="display:none;">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <span class="badge badge-info" id="selected_count">0 selected</span>
                    </div>
                    <div>
                        <button type="button" class="btn btn-sm btn-success" id="batch_assign_btn" title="Assign selected bookings">
                            <i class="fa fa-user-plus"></i> Assign
                        </button>
                        <button type="button" class="btn btn-sm btn-primary" id="batch_auto_assign_btn" title="Auto-assign selected bookings">
                            <i class="fa fa-magic"></i> Auto Assign
                        </button>
                        <button type="button" class="btn btn-sm btn-secondary" id="batch_cancel_btn" title="Cancel selection">
                            <i class="fa fa-times"></i> Cancel
                        </button>
                    </div>
                </div>
            </div>
        `);
        $('.card-header').first().append(toolbar);
    }
    
    // Batch assign handler
    $('#batch_assign_btn').off('click').on('click', function() {
        const selectedIds = Array.from(selectedBookings);
        if (selectedIds.length === 0) {
            alert('Please select at least one booking');
            return;
        }
        batchAssignDrivers(selectedIds, 'manual');
    });
    
    // Batch auto-assign handler
    $('#batch_auto_assign_btn').off('click').on('click', function() {
        const selectedIds = Array.from(selectedBookings);
        if (selectedIds.length === 0) {
            alert('Please select at least one booking');
            return;
        }
        batchAssignDrivers(selectedIds, 'auto');
    });
    
    // Cancel selection handler
    $('#batch_cancel_btn').off('click').on('click', function() {
        selectedBookings.clear();
        $('.booking-checkbox').prop('checked', false);
        updateBatchToolbar();
        $('.booking-item').removeClass('selected bg-light').css('border-left', '');
    });
}

async function batchAssignDrivers(bookingIds, mode) {
    console.log('[BATCH] Assigning drivers to', bookingIds.length, 'bookings, mode:', mode);
    
    if (mode === 'manual') {
        // For manual assignment, show driver selection modal
        $('#assign_booking_id').val(bookingIds.join(','));
        $('#assignDriverModal').modal('show');
        return;
    }
    
    // For auto-assign, process all bookings
    let successCount = 0;
    let failureCount = 0;
    const results = [];
    
    // Show progress
    const progressModal = showProgressModal('Assigning drivers...', bookingIds.length);
    
    for (let i = 0; i < bookingIds.length; i++) {
        const bookingId = bookingIds[i];
        try {
            const response = await fetch(window.appBaseUrl + '/api/dispatch/orders/' + bookingId + '/auto-assign', {
                method: 'POST',
                credentials: 'same-origin',
                headers: {
                    'Accept': 'application/json',
                    'Content-Type': 'application/json',
                    'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
                }
            });
            
            const result = await response.json();
            
            if (result.success) {
                successCount++;
                results.push({ bookingId, success: true });
            } else {
                failureCount++;
                results.push({ bookingId, success: false, message: result.message });
            }
            
            updateProgressModal(progressModal, i + 1, bookingIds.length);
        } catch (error) {
            failureCount++;
            results.push({ bookingId, success: false, message: error.message });
        }
    }
    
    hideProgressModal(progressModal);
    
    // Clear selection
    selectedBookings.clear();
    updateBatchToolbar();
    
    // Show results
    showBatchResults(successCount, failureCount, results);
    
    // Reload bookings
    await loadBookings();
    await loadDrivers();
}

function updateBatchToolbar() {
    const count = selectedBookings.size;
    if (count > 0) {
        $('#batch_actions_toolbar').show();
        $('#selected_count').text(count + ' selected');
    } else {
        $('#batch_actions_toolbar').hide();
    }
}

function showProgressModal(title, total) {
    const modal = $(`
        <div class="modal fade" id="batch_progress_modal" tabindex="-1" role="dialog">
            <div class="modal-dialog" role="document">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">${title}</h5>
                    </div>
                    <div class="modal-body">
                        <div class="progress">
                            <div class="progress-bar progress-bar-striped progress-bar-animated" role="progressbar" style="width: 0%"></div>
                        </div>
                        <p class="text-center mt-2" id="batch_progress_text">0 / ${total}</p>
                    </div>
                </div>
            </div>
        </div>
    `);
    $('body').append(modal);
    $('#batch_progress_modal').modal('show');
    return modal;
}

function updateProgressModal(modal, current, total) {
    const percent = (current / total) * 100;
    modal.find('.progress-bar').css('width', percent + '%');
    modal.find('#batch_progress_text').text(`${current} / ${total}`);
}

function hideProgressModal(modal) {
    $('#batch_progress_modal').modal('hide');
    setTimeout(() => modal.remove(), 300);
}

function showBatchResults(success, failure, results) {
    let message = `Batch assignment completed!\n\n`;
    message += `✅ Success: ${success}\n`;
    if (failure > 0) {
        message += `❌ Failed: ${failure}\n\n`;
        message += `Failed bookings:\n`;
        results.filter(r => !r.success).forEach(r => {
            message += `- Booking #${r.bookingId}: ${r.message || 'Unknown error'}\n`;
        });
    }
    alert(message);
}

// ============================================
// ADVANCED FILTERING
// ============================================

function initAdvancedFiltering() {
    // Add search input
    if ($('#booking_search_input').length === 0) {
        const searchInput = $(`
            <div class="form-group">
                <label>Search Bookings</label>
                <input type="text" id="booking_search_input" class="form-control" placeholder="Search by customer name, phone, booking ID...">
            </div>
        `);
        $('#filter_status').closest('.card-body').prepend(searchInput);
    }
    
    // Add date range picker
    if ($('#filter_date_range').length === 0) {
        const dateRange = $(`
            <div class="form-group">
                <label>Date Range</label>
                <input type="text" id="filter_date_range" class="form-control" placeholder="Select date range">
            </div>
        `);
        $('#filter_time_range').closest('.form-group').after(dateRange);
    }
    
    // Add payment method filter
    if ($('#filter_payment_method').length === 0) {
        const paymentFilter = $(`
            <div class="form-group">
                <label>Payment Method</label>
                <select id="filter_payment_method" class="form-control">
                    <option value="">All Methods</option>
                    <option value="cash">Cash</option>
                    <option value="card">Card</option>
                    <option value="wallet">Wallet</option>
                    <option value="upi">UPI</option>
                </select>
            </div>
        `);
        $('#filter_vehicle_type').after(paymentFilter);
    }
    
    // Search handler
    $('#booking_search_input').on('input', debounce(function() {
        applyFilters();
    }, 300));
    
    // Date range handler
    if ($.fn.daterangepicker) {
        $('#filter_date_range').daterangepicker({
            autoUpdateInput: false,
            locale: {
                cancelLabel: 'Clear'
            }
        });
        
        $('#filter_date_range').on('apply.daterangepicker', function(ev, picker) {
            $(this).val(picker.startDate.format('MM/DD/YYYY') + ' - ' + picker.endDate.format('MM/DD/YYYY'));
            applyFilters();
        });
        
        $('#filter_date_range').on('cancel.daterangepicker', function(ev, picker) {
            $(this).val('');
            applyFilters();
        });
    }
    
    // Payment method handler
    $('#filter_payment_method').on('change', applyFilters);
}

function applyFilters() {
    const searchTerm = $('#booking_search_input').val().toLowerCase();
    const statusFilter = $('#filter_status').val();
    const vehicleTypeFilter = $('#filter_vehicle_type').val();
    const paymentMethodFilter = $('#filter_payment_method').val();
    const dateRange = $('#filter_date_range').val();
    
    let filtered = bookingsList.filter(booking => {
        // Search filter
        if (searchTerm) {
            const matchesSearch = 
                (booking.userName && booking.userName.toLowerCase().includes(searchTerm)) ||
                (booking.id && String(booking.id).includes(searchTerm)) ||
                (booking.sourceLocationName && booking.sourceLocationName.toLowerCase().includes(searchTerm)) ||
                (booking.destinationLocationName && booking.destinationLocationName.toLowerCase().includes(searchTerm));
            if (!matchesSearch) return false;
        }
        
        // Status filter
        if (statusFilter && booking.status !== statusFilter) return false;
        
        // Vehicle type filter
        if (vehicleTypeFilter && booking.vehicle_type_id != vehicleTypeFilter) return false;
        
        // Payment method filter
        if (paymentMethodFilter && booking.payment_type !== paymentMethodFilter) return false;
        
        // Date range filter
        if (dateRange) {
            const dates = dateRange.split(' - ');
            if (dates.length === 2) {
                const bookingDate = new Date(booking.createdAt);
                const startDate = new Date(dates[0]);
                const endDate = new Date(dates[1]);
                endDate.setHours(23, 59, 59);
                if (bookingDate < startDate || bookingDate > endDate) return false;
            }
        }
        
        return true;
    });
    
    // Temporarily replace bookingsList for display
    const originalList = bookingsList;
    bookingsList = filtered;
    displayBookings();
    bookingsList = originalList;
}

// ============================================
// DRIVER PERFORMANCE DASHBOARD
// ============================================

function initDriverPerformanceDashboard() {
    // Add performance widget to driver markers/info
    // This will be called when displaying driver info
}

function getDriverPerformance(driverId) {
    // Fetch driver performance metrics
    return fetch(window.appBaseUrl + '/api/drivers/' + driverId + '/performance', {
        credentials: 'same-origin',
        headers: {'Accept': 'application/json', 'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')}
    })
    .then(res => res.json())
    .then(data => {
        if (data.success) {
            return data.data;
        }
        return null;
    })
    .catch(err => {
        console.error('[PERFORMANCE] Error fetching driver performance:', err);
        return null;
    });
}

// ============================================
// QUICK ACTIONS TOOLBAR
// ============================================

function initQuickActionsToolbar() {
    // Add quick actions to booking items
    // This will be integrated into displayBookings function
}

// ============================================
// REAL-TIME ANALYTICS WIDGET
// ============================================

var analyticsData = {
    activeRides: 0,
    pendingBookings: 0,
    availableDrivers: 0,
    averageWaitTime: 0,
    revenueToday: 0,
    completionRate: 0
};

function initAnalyticsWidget() {
    // Add analytics widget to top of dispatch panel
    if ($('#analytics_widget').length === 0) {
        const widget = $(`
            <div class="row mb-3" id="analytics_widget">
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Active Rides</h6>
                            <h3 class="mb-0" id="analytics_active_rides">0</h3>
                        </div>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Pending</h6>
                            <h3 class="mb-0" id="analytics_pending">0</h3>
                        </div>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Available Drivers</h6>
                            <h3 class="mb-0" id="analytics_available_drivers">0</h3>
                        </div>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Avg Wait Time</h6>
                            <h3 class="mb-0" id="analytics_wait_time">0m</h3>
                        </div>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Revenue Today</h6>
                            <h3 class="mb-0" id="analytics_revenue">$0</h3>
                        </div>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="card text-center">
                        <div class="card-body">
                            <h6 class="text-muted mb-1">Completion Rate</h6>
                            <h3 class="mb-0" id="analytics_completion">0%</h3>
                        </div>
                    </div>
                </div>
            </div>
        `);
        $('.container-fluid').first().prepend(widget);
    }
    
    // Update analytics every 30 seconds
    setInterval(updateAnalytics, 30000);
    updateAnalytics();
}

async function updateAnalytics() {
    try {
        // Active rides
        const activeRides = bookingsList.filter(b => 
            b.status === 'Ride Active' || b.status === 'Driver Accepted'
        ).length;
        
        // Pending bookings
        const pending = bookingsList.filter(b => 
            !b.driverId && (b.status === 'Ride Placed' || !b.status)
        ).length;
        
        // Available drivers
        const available = Object.values(allDrivers).filter(d => 
            d.isOnline && d.isActive
        ).length;
        
        // Calculate average wait time (for pending bookings)
        const pendingBookings = bookingsList.filter(b => !b.driverId);
        let totalWaitTime = 0;
        pendingBookings.forEach(b => {
            const waitTime = Math.floor((new Date() - new Date(b.createdAt)) / 1000 / 60); // minutes
            totalWaitTime += waitTime;
        });
        const avgWaitTime = pendingBookings.length > 0 ? Math.floor(totalWaitTime / pendingBookings.length) : 0;
        
        // Revenue today
        const today = new Date().toISOString().split('T')[0];
        const todayBookings = bookingsList.filter(b => {
            const bookingDate = new Date(b.createdAt).toISOString().split('T')[0];
            return bookingDate === today && b.status === 'Ride Completed';
        });
        const revenue = todayBookings.reduce((sum, b) => sum + (parseFloat(b.totalAmount) || 0), 0);
        
        // Completion rate
        const totalToday = bookingsList.filter(b => {
            const bookingDate = new Date(b.createdAt).toISOString().split('T')[0];
            return bookingDate === today;
        }).length;
        const completedToday = todayBookings.length;
        const completionRate = totalToday > 0 ? Math.round((completedToday / totalToday) * 100) : 0;
        
        // Update UI
        $('#analytics_active_rides').text(activeRides);
        $('#analytics_pending').text(pending);
        $('#analytics_available_drivers').text(available);
        $('#analytics_wait_time').text(avgWaitTime + 'm');
        $('#analytics_revenue').text('$' + revenue.toFixed(2));
        $('#analytics_completion').text(completionRate + '%');
        
        analyticsData = {
            activeRides,
            pendingBookings: pending,
            availableDrivers: available,
            averageWaitTime: avgWaitTime,
            revenueToday: revenue,
            completionRate
        };
    } catch (error) {
        console.error('[ANALYTICS] Error updating analytics:', error);
    }
}

// ============================================
// UTILITY FUNCTIONS
// ============================================

function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

// ============================================
// INITIALIZATION
// ============================================

$(document).ready(function() {
    // Initialize all enhancements
    setTimeout(() => {
        initBatchAssignment();
        initAdvancedFiltering();
        initDriverPerformanceDashboard();
        initQuickActionsToolbar();
        initAnalyticsWidget();
        console.log('[ENHANCEMENTS] All dispatch panel enhancements initialized');
    }, 2000); // Wait for main dispatch code to load
});







