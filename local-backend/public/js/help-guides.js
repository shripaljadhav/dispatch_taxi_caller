// Help Guides for All Modules
// Check if helpGuides is already declared to prevent duplicate declaration errors
if (typeof helpGuides === 'undefined') {
    var helpGuides = {
    'tenants': {
        title: 'Multi-Tenant Management Guide',
        content: `
            <h6><i class="fa fa-building"></i> Overview</h6>
            <p>The Multi-Tenant Management module allows you to manage multiple organizations (tenants) in a single system. Each tenant has isolated data and can be configured independently.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Tenant Registration:</strong> Create new tenant accounts with subdomain/domain</li>
                <li><strong>Tenant Approval:</strong> Approve or suspend tenant accounts</li>
                <li><strong>Subscription Management:</strong> Assign and manage subscription plans</li>
                <li><strong>Branding:</strong> Configure logo, colors, and domain for each tenant</li>
                <li><strong>Feature Flags:</strong> Enable/disable features per tenant based on subscription</li>
                <li><strong>Billing:</strong> Track subscription history and billing information</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Tenant Name</dt>
                <dd class="col-sm-8">The display name of the organization</dd>
                
                <dt class="col-sm-4">Subdomain</dt>
                <dd class="col-sm-8">Unique subdomain for tenant access (e.g., company1.yourdomain.com). Only lowercase letters, numbers, and hyphens allowed.</dd>
                
                <dt class="col-sm-4">Custom Domain</dt>
                <dd class="col-sm-8">Optional custom domain (e.g., company1.com). Requires DNS configuration.</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Tenant account status: <strong>Pending</strong> (awaiting approval), <strong>Active</strong> (operational), <strong>Suspended</strong> (temporarily disabled), or <strong>Cancelled</strong> (permanently disabled)</dd>
                
                <dt class="col-sm-4">Subscription Plan</dt>
                <dd class="col-sm-8">The subscription plan assigned to the tenant. Determines available features and limits.</dd>
                
                <dt class="col-sm-4">Billing Email</dt>
                <dd class="col-sm-8">Email address for billing notifications and invoices</dd>
                
                <dt class="col-sm-4">Primary Color</dt>
                <dd class="col-sm-8">Main brand color (hex code) for tenant's mobile apps (e.g., #FF5733)</dd>
                
                <dt class="col-sm-4">Secondary Color</dt>
                <dd class="col-sm-8">Secondary brand color (hex code) for tenant's mobile apps</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Tenant:</strong> Register a new tenant with basic information (name, subdomain, contact details)</li>
                <li><strong>Assign Plan:</strong> Select a subscription plan for the tenant (determines features and limits)</li>
                <li><strong>Configure Branding:</strong> Upload logo and set brand colors for mobile apps</li>
                <li><strong>Approve Tenant:</strong> Activate the tenant account (changes status from Pending to Active)</li>
                <li><strong>Manage Features:</strong> Enable/disable features based on subscription plan</li>
                <li><strong>Monitor Billing:</strong> Track subscription history and billing information</li>
            </ol>
        `
    },
    'vehicles': {
        title: 'Vehicle Management Guide',
        content: `
            <h6><i class="fa fa-car"></i> Overview</h6>
            <p>The Vehicle Management module allows you to manage your fleet of vehicles, assign them to drivers, track maintenance, and monitor compliance.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Vehicle Registration:</strong> Add vehicles with registration, VIN, RC numbers</li>
                <li><strong>Driver Assignment:</strong> Assign vehicles to drivers</li>
                <li><strong>Maintenance Tracking:</strong> Schedule and track vehicle maintenance</li>
                <li><strong>Compliance Monitoring:</strong> Track insurance and permit expiry dates</li>
                <li><strong>Status Management:</strong> Set vehicle status (Active, Maintenance, Inactive)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Registration Number</dt>
                <dd class="col-sm-8">Official vehicle registration number (unique identifier)</dd>
                
                <dt class="col-sm-4">VIN Number</dt>
                <dd class="col-sm-8">Vehicle Identification Number - unique 17-character code assigned by manufacturer</dd>
                
                <dt class="col-sm-4">RC Number</dt>
                <dd class="col-sm-8">Registration Certificate number issued by transport authority</dd>
                
                <dt class="col-sm-4">License Plate</dt>
                <dd class="col-sm-8">License plate number displayed on vehicle</dd>
                
                <dt class="col-sm-4">Make & Model</dt>
                <dd class="col-sm-8">Vehicle manufacturer (e.g., Toyota) and model name (e.g., Camry)</dd>
                
                <dt class="col-sm-4">Year</dt>
                <dd class="col-sm-8">Manufacturing year of the vehicle</dd>
                
                <dt class="col-sm-4">Vehicle Type</dt>
                <dd class="col-sm-8">Category of vehicle (Sedan, SUV, Hatchback, etc.) - determines available services</dd>
                
                <dt class="col-sm-4">Assigned Driver</dt>
                <dd class="col-sm-8">Driver currently assigned to this vehicle. Only one driver per vehicle at a time.</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8"><strong>Active:</strong> Vehicle is operational and available for rides<br>
                    <strong>Maintenance:</strong> Vehicle is under maintenance and not available<br>
                    <strong>Inactive:</strong> Vehicle is temporarily or permanently out of service</dd>
                
                <dt class="col-sm-4">Insurance Expiry</dt>
                <dd class="col-sm-8">Date when vehicle insurance expires. System alerts when expiring soon.</dd>
                
                <dt class="col-sm-4">Permit Expiry</dt>
                <dd class="col-sm-8">Date when vehicle permit expires. System alerts when expiring soon.</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Add Vehicle:</strong> Click "Add Vehicle" and fill in all required details (registration, VIN, make, model, year)</li>
                <li><strong>Select Vehicle Type:</strong> Choose the appropriate vehicle type from dropdown</li>
                <li><strong>Assign Driver:</strong> Select a driver from the dropdown to assign the vehicle (optional)</li>
                <li><strong>Set Status:</strong> Choose appropriate status (Active for operational vehicles)</li>
                <li><strong>Enter Compliance Dates:</strong> Add insurance and permit expiry dates for tracking</li>
                <li><strong>Track Maintenance:</strong> Schedule regular maintenance and track service history</li>
                <li><strong>Monitor Compliance:</strong> Check insurance and permit expiry dates regularly</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Always enter accurate VIN and registration numbers (used for verification)</li>
                <li>Assign vehicles to drivers before they start operating</li>
                <li>Set status to "Maintenance" when vehicle needs service</li>
                <li>Update insurance and permit dates immediately when renewed</li>
                <li>Review compliance dashboard regularly to avoid expired documents</li>
            </ul>
        `
    },
    'compliance': {
        title: 'Compliance Management Guide',
        content: `
            <h6><i class="fa fa-shield-check"></i> Overview</h6>
            <p>The Compliance Management module helps you track and manage driver and vehicle document expiry dates, ensuring all compliance requirements are met.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Document Tracking:</strong> Monitor driver and vehicle document expiry dates</li>
                <li><strong>Expiry Alerts:</strong> Get notifications for documents expiring soon</li>
                <li><strong>Compliance Dashboard:</strong> View all compliance status at a glance</li>
                <li><strong>Automated Reminders:</strong> System sends automatic reminders before expiry</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Document Types</h6>
            <ul>
                <li><strong>Driver Documents:</strong> License, ID proof, background check, medical certificate, etc.</li>
                <li><strong>Vehicle Documents:</strong> Insurance, permit, registration certificate, pollution certificate, etc.</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-exclamation-triangle"></i> Alert Levels</h6>
            <ul>
                <li><strong>Critical (Red):</strong> Document already expired - immediate action required</li>
                <li><strong>High (Orange):</strong> Document expiring within 7 days - renew soon</li>
                <li><strong>Medium (Yellow):</strong> Document expiring within 30 days - plan renewal</li>
                <li><strong>Low (Green):</strong> Document valid for more than 30 days - no action needed</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>Documents are automatically tracked when uploaded in driver/vehicle profiles</li>
                <li>System calculates days until expiry and assigns alert levels</li>
                <li>Dashboard shows all documents requiring attention</li>
                <li>Click on a document to view details and update expiry date</li>
                <li>System sends automated reminders to drivers and admins</li>
            </ol>
        `
    },
    'tariffs': {
        title: 'Tariff Management Guide',
        content: `
            <h6><i class="fa fa-dollar-sign"></i> Overview</h6>
            <p>The Tariff Management module allows you to configure pricing rules for different zones, services, and vehicle types. These rules determine how rides are priced.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Zone-based Pricing:</strong> Set different rates for different zones</li>
                <li><strong>Service-based Pricing:</strong> Configure rates for different services (Standard, Premium, Standard Taxi, etc.)</li>
                <li><strong>Vehicle Type Pricing:</strong> Set rates based on vehicle type</li>
                <li><strong>Flexible Pricing:</strong> Base fare, per KM, per minute rates</li>
                <li><strong>Priority System:</strong> More specific rules override general rules</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Name</dt>
                <dd class="col-sm-8">Descriptive name for the tariff rule (e.g., "Zone 1 Standard Taxi")</dd>
                
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Geographic zone where this tariff applies. Leave blank to apply to all zones.</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type from your configured services (e.g., Standard, Premium, Standard Taxi). Leave blank to apply to all services.</dd>
                
                <dt class="col-sm-4">Vehicle Type</dt>
                <dd class="col-sm-8">Vehicle category this tariff applies to. Leave blank to apply to all types.</dd>
                
                <dt class="col-sm-4">Base Fare</dt>
                <dd class="col-sm-8">Fixed amount charged at the start of the ride (regardless of distance)</dd>
                
                <dt class="col-sm-4">Per KM Rate</dt>
                <dd class="col-sm-8">Amount charged per kilometer traveled</dd>
                
                <dt class="col-sm-4">Per Minute Rate</dt>
                <dd class="col-sm-8">Amount charged per minute of ride duration (for waiting time)</dd>
                
                <dt class="col-sm-4">Minimum Fare</dt>
                <dd class="col-sm-8">Minimum amount charged regardless of distance/time. Ensures profitability.</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active tariffs are used for pricing calculations. Inactive tariffs are ignored.</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Tariff:</strong> Click "Add Tariff" and enter a descriptive name</li>
                <li><strong>Set Criteria:</strong> Select zone/service/vehicle type (optional - leave blank for general rule that applies to all)</li>
                <li><strong>Set Rates:</strong> Enter base fare, per KM, and per minute rates</li>
                <li><strong>Set Minimum:</strong> Define minimum fare to ensure profitability</li>
                <li><strong>Activate:</strong> Set status to Active to apply the tariff</li>
                <li><strong>Priority:</strong> More specific rules (with zone/service/vehicle type) take priority over general rules</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> About Services</h6>
            <p>Services are configured separately in the Services management section. Common service types include:</p>
            <ul>
                <li><strong>Standard Taxi:</strong> Basic taxi service</li>
                <li><strong>Standard:</strong> Standard ride service</li>
                <li><strong>Premium:</strong> Premium ride service with higher rates</li>
                <li>Other custom services as configured in your system</li>
            </ul>
            <p class="text-muted"><small>Note: The actual service names in the dropdown depend on what services you have configured in your system.</small></p>
            
            <h6 class="mt-4"><i class="fa fa-calculator"></i> Pricing Calculation</h6>
            <p><strong>Total Fare = Base Fare + (Distance × Per KM Rate) + (Duration × Per Minute Rate)</strong></p>
            <p>If calculated fare is less than Minimum Fare, Minimum Fare is charged instead.</p>
            <p class="text-info"><i class="fa fa-info-circle"></i> <strong>Note:</strong> Tariff pricing overrides Service pricing when a matching tariff rule is found. If no tariff matches, the system falls back to Service model pricing.</p>
            
            <h6 class="mt-4"><i class="fa fa-sitemap"></i> How Tariffs Relate to Other Modules</h6>
            <ul>
                <li><strong>Service:</strong> Tariffs can be linked to specific services (e.g., Standard, Premium). If linked, the tariff applies only to that service type.</li>
                <li><strong>Zone:</strong> Tariffs can be zone-specific (e.g., Zone 1 has different rates than Zone 2). Leave blank for zone-agnostic pricing.</li>
                <li><strong>Vehicle Type:</strong> Tariffs can vary by vehicle type (e.g., Sedan vs SUV). Leave blank to apply to all vehicle types.</li>
                <li><strong>Order:</strong> When an order is created, the system finds the most specific matching tariff (zone + service + vehicle type) and uses it for pricing.</li>
                <li><strong>Priority:</strong> More specific tariffs (with all criteria) take priority over general tariffs (with fewer criteria).</li>
            </ul>
            <p class="text-muted"><small><strong>Example:</strong> A tariff with Zone=Zone 1, Service=Standard, Vehicle Type=Sedan will be used for Standard Sedan rides in Zone 1, even if general tariffs exist.</small></p>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Create specific rules first (with zone/service/vehicle type), then general fallback rules</li>
                <li>Set minimum fare to cover base costs and ensure profitability</li>
                <li>Test tariff rules with sample rides before activating</li>
                <li>Review and update rates periodically based on market conditions</li>
                <li>Keep at least one general rule active as fallback</li>
            </ul>
        `
    },
    'dispatch': {
        title: 'Dispatch Console Guide',
        content: `
            <h6><i class="fa fa-tachometer-alt"></i> Overview</h6>
            <p>The Dispatch Console is your command center for managing rides in real-time. You can track vehicles, create bookings, assign drivers, and monitor the entire dispatch operation.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Real-time Vehicle Tracking:</strong> See all vehicles on the map with live locations</li>
                <li><strong>Heatmap Visualization:</strong> View demand and supply hotspots</li>
                <li><strong>Manual Booking:</strong> Create bookings on behalf of customers</li>
                <li><strong>Driver Assignment:</strong> Manually assign or use auto-assignment</li>
                <li><strong>Dispatcher Chat:</strong> Communicate with drivers in real-time</li>
                <li><strong>SOS Alerts:</strong> Monitor and respond to emergency alerts</li>
                <li><strong>Auto-Dispatch:</strong> Configure intelligent driver assignment rules</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-map"></i> Map Features</h6>
            <ul>
                <li><strong>Vehicle Markers:</strong> Each vehicle is shown as a marker on the map</li>
                <li><strong>Color Coding:</strong> Different colors indicate vehicle/driver status (Online, Offline, Busy, On Trip)</li>
                <li><strong>Heatmap Overlay:</strong> Toggle heatmap to see demand/supply patterns</li>
                <li><strong>Filters:</strong> Filter vehicles by status, zone, or vehicle type</li>
                <li><strong>Click Vehicle:</strong> Click on a vehicle marker to see driver details and current order</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Creating Bookings</h6>
            <ol>
                <li>Enter customer phone/name and select from search results</li>
                <li>Enter pickup and drop addresses (or click on map to set locations)</li>
                <li>Select vehicle type (Sedan, SUV, etc.)</li>
                <li>System calculates distance and estimated fare automatically</li>
                <li>Choose payment mode (Cash, Card, or Wallet)</li>
                <li>Select driver manually or enable auto-assignment</li>
                <li>Click "Create Booking" to complete</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-users"></i> Driver Assignment</h6>
            <ul>
                <li><strong>Manual Assignment:</strong> Select a driver from available drivers list</li>
                <li><strong>Auto Assignment:</strong> System automatically assigns best matching driver based on rules</li>
                <li><strong>Suggested Drivers:</strong> View list of recommended drivers based on proximity and rules</li>
                <li><strong>Reassignment:</strong> Change driver assignment if needed (e.g., driver unavailable)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-fire"></i> Heatmap</h6>
            <ul>
                <li><strong>Demand Heatmap:</strong> Shows areas with high booking demand (red = high, green = low)</li>
                <li><strong>Supply Heatmap:</strong> Shows areas with high driver concentration</li>
                <li>Use heatmaps to identify areas needing more drivers or marketing</li>
            </ul>
        `
    },
    'dispatch-rules': {
        title: 'Dispatch Rules Guide',
        content: `
            <h6><i class="fa fa-cog"></i> Overview</h6>
            <p>Dispatch Rules allow you to configure how drivers are automatically assigned to orders based on various criteria like zone, service, vehicle type, distance, and driver ratings.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Zone-based Rules:</strong> Different rules for different zones</li>
                <li><strong>Service-based Rules:</strong> Rules specific to service types</li>
                <li><strong>Vehicle Type Rules:</strong> Rules for specific vehicle categories</li>
                <li><strong>Priority System:</strong> Rules with higher priority are applied first</li>
                <li><strong>Time-based Rules:</strong> Rules active during specific times/days</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Name</dt>
                <dd class="col-sm-8">Descriptive name for the rule (e.g., "Zone 1 Priority")</dd>
                
                <dt class="col-sm-4">Priority</dt>
                <dd class="col-sm-8">Rule priority: Critical > High > Normal > Low (higher priority rules are checked first)</dd>
                
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Specific zone this rule applies to (leave blank for all zones)</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type this rule applies to (leave blank for all services)</dd>
                
                <dt class="col-sm-4">Vehicle Type</dt>
                <dd class="col-sm-8">Vehicle category this rule applies to (leave blank for all types)</dd>
                
                <dt class="col-sm-4">Max Distance (km)</dt>
                <dd class="col-sm-8">Maximum distance from pickup location to consider a driver</dd>
                
                <dt class="col-sm-4">Max Drivers to Notify</dt>
                <dd class="col-sm-8">Maximum number of drivers to notify for an order</dd>
                
                <dt class="col-sm-4">Min Rating</dt>
                <dd class="col-sm-8">Minimum driver rating required (0-5 scale)</dd>
                
                <dt class="col-sm-4">Prefer Online Drivers</dt>
                <dd class="col-sm-8">Prioritize drivers who are currently online</dd>
                
                <dt class="col-sm-4">Prefer Verified Drivers</dt>
                <dd class="col-sm-8">Prioritize drivers with verified documents</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How Rules Work</h6>
            <ol>
                <li>When an order is created, system checks all active rules</li>
                <li>Rules are evaluated in priority order (Critical → High → Normal → Low)</li>
                <li>Rules matching the order's zone/service/vehicle type are applied</li>
                <li>Drivers are filtered based on rule criteria (distance, rating, etc.)</li>
                <li>Best matching drivers are selected and notified</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Create specific rules first (with zone/service), then general rules</li>
                <li>Use higher priority for important rules</li>
                <li>Set reasonable max distance to ensure quick pickup</li>
                <li>Require minimum rating to maintain service quality</li>
                <li>Test rules using the algorithm test feature</li>
            </ul>
        `
    },
    'dispatch-chat': {
        title: 'Dispatcher Chat Guide',
        content: `
            <h6><i class="fa fa-comments"></i> Overview</h6>
            <p>The Dispatcher Chat allows you to communicate directly with drivers in real-time, providing instructions, updates, and support.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Driver List:</strong> View all drivers with unread message indicators</li>
                <li><strong>Real-time Messaging:</strong> Send and receive messages instantly</li>
                <li><strong>Order Context:</strong> Link messages to specific orders</li>
                <li><strong>Read Receipts:</strong> See when messages are read</li>
                <li><strong>Message History:</strong> View complete conversation history</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> How to Use</h6>
            <ol>
                <li><strong>Select Driver:</strong> Click on a driver from the left panel</li>
                <li><strong>View Messages:</strong> See conversation history with that driver</li>
                <li><strong>Send Message:</strong> Type your message and click Send</li>
                <li><strong>Link to Order:</strong> Optionally link message to a specific order</li>
                <li><strong>Monitor Unread:</strong> Check unread count badge for new messages</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Use Cases</h6>
            <ul>
                <li>Provide pickup instructions to drivers</li>
                <li>Notify drivers about special customer requirements</li>
                <li>Coordinate during emergencies</li>
                <li>Answer driver questions</li>
                <li>Send route updates or traffic alerts</li>
            </ul>
        `
    },
    'dispatch-sos': {
        title: 'SOS Alerts Guide',
        content: `
            <h6><i class="fa fa-exclamation-triangle"></i> Overview</h6>
            <p>The SOS Alerts dashboard helps you monitor and respond to emergency situations reported by drivers or customers.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Active Alerts:</strong> View all active emergency alerts</li>
                <li><strong>Alert History:</strong> Review resolved alerts</li>
                <li><strong>Quick Actions:</strong> Acknowledge and resolve alerts</li>
                <li><strong>Alert Details:</strong> View location, type, and related order information</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Alert Types</h6>
            <ul>
                <li><strong>Emergency:</strong> General emergency situation</li>
                <li><strong>Accident:</strong> Vehicle accident reported</li>
                <li><strong>Safety:</strong> Safety concern or threat</li>
                <li><strong>Other:</strong> Other emergency situations</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> Alert Status</h6>
            <ul>
                <li><strong>Pending:</strong> New alert, not yet acknowledged</li>
                <li><strong>Acknowledged:</strong> Alert has been reviewed</li>
                <li><strong>Resolved:</strong> Issue has been resolved</li>
                <li><strong>False Alarm:</strong> Alert was not a real emergency</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-hand-pointer"></i> How to Respond</h6>
            <ol>
                <li><strong>View Alert:</strong> Click on an alert to see details (location, type, reporter)</li>
                <li><strong>Acknowledge:</strong> Click "Acknowledge" to mark as reviewed</li>
                <li><strong>Take Action:</strong> Contact driver/customer, dispatch help if needed</li>
                <li><strong>Resolve:</strong> Click "Resolve" and add resolution notes</li>
            </ol>
        `
    },
    'dispatch-algorithm': {
        title: 'Auto-Dispatch Algorithm Guide',
        content: `
            <h6><i class="fa fa-robot"></i> Overview</h6>
            <p>The Auto-Dispatch Algorithm automatically assigns drivers to pending orders based on configured rules and criteria.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Intelligent Matching:</strong> Finds best driver based on multiple factors</li>
                <li><strong>Configurable Rules:</strong> Customize matching criteria</li>
                <li><strong>Algorithm Testing:</strong> Test algorithm before applying</li>
                <li><strong>Batch Processing:</strong> Run algorithm for all pending orders</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Configuration Options</h6>
            <dl class="row">
                <dt class="col-sm-4">Max Distance (km)</dt>
                <dd class="col-sm-8">Maximum distance from pickup to consider a driver</dd>
                
                <dt class="col-sm-4">Max Drivers to Notify</dt>
                <dd class="col-sm-8">Number of drivers to notify for each order</dd>
                
                <dt class="col-sm-4">Min Rating</dt>
                <dd class="col-sm-8">Minimum driver rating required (0-5)</dd>
                
                <dt class="col-sm-4">Assignment Timeout</dt>
                <dd class="col-sm-8">Time to wait before trying next driver (seconds)</dd>
                
                <dt class="col-sm-4">Retry Attempts</dt>
                <dd class="col-sm-8">Number of times to retry if assignment fails</dd>
                
                <dt class="col-sm-4">Prefer Online Drivers</dt>
                <dd class="col-sm-8">Prioritize drivers who are currently online</dd>
                
                <dt class="col-sm-4">Prefer Verified Drivers</dt>
                <dd class="col-sm-8">Prioritize drivers with verified documents</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>System identifies pending orders without assigned drivers</li>
                <li>For each order, applicable dispatch rules are evaluated</li>
                <li>Drivers are filtered based on distance, rating, and availability</li>
                <li>Best matching driver is automatically assigned</li>
                <li>Driver receives notification about the assignment</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-flask"></i> Testing Algorithm</h6>
            <p>Use the "Test Algorithm" button to see which drivers would be suggested for a test scenario without actually assigning them.</p>
            
            <h6 class="mt-4"><i class="fa fa-play"></i> Running Algorithm</h6>
            <p>Click "Run Algorithm Now" to automatically assign drivers to all pending orders. The system will show how many orders were successfully assigned.</p>
        `
    },
    'pricing-rules': {
        title: 'Pricing Rules Guide',
        content: `
            <h6><i class="fa fa-cog"></i> Overview</h6>
            <p>Pricing Rules allow you to create dynamic pricing adjustments based on various factors like zone, service, vehicle type, time of day, and day of week. These rules modify the base tariff pricing.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Zone-based Rules:</strong> Apply different multipliers to specific zones</li>
                <li><strong>Service-based Rules:</strong> Adjust pricing for specific services</li>
                <li><strong>Vehicle Type Rules:</strong> Different pricing for different vehicle types</li>
                <li><strong>Time-based Rules:</strong> Peak hours, night charges, day-of-week pricing</li>
                <li><strong>Priority System:</strong> Rules with higher priority are applied first</li>
                <li><strong>Multiplier & Fixed Charges:</strong> Apply percentage increases or fixed charges</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Rule Type</dt>
                <dd class="col-sm-8"><strong>Surge:</strong> Demand-based pricing<br>
                    <strong>Zone:</strong> Zone-specific pricing<br>
                    <strong>Time:</strong> Time-based pricing (peak hours, night)<br>
                    <strong>Service:</strong> Service-specific pricing<br>
                    <strong>Vehicle:</strong> Vehicle type-specific pricing</dd>
                
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Specific zone this rule applies to (leave blank for all zones)</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type this rule applies to (leave blank for all services)</dd>
                
                <dt class="col-sm-4">Vehicle Type</dt>
                <dd class="col-sm-8">Vehicle category this rule applies to (leave blank for all types)</dd>
                
                <dt class="col-sm-4">Time Start/End</dt>
                <dd class="col-sm-8">Time range for time-based rules (e.g., 18:00-22:00 for peak hours)</dd>
                
                <dt class="col-sm-4">Day of Week</dt>
                <dd class="col-sm-8">Days when rule applies (0=Monday, 6=Sunday). Leave empty for all days.</dd>
                
                <dt class="col-sm-4">Multiplier</dt>
                <dd class="col-sm-8">Price multiplier (e.g., 1.2 = 20% increase, 0.9 = 10% discount)</dd>
                
                <dt class="col-sm-4">Fixed Charge</dt>
                <dd class="col-sm-8">Fixed amount to add/subtract from fare (can be negative for discounts)</dd>
                
                <dt class="col-sm-4">Priority</dt>
                <dd class="col-sm-8">Rule priority: Higher numbers = higher priority (applied first)</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active rules are applied to pricing calculations. Inactive rules are ignored.</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How Rules Work</h6>
            <ol>
                <li>When calculating fare, system finds all active pricing rules matching the order</li>
                <li>Rules are sorted by priority (highest first)</li>
                <li>Each matching rule is applied in order</li>
                <li>Multipliers are multiplied together (e.g., 1.2 × 1.1 = 1.32 = 32% increase)</li>
                <li>Fixed charges are added/subtracted</li>
                <li>Final fare = (Base Fare × All Multipliers) + All Fixed Charges</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Examples</h6>
            <ul>
                <li><strong>Peak Hour Rule:</strong> Type=Time, Time=18:00-22:00, Multiplier=1.2 (20% increase during peak hours)</li>
                <li><strong>Weekend Rule:</strong> Type=Time, Days=[5,6] (Saturday, Sunday), Multiplier=1.15 (15% increase on weekends)</li>
                <li><strong>Zone Premium:</strong> Type=Zone, Zone=Zone 1, Multiplier=1.1 (10% premium for Zone 1)</li>
                <li><strong>Service Discount:</strong> Type=Service, Service=Standard, Multiplier=0.95 (5% discount for Standard service)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Create specific rules first (with zone/service/vehicle), then general rules</li>
                <li>Use higher priority for important rules</li>
                <li>Test rules using the Pricing Simulator before activating</li>
                <li>Monitor pricing impact and adjust multipliers as needed</li>
                <li>Use fixed charges sparingly (prefer multipliers for percentage changes)</li>
            </ul>
        `
    },
    'surge-pricing': {
        title: 'Surge Pricing Guide',
        content: `
            <h6><i class="fa fa-chart-line"></i> Overview</h6>
            <p>Surge Pricing allows you to dynamically adjust pricing based on demand levels in specific zones. When demand is high and supply is low, surge pricing automatically increases fares to balance supply and demand.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Demand-based Pricing:</strong> Automatically adjust prices based on demand levels</li>
                <li><strong>Zone-specific:</strong> Set different surge pricing for different zones</li>
                <li><strong>Time-based Activation:</strong> Set when surge pricing becomes active</li>
                <li><strong>Automatic Expiry:</strong> Set expiration time or leave indefinite</li>
                <li><strong>Demand Levels:</strong> Low, Medium, High, Very High</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Geographic zone where surge pricing applies (required)</dd>
                
                <dt class="col-sm-4">Demand Level</dt>
                <dd class="col-sm-8"><strong>Low:</strong> Normal demand (multiplier ~1.0)<br>
                    <strong>Medium:</strong> Moderate demand (multiplier ~1.2-1.5)<br>
                    <strong>High:</strong> High demand (multiplier ~1.5-2.0)<br>
                    <strong>Very High:</strong> Very high demand (multiplier ~2.0+)</dd>
                
                <dt class="col-sm-4">Multiplier</dt>
                <dd class="col-sm-8">Price multiplier (e.g., 1.5 = 50% increase, 2.0 = 100% increase). Typically ranges from 1.0 to 3.0.</dd>
                
                <dt class="col-sm-4">Active From</dt>
                <dd class="col-sm-8">Date and time when surge pricing becomes active (required)</dd>
                
                <dt class="col-sm-4">Active Until</dt>
                <dd class="col-sm-8">Date and time when surge pricing expires. Leave empty for indefinite (manual deactivation required).</dd>
                
                <dt class="col-sm-4">Notes</dt>
                <dd class="col-sm-8">Optional notes explaining why surge was activated (e.g., "Rush hour", "Event nearby", "Weather conditions")</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Activate Surge:</strong> Create a surge pricing rule for a zone with demand level and multiplier</li>
                <li><strong>Set Time Range:</strong> Set when surge becomes active and when it expires</li>
                <li><strong>Automatic Application:</strong> When calculating fare, system checks for active surge pricing in the zone</li>
                <li><strong>Price Adjustment:</strong> Base fare is multiplied by surge multiplier</li>
                <li><strong>Expiration:</strong> Surge automatically expires at "Active Until" time, or can be manually deactivated</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Use Cases</h6>
            <ul>
                <li><strong>Rush Hour:</strong> Activate surge during morning/evening rush hours</li>
                <li><strong>Events:</strong> Increase pricing during concerts, sports events, festivals</li>
                <li><strong>Weather:</strong> Activate during bad weather when demand spikes</li>
                <li><strong>Holidays:</strong> Higher pricing during holidays and special occasions</li>
                <li><strong>Supply Shortage:</strong> When there are fewer drivers available than usual</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-calculator"></i> Example</h6>
            <p><strong>Scenario:</strong> Zone 1, Rush Hour Surge</p>
            <ul>
                <li>Zone: Zone 1</li>
                <li>Demand Level: High</li>
                <li>Multiplier: 1.5 (50% increase)</li>
                <li>Active From: Today 17:00</li>
                <li>Active Until: Today 20:00</li>
            </ul>
            <p><strong>Result:</strong> All rides in Zone 1 between 5 PM and 8 PM will have 50% price increase.</p>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Monitor demand patterns to identify when surge is needed</li>
                <li>Set reasonable multipliers (1.2-2.0) to avoid customer dissatisfaction</li>
                <li>Use "Active Until" to automatically expire surge after events</li>
                <li>Add notes to track why surge was activated</li>
                <li>Review surge pricing impact on customer satisfaction</li>
            </ul>
        `
    },
    'corporate-discounts': {
        title: 'Corporate Discounts Guide',
        content: `
            <h6><i class="fa fa-office-building"></i> Overview</h6>
            <p>Corporate Discounts allow you to offer special pricing to corporate accounts. You can create percentage-based or fixed-amount discounts that apply automatically to corporate customers.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Percentage Discounts:</strong> Apply percentage-based discounts (e.g., 10% off)</li>
                <li><strong>Fixed Discounts:</strong> Apply fixed amount discounts (e.g., $5 off)</li>
                <li><strong>Minimum Order Value:</strong> Set minimum order value to qualify for discount</li>
                <li><strong>Maximum Discount Cap:</strong> Cap the maximum discount amount for percentage discounts</li>
                <li><strong>Time-based Validity:</strong> Set discount validity period</li>
                <li><strong>Account-specific or Global:</strong> Apply to specific corporate account or all corporate accounts</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Name</dt>
                <dd class="col-sm-8">Descriptive name for the discount (e.g., "Corporate 10% Off")</dd>
                
                <dt class="col-sm-4">Discount Type</dt>
                <dd class="col-sm-8"><strong>Percentage:</strong> Percentage-based discount (e.g., 10% = 10% off)<br>
                    <strong>Fixed:</strong> Fixed amount discount (e.g., 50 = $50 off)</dd>
                
                <dt class="col-sm-4">Discount Value</dt>
                <dd class="col-sm-8">Discount amount: percentage (e.g., 10) or fixed amount (e.g., 50.00)</dd>
                
                <dt class="col-sm-4">Minimum Order Value</dt>
                <dd class="col-sm-8">Minimum order value required to qualify for discount (e.g., 100 = orders over $100)</dd>
                
                <dt class="col-sm-4">Maximum Discount Amount</dt>
                <dd class="col-sm-8">Maximum discount amount for percentage discounts (e.g., 20 = max $20 discount even if 10% would be more)</dd>
                
                <dt class="col-sm-4">Valid From</dt>
                <dd class="col-sm-8">Date when discount becomes active (required)</dd>
                
                <dt class="col-sm-4">Valid Until</dt>
                <dd class="col-sm-8">Date when discount expires. Leave empty for indefinite discount.</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active discounts are applied automatically. Inactive discounts are ignored.</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Discount:</strong> Define discount type, value, and conditions</li>
                <li><strong>Set Validity:</strong> Set when discount is valid (from/until dates)</li>
                <li><strong>Activate:</strong> Set status to Active</li>
                <li><strong>Automatic Application:</strong> When corporate customer places order, system checks for applicable discounts</li>
                <li><strong>Discount Calculation:</strong> Discount is calculated and applied to order total</li>
                <li><strong>Expiration:</strong> Discount automatically expires at "Valid Until" date</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-calculator"></i> Examples</h6>
            <p><strong>Example 1: Percentage Discount</strong></p>
            <ul>
                <li>Type: Percentage</li>
                <li>Value: 10 (10% off)</li>
                <li>Min Order: 100</li>
                <li>Max Discount: 20</li>
                <li>Order Value: $150</li>
                <li>Calculation: 10% of $150 = $15 (within $20 cap)</li>
                <li>Final Discount: $15</li>
            </ul>
            
            <p><strong>Example 2: Fixed Discount</strong></p>
            <ul>
                <li>Type: Fixed</li>
                <li>Value: 25 ($25 off)</li>
                <li>Min Order: 50</li>
                <li>Order Value: $75</li>
                <li>Final Discount: $25</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set minimum order value to ensure profitability</li>
                <li>Use maximum discount cap for percentage discounts to control costs</li>
                <li>Set expiration dates for promotional discounts</li>
                <li>Use descriptive names to identify discount purpose</li>
                <li>Review discount usage and impact regularly</li>
            </ul>
        `
    },
    'corporate-accounts': {
        title: 'Corporate Accounts Guide',
        content: `
            <h6><i class="fa fa-building"></i> Overview</h6>
            <p>Corporate Accounts allow you to manage business customers who receive special pricing and billing arrangements. You can create corporate accounts, assign customers to them, and configure credit limits and payment terms.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Company Management:</strong> Create and manage corporate accounts with company details</li>
                <li><strong>Customer Assignment:</strong> Assign individual customers to corporate accounts</li>
                <li><strong>Credit Limits:</strong> Set credit limits for postpaid accounts</li>
                <li><strong>Payment Terms:</strong> Configure prepaid, postpaid, or monthly invoice payment terms</li>
                <li><strong>Billing Information:</strong> Manage separate billing contact and address</li>
                <li><strong>Account Status:</strong> Activate, deactivate, or suspend corporate accounts</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Company Name</dt>
                <dd class="col-sm-8">Official name of the corporate account (required)</dd>
                
                <dt class="col-sm-4">Company Email</dt>
                <dd class="col-sm-8">Primary email address for the company</dd>
                
                <dt class="col-sm-4">Company Phone</dt>
                <dd class="col-sm-8">Primary phone number for the company</dd>
                
                <dt class="col-sm-4">Company Address</dt>
                <dd class="col-sm-8">Physical address of the company</dd>
                
                <dt class="col-sm-4">Tax ID / VAT Number</dt>
                <dd class="col-sm-8">Tax identification or VAT number for billing</dd>
                
                <dt class="col-sm-4">Contact Person</dt>
                <dd class="col-sm-8">Primary contact person's name, email, and phone</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8"><strong>Active:</strong> Account is operational<br>
                    <strong>Inactive:</strong> Account is temporarily disabled<br>
                    <strong>Suspended:</strong> Account is suspended (usually for non-payment)</dd>
                
                <dt class="col-sm-4">Payment Terms</dt>
                <dd class="col-sm-8"><strong>Prepaid:</strong> Customer pays before rides<br>
                    <strong>Postpaid:</strong> Customer pays after rides (requires credit limit)<br>
                    <strong>Monthly Invoice:</strong> Monthly billing cycle</dd>
                
                <dt class="col-sm-4">Credit Limit</dt>
                <dd class="col-sm-8">Maximum outstanding balance allowed for postpaid accounts. Leave empty for unlimited credit.</dd>
                
                <dt class="col-sm-4">Current Balance</dt>
                <dd class="col-sm-8">Current outstanding balance for the account</dd>
                
                <dt class="col-sm-4">Billing Information</dt>
                <dd class="col-sm-8">Separate billing contact and address (can differ from company address)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Account:</strong> Create a new corporate account with company details</li>
                <li><strong>Configure Settings:</strong> Set payment terms, credit limit, and status</li>
                <li><strong>Assign Customers:</strong> Link individual customers to the corporate account (via customer edit page)</li>
                <li><strong>Create Discounts:</strong> Create corporate discounts linked to this account (in Corporate Discounts page)</li>
                <li><strong>Automatic Application:</strong> When assigned customers book rides, discounts are automatically applied</li>
                <li><strong>Billing:</strong> Track usage and generate invoices based on payment terms</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-link"></i> Linking to Discounts</h6>
            <p>Corporate accounts can be linked to discounts in two ways:</p>
            <ul>
                <li><strong>Account-Specific:</strong> Discount applies only to customers in this specific account</li>
                <li><strong>Global:</strong> Discount applies to all corporate accounts (set Corporate Account to "All" in discount form)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set appropriate credit limits for postpaid accounts to manage risk</li>
                <li>Keep billing information separate from company address if needed</li>
                <li>Regularly review current balance for postpaid accounts</li>
                <li>Use status to temporarily disable accounts without deleting them</li>
                <li>Maintain accurate contact information for billing and support</li>
            </ul>
        `
    },
    'pricing-simulate': {
        title: 'Pricing Simulator Guide',
        content: `
            <h6><i class="fa fa-calculator"></i> Overview</h6>
            <p>The Pricing Simulator allows you to test pricing calculations before applying them to actual orders. You can simulate different scenarios and see how pricing rules, surge pricing, and discounts affect the final fare.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Scenario Testing:</strong> Test pricing for different zones, services, and vehicle types</li>
                <li><strong>Time-based Testing:</strong> Test pricing for different times (peak hours, night, weekends)</li>
                <li><strong>Detailed Breakdown:</strong> See all fare components (base, distance, duration, waiting)</li>
                <li><strong>Rule Application:</strong> See which pricing rules are applied</li>
                <li><strong>Surge Pricing:</strong> See surge multiplier and impact</li>
                <li><strong>Complete Calculation:</strong> View full calculation breakdown</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Geographic zone for the ride (required)</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type (Standard, Premium, etc.) (required)</dd>
                
                <dt class="col-sm-4">Vehicle Type</dt>
                <dd class="col-sm-8">Vehicle category (optional - leave blank to test general pricing)</dd>
                
                <dt class="col-sm-4">Distance (km)</dt>
                <dd class="col-sm-8">Ride distance in kilometers (required)</dd>
                
                <dt class="col-sm-4">Duration (minutes)</dt>
                <dd class="col-sm-8">Ride duration in minutes (required)</dd>
                
                <dt class="col-sm-4">Waiting Time (minutes)</dt>
                <dd class="col-sm-8">Driver waiting time at pickup location (optional, default: 0)</dd>
                
                <dt class="col-sm-4">Pickup Time</dt>
                <dd class="col-sm-8">Date and time of pickup (optional - uses current time if not specified). Use this to test time-based pricing rules.</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How to Use</h6>
            <ol>
                <li><strong>Enter Parameters:</strong> Fill in zone, service, distance, and duration</li>
                <li><strong>Set Pickup Time:</strong> Optionally set pickup time to test time-based rules (peak hours, night charges)</li>
                <li><strong>Click Calculate:</strong> Click "Calculate Price" button</li>
                <li><strong>Review Results:</strong> See total fare, breakdown, applied rules, and surge multiplier</li>
                <li><strong>Test Scenarios:</strong> Change parameters to test different scenarios</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Understanding Results</h6>
            <dl class="row">
                <dt class="col-sm-4">Total Fare</dt>
                <dd class="col-sm-8">Final fare after all calculations, rules, and surge pricing</dd>
                
                <dt class="col-sm-4">Base Fare</dt>
                <dd class="col-sm-8">Fixed amount charged at ride start</dd>
                
                <dt class="col-sm-4">Distance Charge</dt>
                <dd class="col-sm-8">Charge based on distance traveled</dd>
                
                <dt class="col-sm-4">Duration Charge</dt>
                <dd class="col-sm-8">Charge based on ride duration</dd>
                
                <dt class="col-sm-4">Waiting Charge</dt>
                <dd class="col-sm-8">Charge for driver waiting time</dd>
                
                <dt class="col-sm-4">Surge Multiplier</dt>
                <dd class="col-sm-8">Active surge pricing multiplier (1.0 = no surge)</dd>
                
                <dt class="col-sm-4">Pricing Rules Applied</dt>
                <dd class="col-sm-8">Number of pricing rules that were applied</dd>
                
                <dt class="col-sm-4">Applied Rules</dt>
                <dd class="col-sm-8">List of all pricing rules that were applied (with type and name)</dd>
                
                <dt class="col-sm-4">Calculation Details</dt>
                <dd class="col-sm-8">Complete JSON breakdown of all calculations</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Testing Scenarios</h6>
            <ul>
                <li><strong>Peak Hour Test:</strong> Set pickup time during peak hours (e.g., 18:00) to see peak hour pricing rules</li>
                <li><strong>Night Charge Test:</strong> Set pickup time during night hours to see night charge rules</li>
                <li><strong>Weekend Test:</strong> Set pickup time on Saturday/Sunday to see weekend pricing</li>
                <li><strong>Surge Test:</strong> Test in zones with active surge pricing to see surge multiplier</li>
                <li><strong>Zone Comparison:</strong> Test same ride in different zones to compare pricing</li>
                <li><strong>Service Comparison:</strong> Test same ride with different services to compare rates</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Test pricing changes before activating new rules</li>
                <li>Compare pricing across different zones and services</li>
                <li>Test time-based rules by setting different pickup times</li>
                <li>Use realistic distance and duration values</li>
                <li>Review applied rules to understand pricing calculation</li>
            </ul>
        `
    },
    'corporate-employees': {
        title: 'Employee Whitelisting Guide',
        content: `
            <h6><i class="fa fa-users"></i> Overview</h6>
            <p>The Employee Whitelisting module allows you to manage which employees from a corporate account can make bookings. You can set spending limits, approval requirements, and department assignments for each employee.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Employee Management:</strong> Add employees to corporate account whitelist</li>
                <li><strong>Spending Limits:</strong> Set monthly spending limits per employee</li>
                <li><strong>Approval Workflow:</strong> Configure if bookings require approval</li>
                <li><strong>Department Assignment:</strong> Assign employees to departments/cost centers</li>
                <li><strong>Access Control:</strong> Enable/disable booking permissions per employee</li>
                <li><strong>Spending Tracking:</strong> Monitor current month spending vs. limits</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Customer</dt>
                <dd class="col-sm-8">Select an existing customer to add as employee (required)</dd>
                
                <dt class="col-sm-4">Employee ID</dt>
                <dd class="col-sm-8">Company's internal employee ID (optional)</dd>
                
                <dt class="col-sm-4">Employee Name</dt>
                <dd class="col-sm-8">Employee's full name (auto-filled from customer if not provided)</dd>
                
                <dt class="col-sm-4">Department</dt>
                <dd class="col-sm-8">Department/cost center the employee belongs to</dd>
                
                <dt class="col-sm-4">Cost Center</dt>
                <dd class="col-sm-8">Cost center code for accounting purposes</dd>
                
                <dt class="col-sm-4">Monthly Spending Limit</dt>
                <dd class="col-sm-8">Maximum amount employee can spend per month. Leave empty for unlimited.</dd>
                
                <dt class="col-sm-4">Current Month Spending</dt>
                <dd class="col-sm-8">Total spending for current month (read-only, auto-calculated)</dd>
                
                <dt class="col-sm-4">Active</dt>
                <dd class="col-sm-8">Whether employee is active and can access corporate features</dd>
                
                <dt class="col-sm-4">Can Book</dt>
                <dd class="col-sm-8">Whether employee has permission to make bookings</dd>
                
                <dt class="col-sm-4">Requires Approval</dt>
                <dd class="col-sm-8">Whether employee's bookings require manager approval</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Add Employee:</strong> Select a customer and add them to the corporate account whitelist</li>
                <li><strong>Configure Settings:</strong> Set spending limits, department, and approval requirements</li>
                <li><strong>Monitor Usage:</strong> Track current month spending against limits</li>
                <li><strong>Manage Access:</strong> Enable/disable employee access or booking permissions</li>
                <li><strong>Remove Employee:</strong> Remove from whitelist if no longer needed</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set appropriate spending limits based on employee role and department</li>
                <li>Use approval workflow for high-value bookings or sensitive departments</li>
                <li>Regularly review spending to ensure limits are appropriate</li>
                <li>Assign employees to departments for better cost tracking</li>
                <li>Keep employee information up to date</li>
            </ul>
        `
    },
    'corporate-departments': {
        title: 'Department Management Guide',
        content: `
            <h6><i class="fa fa-sitemap"></i> Overview</h6>
            <p>The Department Management module allows you to organize corporate accounts into departments and cost centers. You can set spending limits, assign managers, and configure approval workflows per department.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Department Creation:</strong> Create departments with codes and descriptions</li>
                <li><strong>Cost Center Management:</strong> Link departments to cost centers for accounting</li>
                <li><strong>Spending Limits:</strong> Set monthly spending limits per department</li>
                <li><strong>Manager Assignment:</strong> Assign department managers</li>
                <li><strong>Approval Workflow:</strong> Configure department-level approval requirements</li>
                <li><strong>Employee Assignment:</strong> Assign employees to departments</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Department Name</dt>
                <dd class="col-sm-8">Name of the department (required, unique per account)</dd>
                
                <dt class="col-sm-4">Department Code</dt>
                <dd class="col-sm-8">Short code/identifier for the department (optional)</dd>
                
                <dt class="col-sm-4">Cost Center</dt>
                <dd class="col-sm-8">Cost center code for accounting/finance systems</dd>
                
                <dt class="col-sm-4">Cost Center Name</dt>
                <dd class="col-sm-8">Full name of the cost center</dd>
                
                <dt class="col-sm-4">Description</dt>
                <dd class="col-sm-8">Description of the department's purpose</dd>
                
                <dt class="col-sm-4">Monthly Spending Limit</dt>
                <dd class="col-sm-8">Maximum amount department can spend per month. Leave empty for unlimited.</dd>
                
                <dt class="col-sm-4">Current Month Spending</dt>
                <dd class="col-sm-8">Total spending for current month (read-only, auto-calculated)</dd>
                
                <dt class="col-sm-4">Requires Approval</dt>
                <dd class="col-sm-8">Whether bookings from this department require manager approval</dd>
                
                <dt class="col-sm-4">Manager Name</dt>
                <dd class="col-sm-8">Name of the department manager</dd>
                
                <dt class="col-sm-4">Manager Email</dt>
                <dd class="col-sm-8">Email address of the department manager</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Department:</strong> Add a new department with name and code</li>
                <li><strong>Configure Cost Center:</strong> Link to cost center for accounting integration</li>
                <li><strong>Set Limits:</strong> Configure spending limits and approval requirements</li>
                <li><strong>Assign Manager:</strong> Set department manager for approvals</li>
                <li><strong>Assign Employees:</strong> Employees can be assigned to departments when added</li>
                <li><strong>Monitor Usage:</strong> Track department spending and bookings</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Use consistent naming conventions for departments</li>
                <li>Link departments to cost centers for accurate accounting</li>
                <li>Set realistic spending limits based on department needs</li>
                <li>Assign managers who can approve bookings promptly</li>
                <li>Regularly review department spending and adjust limits</li>
            </ul>
        `
    },
    'corporate-bookings': {
        title: 'Corporate Bookings Guide',
        content: `
            <h6><i class="fa fa-calendar-check-o"></i> Overview</h6>
            <p>The Corporate Bookings panel (Receptionist Panel) allows you to view, manage, and approve corporate bookings. This is where receptionists and managers can see all corporate bookings and handle approval workflows.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Booking Overview:</strong> View all corporate bookings in one place</li>
                <li><strong>Approval Workflow:</strong> Approve or reject pending bookings</li>
                <li><strong>Status Filtering:</strong> Filter by approval status (pending, approved, rejected)</li>
                <li><strong>Booking Details:</strong> View complete booking information</li>
                <li><strong>Real-time Updates:</strong> See latest booking status and approvals</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Approval Status</h6>
            <dl class="row">
                <dt class="col-sm-4">Pending</dt>
                <dd class="col-sm-8">Booking is awaiting approval from manager</dd>
                
                <dt class="col-sm-4">Approved</dt>
                <dd class="col-sm-8">Booking has been approved and can proceed</dd>
                
                <dt class="col-sm-4">Rejected</dt>
                <dd class="col-sm-8">Booking was rejected (reason provided)</dd>
                
                <dt class="col-sm-4">Not Required</dt>
                <dd class="col-sm-8">Booking does not require approval (auto-approved)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>View Bookings:</strong> See all corporate bookings with filters</li>
                <li><strong>Filter by Status:</strong> Use filter buttons to see pending, approved, or rejected bookings</li>
                <li><strong>Review Details:</strong> Click view button to see complete booking information</li>
                <li><strong>Approve/Reject:</strong> Click approve or reject button for pending bookings</li>
                <li><strong>Add Notes:</strong> Provide approval notes or rejection reason</li>
                <li><strong>Monitor Status:</strong> Track booking status changes in real-time</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Review pending approvals regularly to avoid delays</li>
                <li>Provide clear rejection reasons when declining bookings</li>
                <li>Use approval notes to document decisions</li>
                <li>Monitor booking patterns to identify issues early</li>
                <li>Coordinate with departments for approval workflows</li>
            </ul>
        `
    },
    'corporate-invoices': {
        title: 'Monthly Invoicing Guide',
        content: `
            <h6><i class="fa fa-file-text-o"></i> Overview</h6>
            <p>The Monthly Invoicing module allows you to generate, send, and track invoices for corporate accounts. You can create invoices for specific billing periods, track payments, and manage invoice status.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Invoice Generation:</strong> Generate monthly invoices for billing periods</li>
                <li><strong>Department Breakdown:</strong> See spending breakdown by department</li>
                <li><strong>Payment Tracking:</strong> Track invoice payments and status</li>
                <li><strong>Invoice Sending:</strong> Send invoices to corporate accounts</li>
                <li><strong>Status Management:</strong> Manage invoice status (draft, sent, paid, overdue)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Period Start/End</dt>
                <dd class="col-sm-8">Billing period date range (required). Only completed bookings in this period are included.</dd>
                
                <dt class="col-sm-4">Invoice Date</dt>
                <dd class="col-sm-8">Date when invoice is generated (defaults to today)</dd>
                
                <dt class="col-sm-4">Due Date</dt>
                <dd class="col-sm-8">Payment due date (defaults to 30 days from invoice date)</dd>
                
                <dt class="col-sm-4">Tax Rate</dt>
                <dd class="col-sm-8">Tax percentage to apply (e.g., 10 for 10% GST/VAT)</dd>
                
                <dt class="col-sm-4">Invoice Number</dt>
                <dd class="col-sm-8">Unique invoice number (auto-generated)</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8"><strong>Draft:</strong> Invoice created but not sent<br>
                    <strong>Sent:</strong> Invoice sent to corporate account<br>
                    <strong>Paid:</strong> Invoice fully paid<br>
                    <strong>Overdue:</strong> Past due date and not paid</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Select Period:</strong> Choose billing period start and end dates</li>
                <li><strong>Generate Invoice:</strong> System calculates total from completed bookings in period</li>
                <li><strong>Review Invoice:</strong> Check totals, department breakdown, and booking summary</li>
                <li><strong>Send Invoice:</strong> Send invoice to corporate account billing email</li>
                <li><strong>Track Payment:</strong> Mark invoice as paid when payment received</li>
                <li><strong>Monitor Status:</strong> Track overdue invoices and follow up</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Invoice Breakdown</h6>
            <p>Each invoice includes:</p>
            <ul>
                <li><strong>Subtotal:</strong> Total fare amount from all bookings</li>
                <li><strong>Discounts:</strong> Total discount amount applied</li>
                <li><strong>Tax:</strong> Tax amount calculated from tax rate</li>
                <li><strong>Total:</strong> Final invoice amount (subtotal - discounts + tax)</li>
                <li><strong>Department Breakdown:</strong> Spending breakdown by department</li>
                <li><strong>Booking Summary:</strong> Total, completed, and cancelled booking counts</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Generate invoices at the beginning of each month for previous month</li>
                <li>Review department breakdowns for cost allocation</li>
                <li>Set appropriate due dates based on payment terms</li>
                <li>Track payments promptly to update invoice status</li>
                <li>Follow up on overdue invoices regularly</li>
            </ul>
        `
    },
    'corporate-analytics': {
        title: 'Corporate Analytics Guide',
        content: `
            <h6><i class="fa fa-bar-chart"></i> Overview</h6>
            <p>The Corporate Analytics dashboard provides comprehensive insights into corporate account usage, spending patterns, and booking trends. Use this to understand usage patterns and make informed decisions.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Usage Statistics:</strong> Total bookings, completed bookings, spending</li>
                <li><strong>Approval Analytics:</strong> Track approval rates and patterns</li>
                <li><strong>Department Breakdown:</strong> See spending and bookings by department</li>
                <li><strong>Employee Analysis:</strong> Identify top employees by usage</li>
                <li><strong>Monthly Trends:</strong> Track usage trends over time</li>
                <li><strong>Date Range Filtering:</strong> Analyze specific time periods</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Statistics Explained</h6>
            <dl class="row">
                <dt class="col-sm-4">Total Bookings</dt>
                <dd class="col-sm-8">Total number of bookings in the selected period</dd>
                
                <dt class="col-sm-4">Completed Bookings</dt>
                <dd class="col-sm-8">Number of successfully completed rides</dd>
                
                <dt class="col-sm-4">Total Spending</dt>
                <dd class="col-sm-8">Total amount spent on all completed bookings</dd>
                
                <dt class="col-sm-4">Average Booking Amount</dt>
                <dd class="col-sm-8">Average fare per completed booking</dd>
                
                <dt class="col-sm-4">Pending Approvals</dt>
                <dd class="col-sm-8">Number of bookings awaiting approval</dd>
                
                <dt class="col-sm-4">Approval Rate</dt>
                <dd class="col-sm-8">Percentage of bookings that were approved</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How to Use</h6>
            <ol>
                <li><strong>Select Date Range:</strong> Choose start and end dates for analysis (default: last 30 days)</li>
                <li><strong>View Statistics:</strong> Review key metrics in the statistics cards</li>
                <li><strong>Analyze Departments:</strong> Check department breakdown for cost allocation</li>
                <li><strong>Review Employees:</strong> See top employees by bookings and spending</li>
                <li><strong>Track Trends:</strong> Review monthly trend table for patterns</li>
                <li><strong>Export Data:</strong> Use data for reporting and analysis</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Review analytics monthly to identify trends</li>
                <li>Compare periods to understand growth patterns</li>
                <li>Use department breakdowns for budget planning</li>
                <li>Monitor approval rates to optimize workflows</li>
                <li>Identify top users for recognition or policy review</li>
            </ul>
        `
    },
    'security': {
        title: 'Security Dashboard Guide',
        content: `
            <h6><i class="fa fa-shield"></i> Overview</h6>
            <p>The Security Dashboard provides a comprehensive overview of your system's security status, including critical events, audit logs, and security metrics.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Security Metrics:</strong> View critical events count, unresolved issues, audit log entries, and 2FA enabled users</li>
                <li><strong>Recent Critical Events:</strong> Monitor the latest high-priority security events</li>
                <li><strong>Security Statistics:</strong> Visual charts showing events by severity and type</li>
                <li><strong>Quick Actions:</strong> Resolve security events directly from the dashboard</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Understanding Metrics</h6>
            <dl class="row">
                <dt class="col-sm-4">Critical Events</dt>
                <dd class="col-sm-8">High-priority security incidents requiring immediate attention (failed logins, suspicious activity, etc.)</dd>
                
                <dt class="col-sm-4">Unresolved Events</dt>
                <dd class="col-sm-8">Security events that haven't been reviewed or resolved yet</dd>
                
                <dt class="col-sm-4">Audit Logs</dt>
                <dd class="col-sm-8">Total number of logged system activities and user actions</dd>
                
                <dt class="col-sm-4">2FA Enabled</dt>
                <dd class="col-sm-8">Number of users who have enabled two-factor authentication</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Monitor Metrics:</strong> Check the dashboard regularly for critical events and security trends</li>
                <li><strong>Review Events:</strong> Click on "Security Events" to view detailed event information</li>
                <li><strong>Resolve Issues:</strong> Use the "Resolve" button to mark events as resolved after investigation</li>
                <li><strong>Analyze Trends:</strong> Use the charts to identify patterns in security events over time</li>
            </ol>
        `
    },
    'audit-logs': {
        title: 'Audit Logs Guide',
        content: `
            <h6><i class="fa fa-file-document"></i> Overview</h6>
            <p>The Audit Logs module provides a complete record of all system activities, user actions, and administrative changes for compliance and security monitoring.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Activity Tracking:</strong> Log all create, update, delete, view, and login actions</li>
                <li><strong>User Activity:</strong> Track actions by admin, customer, or driver users</li>
                <li><strong>Resource Tracking:</strong> Monitor changes to specific resources (orders, drivers, customers, etc.)</li>
                <li><strong>IP & Device Info:</strong> Record IP addresses and user agents for security analysis</li>
                <li><strong>Change History:</strong> View before/after values for update operations</li>
                <li><strong>Export Functionality:</strong> Export logs for compliance reporting</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Action</dt>
                <dd class="col-sm-8">Type of action performed: create, update, delete, view, login, logout, etc.</dd>
                
                <dt class="col-sm-4">Resource Type</dt>
                <dd class="col-sm-8">The type of resource affected (Order, Driver, Customer, User, etc.)</dd>
                
                <dt class="col-sm-4">Resource ID</dt>
                <dd class="col-sm-8">The specific ID of the resource that was affected</dd>
                
                <dt class="col-sm-4">User Type</dt>
                <dd class="col-sm-8">Type of user who performed the action: admin, customer, or driver</dd>
                
                <dt class="col-sm-4">IP Address</dt>
                <dd class="col-sm-8">IP address from which the action was performed</dd>
                
                <dt class="col-sm-4">Changes</dt>
                <dd class="col-sm-8">Before and after values for update operations (shown as JSON)</dd>
                
                <dt class="col-sm-4">Response Status</dt>
                <dd class="col-sm-8">HTTP response status code (200, 404, 500, etc.)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-filter"></i> Filtering & Search</h6>
            <ul>
                <li><strong>By Action:</strong> Filter logs by specific action type (create, update, delete, etc.)</li>
                <li><strong>By User Type:</strong> View logs for specific user types (admin, customer, driver)</li>
                <li><strong>By Date Range:</strong> Filter logs by date range for specific time periods</li>
                <li><strong>By Resource:</strong> Search for logs related to specific resources</li>
                <li><strong>Export:</strong> Export filtered logs to CSV for external analysis</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> Best Practices</h6>
            <ul>
                <li>Review audit logs regularly for suspicious activity</li>
                <li>Export logs monthly for compliance and backup purposes</li>
                <li>Use filters to investigate specific incidents or user activities</li>
                <li>Monitor failed login attempts and unauthorized access attempts</li>
                <li>Keep audit logs for at least 90 days for compliance</li>
            </ul>
        `
    },
    'security-events': {
        title: 'Security Events Guide',
        content: `
            <h6><i class="fa fa-exclamation-triangle"></i> Overview</h6>
            <p>The Security Events module tracks and manages security incidents, suspicious activities, and system alerts for proactive security management.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Event Tracking:</strong> Automatically record security-related events (failed logins, suspicious IPs, etc.)</li>
                <li><strong>Severity Levels:</strong> Categorize events by severity (Critical, High, Medium, Low)</li>
                <li><strong>Event Resolution:</strong> Mark events as resolved after investigation</li>
                <li><strong>Event Details:</strong> View comprehensive information about each security event</li>
                <li><strong>Filtering:</strong> Filter events by severity, type, and resolution status</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Event Types</h6>
            <dl class="row">
                <dt class="col-sm-4">Failed Login</dt>
                <dd class="col-sm-8">Multiple failed login attempts from a user or IP address</dd>
                
                <dt class="col-sm-4">Suspicious Activity</dt>
                <dd class="col-sm-8">Unusual patterns detected in user behavior or system access</dd>
                
                <dt class="col-sm-4">Unauthorized Access</dt>
                <dd class="col-sm-8">Attempts to access resources without proper permissions</dd>
                
                <dt class="col-sm-4">IP Blocked</dt>
                <dd class="col-sm-8">IP address blocked due to suspicious activity</dd>
                
                <dt class="col-sm-4">Data Breach Attempt</dt>
                <dd class="col-sm-8">Potential attempts to access sensitive data</dd>
                
                <dt class="col-sm-4">System Alert</dt>
                <dd class="col-sm-8">System-level security alerts and notifications</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Severity Levels</h6>
            <dl class="row">
                <dt class="col-sm-4">Critical</dt>
                <dd class="col-sm-8">Immediate action required - potential security breach or system compromise</dd>
                
                <dt class="col-sm-4">High</dt>
                <dd class="col-sm-8">Urgent attention needed - significant security risk</dd>
                
                <dt class="col-sm-4">Medium</dt>
                <dd class="col-sm-8">Review recommended - moderate security concern</dd>
                
                <dt class="col-sm-4">Low</dt>
                <dd class="col-sm-8">Informational - minor security event or notification</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Monitor Events:</strong> Review the security events list regularly for new incidents</li>
                <li><strong>Investigate:</strong> Click on an event to view detailed information and context</li>
                <li><strong>Take Action:</strong> Investigate the event and take appropriate security measures</li>
                <li><strong>Resolve:</strong> Mark events as resolved after investigation and remediation</li>
                <li><strong>Filter:</strong> Use severity and type filters to focus on high-priority events</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-shield"></i> Best Practices</h6>
            <ul>
                <li>Review critical and high-severity events immediately</li>
                <li>Resolve events promptly after investigation</li>
                <li>Document actions taken for resolved events</li>
                <li>Monitor patterns in security events to identify trends</li>
                <li>Set up alerts for critical severity events</li>
            </ul>
        `
    },
    'sessions': {
        title: 'User Sessions Guide',
        content: `
            <h6><i class="fa fa-desktop"></i> Overview</h6>
            <p>The User Sessions module allows you to monitor and manage active user sessions across the platform, including admin, customer, and driver sessions.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Session Monitoring:</strong> View all active user sessions in real-time</li>
                <li><strong>User Type Filtering:</strong> Filter sessions by user type (admin, customer, driver)</li>
                <li><strong>Device Information:</strong> View device details, IP addresses, and user agents</li>
                <li><strong>Session Management:</strong> Revoke individual sessions or all sessions for a user</li>
                <li><strong>Activity Tracking:</strong> Monitor last activity time and session expiration</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">User</dt>
                <dd class="col-sm-8">The user account associated with the session (admin, customer, or driver)</dd>
                
                <dt class="col-sm-4">User Type</dt>
                <dd class="col-sm-8">Type of user: admin (administrator), customer, or driver</dd>
                
                <dt class="col-sm-4">IP Address</dt>
                <dd class="col-sm-8">IP address from which the session is active</dd>
                
                <dt class="col-sm-4">Device Info</dt>
                <dd class="col-sm-8">Device information including browser, OS, and device type</dd>
                
                <dt class="col-sm-4">Last Activity</dt>
                <dd class="col-sm-8">Timestamp of the last activity in this session</dd>
                
                <dt class="col-sm-4">Expires At</dt>
                <dd class="col-sm-8">When the session will expire (typically 24 hours after last activity)</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Session status: Active (currently in use) or Inactive (expired or revoked)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>View Sessions:</strong> Browse all active sessions or filter by user type</li>
                <li><strong>Monitor Activity:</strong> Check last activity time to identify inactive sessions</li>
                <li><strong>Review Device Info:</strong> Verify device information matches expected user devices</li>
                <li><strong>Revoke Sessions:</strong> Revoke suspicious or unauthorized sessions immediately</li>
                <li><strong>Bulk Actions:</strong> Revoke all sessions for a user if account is compromised</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-shield"></i> Security Best Practices</h6>
            <ul>
                <li>Regularly review active sessions for suspicious activity</li>
                <li>Revoke sessions from unknown IP addresses or devices</li>
                <li>Monitor for multiple active sessions from the same user</li>
                <li>Revoke all sessions when a user reports account compromise</li>
                <li>Check for sessions that haven't had activity in a long time</li>
            </ul>
        `
    },
    'ip-whitelist': {
        title: 'IP Whitelist Guide',
        content: `
            <h6><i class="fa fa-network-wired"></i> Overview</h6>
            <p>The IP Whitelist module allows you to restrict access to the admin panel and API endpoints to specific IP addresses for enhanced security.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>IP Management:</strong> Add, edit, and remove whitelisted IP addresses</li>
                <li><strong>Access Control:</strong> Restrict admin panel and API access to whitelisted IPs only</li>
                <li><strong>IP Ranges:</strong> Support for single IPs and IP ranges (CIDR notation)</li>
                <li><strong>Description:</strong> Add notes or descriptions for each whitelist entry</li>
                <li><strong>Status Management:</strong> Enable or disable whitelist entries</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">IP Address</dt>
                <dd class="col-sm-8">Single IP address (e.g., 192.168.1.1) or IP range in CIDR notation (e.g., 192.168.1.0/24)</dd>
                
                <dt class="col-sm-4">Description</dt>
                <dd class="col-sm-8">Optional description or note for the IP address (e.g., "Office Network", "VPN Server")</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Whether the whitelist entry is active (enabled) or inactive (disabled)</dd>
                
                <dt class="col-sm-4">Created At</dt>
                <dd class="col-sm-8">When the IP address was added to the whitelist</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> IP Address Formats</h6>
            <ul>
                <li><strong>Single IP:</strong> 192.168.1.100 (allows only this specific IP)</li>
                <li><strong>IP Range (CIDR):</strong> 192.168.1.0/24 (allows all IPs from 192.168.1.0 to 192.168.1.255)</li>
                <li><strong>IPv6 Support:</strong> 2001:0db8:85a3::/48 (IPv6 CIDR notation)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Add IP Address:</strong> Click "Add IP Address" and enter the IP or IP range</li>
                <li><strong>Configure Description:</strong> Add a description to identify the IP address purpose</li>
                <li><strong>Enable/Disable:</strong> Toggle the status to enable or disable the whitelist entry</li>
                <li><strong>Test Access:</strong> Verify that access is restricted to whitelisted IPs only</li>
                <li><strong>Monitor:</strong> Regularly review and update the whitelist as needed</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-exclamation-triangle"></i> Important Notes</h6>
            <ul>
                <li><strong>⚠️ Warning:</strong> If you enable IP whitelisting, make sure your current IP is whitelisted before saving, or you may be locked out!</li>
                <li>Always whitelist your office IP addresses and VPN servers</li>
                <li>Test IP whitelisting in a staging environment first</li>
                <li>Keep a backup admin account with a different IP whitelist entry</li>
                <li>Document all whitelisted IPs and their purposes</li>
            </ul>
        `
    },
    'two-factor': {
        title: 'Two-Factor Authentication Guide',
        content: `
            <h6><i class="fa fa-key"></i> Overview</h6>
            <p>The Two-Factor Authentication (2FA) module allows you to manage and enforce two-factor authentication for admin users, providing an additional layer of security beyond passwords.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>2FA Management:</strong> View and manage 2FA status for all admin users</li>
                <li><strong>Enable/Disable:</strong> Enable or disable 2FA for specific users</li>
                <li><strong>QR Code Generation:</strong> Generate QR codes for authenticator app setup</li>
                <li><strong>Backup Codes:</strong> Generate and manage backup codes for account recovery</li>
                <li><strong>Status Monitoring:</strong> Track which users have 2FA enabled</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Understanding 2FA</h6>
            <dl class="row">
                <dt class="col-sm-4">Two-Factor Authentication</dt>
                <dd class="col-sm-8">An additional security layer requiring both password and a time-based code from an authenticator app</dd>
                
                <dt class="col-sm-4">TOTP (Time-based OTP)</dt>
                <dd class="col-sm-8">Time-based One-Time Password - generates codes that change every 30 seconds</dd>
                
                <dt class="col-sm-4">Authenticator Apps</dt>
                <dd class="col-sm-8">Mobile apps like Google Authenticator, Authy, or Microsoft Authenticator that generate codes</dd>
                
                <dt class="col-sm-4">QR Code</dt>
                <dd class="col-sm-8">Quick Response code that users scan with their authenticator app to set up 2FA</dd>
                
                <dt class="col-sm-4">Backup Codes</dt>
                <dd class="col-sm-8">One-time use codes that can be used if the authenticator app is unavailable</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Enable 2FA:</strong> Select a user and click "Enable 2FA" to generate a secret key</li>
                <li><strong>Generate QR Code:</strong> A QR code is generated that the user scans with their authenticator app</li>
                <li><strong>User Setup:</strong> User scans QR code and enters a verification code to complete setup</li>
                <li><strong>Generate Backup Codes:</strong> Create backup codes for the user to store safely</li>
                <li><strong>Login Flow:</strong> After 2FA is enabled, users must enter both password and authenticator code to login</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Supported Authenticator Apps</h6>
            <ul>
                <li>Google Authenticator (iOS & Android)</li>
                <li>Microsoft Authenticator (iOS & Android)</li>
                <li>Authy (iOS & Android)</li>
                <li>1Password (with TOTP support)</li>
                <li>Any TOTP-compatible authenticator app</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-shield"></i> Security Best Practices</h6>
            <ul>
                <li>Enable 2FA for all admin accounts, especially those with high privileges</li>
                <li>Store backup codes securely (password manager or secure location)</li>
                <li>Regenerate backup codes if they are compromised or used</li>
                <li>Disable 2FA only when absolutely necessary and with proper authorization</li>
                <li>Monitor 2FA status regularly to ensure compliance</li>
            </ul>
        `
    },
    'system-settings': {
        title: 'System Settings Guide',
        content: `
            <h6><i class="fa fa-cog"></i> Overview</h6>
            <p>The System Settings module allows you to manage all configuration settings for your platform, organized by categories for easy navigation.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Category Organization:</strong> Settings organized by category (General, Payment, Email, SMS, Map, etc.)</li>
                <li><strong>CRUD Operations:</strong> Create, read, update, and delete system settings</li>
                <li><strong>Data Types:</strong> Support for string, number, boolean, and JSON value types</li>
                <li><strong>Encryption:</strong> Option to encrypt sensitive settings (API keys, passwords, etc.)</li>
                <li><strong>Tenant-Specific:</strong> Settings can be global or tenant-specific</li>
                <li><strong>Filtering:</strong> Filter settings by category for easier management</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Category</dt>
                <dd class="col-sm-8">Setting category (general, payment, email, sms, map, integration, notification)</dd>
                
                <dt class="col-sm-4">Key</dt>
                <dd class="col-sm-8">Unique setting key identifier (e.g., google_map_key, smtp_host)</dd>
                
                <dt class="col-sm-4">Value</dt>
                <dd class="col-sm-8">Setting value (can be string, number, boolean, or JSON)</dd>
                
                <dt class="col-sm-4">Type</dt>
                <dd class="col-sm-8">Value type: string, number, boolean, or json</dd>
                
                <dt class="col-sm-4">Description</dt>
                <dd class="col-sm-8">Human-readable description of what the setting does</dd>
                
                <dt class="col-sm-4">Encrypted</dt>
                <dd class="col-sm-8">Whether the value is encrypted (for sensitive data like API keys)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Filter by Category:</strong> Use the category dropdown to filter settings</li>
                <li><strong>Add Setting:</strong> Click "Add Setting" to create a new configuration</li>
                <li><strong>Edit Setting:</strong> Click the edit icon to modify an existing setting</li>
                <li><strong>Delete Setting:</strong> Remove settings that are no longer needed</li>
                <li><strong>Search:</strong> Use the search box to find specific settings</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-shield"></i> Best Practices</h6>
            <ul>
                <li>Always encrypt sensitive settings like API keys and passwords</li>
                <li>Use descriptive keys and descriptions for easy identification</li>
                <li>Organize settings by category for better management</li>
                <li>Test settings changes in a staging environment first</li>
                <li>Document any custom settings for your team</li>
            </ul>
        `
    },
    'feature-flags': {
        title: 'Feature Flags Guide',
        content: `
            <h6><i class="fa fa-flag"></i> Overview</h6>
            <p>Feature Flags allow you to enable or disable features dynamically without deploying new code. This enables gradual rollouts, A/B testing, and quick feature toggles.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Feature Toggle:</strong> Enable or disable features instantly</li>
                <li><strong>Gradual Rollout:</strong> Roll out features to a percentage of users</li>
                <li><strong>Scope Control:</strong> Apply flags globally or to specific tenants</li>
                <li><strong>Status Management:</strong> Track active, inactive, and scheduled flags</li>
                <li><strong>Rollout Percentage:</strong> Control what percentage of users see the feature</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Feature Key</dt>
                <dd class="col-sm-8">Unique identifier for the feature (e.g., new_dashboard, beta_features)</dd>
                
                <dt class="col-sm-4">Feature Name</dt>
                <dd class="col-sm-8">Human-readable name for the feature</dd>
                
                <dt class="col-sm-4">Description</dt>
                <dd class="col-sm-8">Detailed description of what the feature does</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Feature status: Active (enabled), Inactive (disabled), or Scheduled</dd>
                
                <dt class="col-sm-4">Rollout %</dt>
                <dd class="col-sm-8">Percentage of users who should see this feature (0-100%)</dd>
                
                <dt class="col-sm-4">Scope</dt>
                <dd class="col-sm-8">Where the flag applies: Global (all tenants) or Tenant-specific</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Flag:</strong> Define a new feature flag with key, name, and description</li>
                <li><strong>Set Status:</strong> Choose Active, Inactive, or Scheduled</li>
                <li><strong>Configure Rollout:</strong> Set the percentage of users who should see the feature</li>
                <li><strong>Set Scope:</strong> Choose if the flag applies globally or to specific tenants</li>
                <li><strong>Monitor:</strong> Track feature usage and gradually increase rollout percentage</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Use Cases</h6>
            <ul>
                <li>Gradual feature rollouts to reduce risk</li>
                <li>A/B testing different feature versions</li>
                <li>Quickly disable features if issues arise</li>
                <li>Enable features for specific tenants only</li>
                <li>Schedule features to go live at specific times</li>
            </ul>
        `
    },
    'integrations': {
        title: 'Integration Settings Guide',
        content: `
            <h6><i class="fa fa-plug"></i> Overview</h6>
            <p>The Integration Settings module allows you to configure and manage third-party service integrations such as payment gateways, SMS providers, email services, and more.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Multiple Integrations:</strong> Manage various third-party service integrations</li>
                <li><strong>Configuration Management:</strong> Configure API keys, endpoints, and settings for each integration</li>
                <li><strong>Status Control:</strong> Enable or disable integrations as needed</li>
                <li><strong>Test Connections:</strong> Test integration connectivity before going live</li>
                <li><strong>Secure Storage:</strong> Encrypted storage of sensitive credentials</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Common Integrations</h6>
            <dl class="row">
                <dt class="col-sm-4">Payment Gateways</dt>
                <dd class="col-sm-8">Stripe, PayPal, Razorpay, etc. - Configure API keys and webhook URLs</dd>
                
                <dt class="col-sm-4">SMS Providers</dt>
                <dd class="col-sm-8">Twilio, AWS SNS, etc. - Configure API credentials and sender IDs</dd>
                
                <dt class="col-sm-4">Email Services</dt>
                <dd class="col-sm-8">SendGrid, Mailgun, SMTP - Configure SMTP settings or API keys</dd>
                
                <dt class="col-sm-4">Maps & Location</dt>
                <dd class="col-sm-8">Google Maps, Mapbox - Configure API keys and map settings</dd>
                
                <dt class="col-sm-4">Analytics</dt>
                <dd class="col-sm-8">Google Analytics, Mixpanel - Configure tracking IDs</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Select Integration:</strong> Choose the integration you want to configure</li>
                <li><strong>Enter Credentials:</strong> Provide API keys, secrets, and other required information</li>
                <li><strong>Configure Settings:</strong> Set up endpoints, regions, and other configuration options</li>
                <li><strong>Test Connection:</strong> Verify the integration works correctly</li>
                <li><strong>Enable Integration:</strong> Activate the integration once configured</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-shield"></i> Security Best Practices</h6>
            <ul>
                <li>Never share API keys or credentials</li>
                <li>Use environment variables for sensitive data when possible</li>
                <li>Regularly rotate API keys and credentials</li>
                <li>Test integrations in sandbox/test mode first</li>
                <li>Monitor integration usage for suspicious activity</li>
            </ul>
        `
    },
    'settings-import-export': {
        title: 'Settings Import/Export Guide',
        content: `
            <h6><i class="fa fa-download"></i> Overview</h6>
            <p>The Settings Import/Export module allows you to backup, migrate, and restore system settings by exporting them to files and importing them back.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Export Settings:</strong> Export all system settings to JSON or CSV format</li>
                <li><strong>Import Settings:</strong> Import settings from previously exported files</li>
                <li><strong>Backup & Restore:</strong> Create backups before major changes</li>
                <li><strong>Migration Support:</strong> Move settings between environments</li>
                <li><strong>Selective Import:</strong> Choose which settings to import</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Export Options</h6>
            <dl class="row">
                <dt class="col-sm-4">JSON Format</dt>
                <dd class="col-sm-8">Structured format that preserves data types and nested structures. Recommended for full backups.</dd>
                
                <dt class="col-sm-4">CSV Format</dt>
                <dd class="col-sm-8">Spreadsheet-compatible format. Useful for editing in Excel or Google Sheets.</dd>
                
                <dt class="col-sm-4">Include Encrypted</dt>
                <dd class="col-sm-8">Whether to include encrypted settings (will be exported in encrypted form)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Export Settings:</strong>
                    <ul>
                        <li>Select export format (JSON or CSV)</li>
                        <li>Choose whether to include encrypted settings</li>
                        <li>Click "Export Settings" to download the file</li>
                    </ul>
                </li>
                <li><strong>Import Settings:</strong>
                    <ul>
                        <li>Click "Choose File" and select your exported settings file</li>
                        <li>Choose import mode (Replace all, Merge, or Selective)</li>
                        <li>Review the preview of settings to be imported</li>
                        <li>Click "Import Settings" to apply changes</li>
                    </ul>
                </li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-exclamation-triangle"></i> Important Notes</h6>
            <ul>
                <li><strong>⚠️ Backup First:</strong> Always export current settings before importing new ones</li>
                <li><strong>Test in Staging:</strong> Test imports in a staging environment before production</li>
                <li><strong>Encrypted Settings:</strong> Encrypted settings remain encrypted in exports and require the same encryption key to import</li>
                <li><strong>Tenant Settings:</strong> Tenant-specific settings are included in exports</li>
                <li><strong>Validation:</strong> Invalid settings files will be rejected during import</li>
            </ul>
        `
    },
    'analytics': {
        title: 'Analytics Dashboard Guide',
        content: `
            <h6><i class="fa fa-chart-line"></i> Overview</h6>
            <p>The Analytics Dashboard provides real-time insights into your platform's performance, including bookings, revenue, user activity, and operational metrics.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Real-Time Metrics:</strong> Live updates of key performance indicators</li>
                <li><strong>Time Period Selection:</strong> View data for today, this week, month, or year</li>
                <li><strong>Visual Charts:</strong> Interactive charts and graphs for data visualization</li>
                <li><strong>Comparative Analysis:</strong> Compare current period with previous periods</li>
                <li><strong>Export Data:</strong> Export analytics data for external analysis</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Key Metrics</h6>
            <dl class="row">
                <dt class="col-sm-4">Total Bookings</dt>
                <dd class="col-sm-8">Number of ride bookings in the selected period</dd>
                
                <dt class="col-sm-4">Revenue</dt>
                <dd class="col-sm-8">Total revenue generated from bookings</dd>
                
                <dt class="col-sm-4">Active Drivers</dt>
                <dd class="col-sm-8">Number of drivers who completed at least one trip</dd>
                
                <dt class="col-sm-4">Active Customers</dt>
                <dd class="col-sm-8">Number of customers who made at least one booking</dd>
                
                <dt class="col-sm-4">Average Ride Value</dt>
                <dd class="col-sm-8">Average revenue per booking</dd>
                
                <dt class="col-sm-4">Completion Rate</dt>
                <dd class="col-sm-8">Percentage of bookings that were completed successfully</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Select Period:</strong> Choose the time period (Today, Week, Month, Year) from the dropdown</li>
                <li><strong>View Metrics:</strong> Review key performance indicators in the metric cards</li>
                <li><strong>Analyze Charts:</strong> Examine trends and patterns in the visual charts</li>
                <li><strong>Compare Periods:</strong> Compare current period with previous periods to identify trends</li>
                <li><strong>Export Data:</strong> Export analytics data for detailed analysis in external tools</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Review analytics daily to monitor business health</li>
                <li>Compare weekly and monthly trends to identify patterns</li>
                <li>Focus on metrics that align with business goals</li>
                <li>Use analytics to make data-driven decisions</li>
                <li>Export data regularly for historical analysis</li>
            </ul>
        `
    },
    'reports': {
        title: 'Advanced Reports Guide',
        content: `
            <h6><i class="fa fa-chart-bar"></i> Overview</h6>
            <p>The Advanced Reports module provides comprehensive reporting capabilities for analyzing business performance, user activity, financial data, and operational metrics.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Pre-built Reports:</strong> Access ready-made reports for common use cases</li>
                <li><strong>Custom Reports:</strong> Create custom reports using the Report Builder</li>
                <li><strong>Multiple Formats:</strong> Export reports in PDF, Excel, or CSV formats</li>
                <li><strong>Scheduled Reports:</strong> Automatically generate and email reports on a schedule</li>
                <li><strong>Data Filtering:</strong> Filter reports by date range, user type, status, and more</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Report Types</h6>
            <dl class="row">
                <dt class="col-sm-4">Financial Reports</dt>
                <dd class="col-sm-8">Revenue, payments, commissions, and financial summaries</dd>
                
                <dt class="col-sm-4">Operational Reports</dt>
                <dd class="col-sm-8">Bookings, trips, driver performance, and fleet utilization</dd>
                
                <dt class="col-sm-4">User Reports</dt>
                <dd class="col-sm-8">Customer activity, driver activity, registration trends</dd>
                
                <dt class="col-sm-4">Compliance Reports</dt>
                <dd class="col-sm-8">Document status, expiry dates, regulatory compliance</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Select Report:</strong> Choose from pre-built reports or create a custom one</li>
                <li><strong>Set Filters:</strong> Apply date range, user type, and other filters</li>
                <li><strong>Generate Report:</strong> Click "Generate" to create the report</li>
                <li><strong>Review Data:</strong> Review the report data in the preview</li>
                <li><strong>Export:</strong> Export the report in your preferred format</li>
            </ol>
        `
    },
    'report_builder': {
        title: 'Report Builder Guide',
        content: `
            <h6><i class="fa fa-wrench"></i> Overview</h6>
            <p>The Report Builder allows you to create custom reports by selecting data fields, applying filters, and configuring display options.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Field Selection:</strong> Choose which data fields to include in your report</li>
                <li><strong>Custom Filters:</strong> Apply complex filters to narrow down data</li>
                <li><strong>Sorting & Grouping:</strong> Organize data by sorting and grouping fields</li>
                <li><strong>Save Templates:</strong> Save report configurations for reuse</li>
                <li><strong>Export Options:</strong> Export reports in multiple formats</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Select Data Source:</strong> Choose the data source (bookings, users, drivers, etc.)</li>
                <li><strong>Add Fields:</strong> Select fields to include in the report</li>
                <li><strong>Apply Filters:</strong> Set filter criteria to narrow down results</li>
                <li><strong>Configure Display:</strong> Set sorting, grouping, and formatting options</li>
                <li><strong>Preview & Export:</strong> Preview the report and export in your preferred format</li>
            </ol>
        `
    },
    'report_schedule': {
        title: 'Scheduled Reports Guide',
        content: `
            <h6><i class="fa fa-calendar-clock"></i> Overview</h6>
            <p>The Scheduled Reports module allows you to automatically generate and email reports on a recurring schedule.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Schedule Configuration:</strong> Set up daily, weekly, monthly, or custom schedules</li>
                <li><strong>Email Delivery:</strong> Automatically email reports to specified recipients</li>
                <li><strong>Multiple Recipients:</strong> Send reports to multiple email addresses</li>
                <li><strong>Report Templates:</strong> Use saved report templates for scheduled reports</li>
                <li><strong>Status Management:</strong> Enable or disable scheduled reports</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Create Schedule:</strong> Select a report template and set the schedule frequency</li>
                <li><strong>Set Recipients:</strong> Add email addresses for report delivery</li>
                <li><strong>Configure Format:</strong> Choose export format (PDF, Excel, CSV)</li>
                <li><strong>Activate:</strong> Enable the scheduled report</li>
                <li><strong>Monitor:</strong> View execution history and delivery status</li>
            </ol>
        `
    },
    'notification-templates': {
        title: 'Notification Templates Guide',
        content: `
            <h6><i class="fa fa-envelope"></i> Overview</h6>
            <p>The Notification Templates module allows you to create and manage email, SMS, and push notification templates for automated communications.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Template Management:</strong> Create, edit, and manage notification templates</li>
                <li><strong>Multiple Channels:</strong> Support for email, SMS, and push notifications</li>
                <li><strong>Variable Substitution:</strong> Use dynamic variables in templates</li>
                <li><strong>Preview:</strong> Preview templates before sending</li>
                <li><strong>Version Control:</strong> Track template versions and changes</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Template Variables</h6>
            <p>Use variables like {user_name}, {booking_id}, {amount} to personalize notifications dynamically.</p>
        `
    },
    'notification-preferences': {
        title: 'Notification Preferences Guide',
        content: `
            <h6><i class="fa fa-bell"></i> Overview</h6>
            <p>The Notification Preferences module allows you to configure default notification settings and preferences for users.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Channel Preferences:</strong> Set default notification channels (email, SMS, push)</li>
                <li><strong>Event Configuration:</strong> Configure which events trigger notifications</li>
                <li><strong>User Overrides:</strong> Allow users to customize their notification preferences</li>
                <li><strong>Bulk Updates:</strong> Apply preferences to multiple users at once</li>
            </ul>
        `
    },
    'notification-delivery': {
        title: 'Notification Delivery Guide',
        content: `
            <h6><i class="fa fa-paper-plane"></i> Overview</h6>
            <p>The Notification Delivery module tracks the status and delivery of all notifications sent through the platform.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Delivery Tracking:</strong> Monitor notification delivery status</li>
                <li><strong>Status Monitoring:</strong> Track sent, delivered, failed, and bounced notifications</li>
                <li><strong>Retry Logic:</strong> Automatic retry for failed notifications</li>
                <li><strong>Analytics:</strong> View delivery rates and performance metrics</li>
            </ul>
        `
    },
    'notification-analytics': {
        title: 'Notification Analytics Guide',
        content: `
            <h6><i class="fa fa-chart-pie"></i> Overview</h6>
            <p>The Notification Analytics module provides insights into notification performance, engagement rates, and delivery statistics.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Delivery Rates:</strong> Track email, SMS, and push notification delivery rates</li>
                <li><strong>Engagement Metrics:</strong> Monitor open rates, click rates, and conversions</li>
                <li><strong>Channel Performance:</strong> Compare performance across different notification channels</li>
                <li><strong>Time-based Analysis:</strong> Analyze notification performance over time</li>
            </ul>
        `
    },
    'widget-configs': {
        title: 'Widget Configuration Guide',
        content: `
            <h6><i class="fa fa-puzzle-piece"></i> Overview</h6>
            <p>The Widget Configuration module allows you to manage and configure dashboard widgets for displaying custom information and metrics.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Widget Management:</strong> Create, edit, and delete dashboard widgets</li>
                <li><strong>Custom Layouts:</strong> Arrange widgets in custom dashboard layouts</li>
                <li><strong>Data Sources:</strong> Configure data sources for widgets</li>
                <li><strong>Styling Options:</strong> Customize widget appearance and styling</li>
                <li><strong>Permissions:</strong> Control who can see which widgets</li>
            </ul>
        `
    },
    'booking-queue': {
        title: 'Booking Queue Management Guide',
        content: `
            <h6><i class="fa fa-list-alt"></i> Overview</h6>
            <p>The Booking Queue Management module allows you to view, manage, and assign drivers to pending bookings that are waiting in the queue. This is a priority-based system that helps ensure orders are assigned efficiently.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Priority Queue:</strong> Orders are sorted by priority (higher number = higher priority)</li>
                <li><strong>Manual Assignment:</strong> Assign drivers manually to specific orders</li>
                <li><strong>Priority Management:</strong> Update order priority to expedite or delay assignment</li>
                <li><strong>Status Tracking:</strong> Monitor pending, assigned, expired, and cancelled orders</li>
                <li><strong>Attempt Tracking:</strong> See how many assignment attempts have been made</li>
                <li><strong>Stale Entry Management:</strong> Expire old entries that haven't been assigned</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Table Columns</h6>
            <dl class="row">
                <dt class="col-sm-4">Order ID</dt>
                <dd class="col-sm-8">Unique identifier for the booking/order</dd>
                
                <dt class="col-sm-4">Customer</dt>
                <dd class="col-sm-8">Name of the customer who placed the booking</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Type of service requested (e.g., City Ride, Airport Transfer)</dd>
                
                <dt class="col-sm-4">Pickup Location</dt>
                <dd class="col-sm-8">Address where the customer needs to be picked up</dd>
                
                <dt class="col-sm-4">Priority</dt>
                <dd class="col-sm-8">Priority score (0-100). Higher numbers are assigned first. Color-coded: Red (70+), Yellow (40-69), Blue (10-39), Gray (0-9)</dd>
                
                <dt class="col-sm-4">Attempts</dt>
                <dd class="col-sm-8">Number of assignment attempts made / Maximum allowed attempts</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8"><strong>Pending:</strong> Waiting for driver assignment<br>
                    <strong>Assigned:</strong> Driver has been assigned<br>
                    <strong>Expired:</strong> Entry expired (max attempts reached or timeout)<br>
                    <strong>Cancelled:</strong> Entry was cancelled</dd>
                
                <dt class="col-sm-4">Created At</dt>
                <dd class="col-sm-8">Date and time when the order was added to the queue</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>Orders Enter Queue:</strong> When a booking is created, it's automatically added to the queue with default priority</li>
                <li><strong>Priority Sorting:</strong> Orders are sorted by priority (highest first), then by creation time</li>
                <li><strong>Auto-Assignment:</strong> System attempts to assign drivers based on dispatch rules and algorithm</li>
                <li><strong>Manual Assignment:</strong> You can manually assign a driver if auto-assignment hasn't succeeded</li>
                <li><strong>Priority Adjustment:</strong> Increase priority for urgent orders or decrease for less urgent ones</li>
                <li><strong>Expiry Handling:</strong> Stale entries (old unassigned orders) can be expired to clean up the queue</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-tasks"></i> Actions Available</h6>
            <ul>
                <li><strong>Assign Driver:</strong> Click the <i class="fa fa-user-plus"></i> button to manually assign a driver to a pending order</li>
                <li><strong>Update Priority:</strong> Click the <i class="fa fa-arrow-up"></i> button to change the priority (0-100)</li>
                <li><strong>Remove from Queue:</strong> Click the <i class="fa fa-trash"></i> button to remove an entry (use with caution)</li>
                <li><strong>Refresh:</strong> Click "Refresh" button to reload the queue data</li>
                <li><strong>Expire Stale:</strong> Click "Expire Stale" to automatically expire old unassigned entries</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-filter"></i> Filters</h6>
            <ul>
                <li><strong>Status Filter:</strong> Filter by All Status, Pending, Assigned, Expired, or Cancelled</li>
                <li><strong>Priority Filter:</strong> Filter by All Priorities, High Priority (70+), Medium Priority (40-69), or Low Priority (0-39)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Monitor the queue regularly to ensure orders are being assigned promptly</li>
                <li>Use priority adjustment for urgent bookings (e.g., airport transfers, scheduled rides)</li>
                <li>Expire stale entries periodically to keep the queue clean</li>
                <li>Check assignment attempts - if an order has reached max attempts, manually assign or investigate</li>
                <li>Review expired entries to understand why they weren't assigned (may indicate driver shortage or rule issues)</li>
            </ul>
        `
    },
    'wait-time-settings': {
        title: 'Wait Time Settings Guide',
        content: `
            <h6><i class="fa fa-clock"></i> Overview</h6>
            <p>The Wait Time Settings module allows you to configure charges for customer wait time after the driver arrives at the pickup location. This helps compensate drivers for waiting and encourages customers to be ready on time.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Free Wait Minutes:</strong> Configure how many minutes customers can wait for free</li>
                <li><strong>Per-Minute Charges:</strong> Set the charge per minute after free wait time expires</li>
                <li><strong>Service-Specific Settings:</strong> Different wait time rules for different services</li>
                <li><strong>Zone-Specific Settings:</strong> Different rules for different zones</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type this setting applies to (leave blank for all services)</dd>
                
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Zone this setting applies to (leave blank for all zones)</dd>
                
                <dt class="col-sm-4">Free Wait Minutes</dt>
                <dd class="col-sm-8">Number of minutes customers can wait for free after driver arrives (e.g., 5 minutes)</dd>
                
                <dt class="col-sm-4">Charge Per Minute</dt>
                <dd class="col-sm-8">Amount charged per minute after free wait time expires (e.g., $0.50/minute)</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active/Inactive - only active settings are applied</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>Driver arrives at pickup location and marks "Arrived" in the app</li>
                <li>System starts tracking wait time from that moment</li>
                <li>Customer has "Free Wait Minutes" to get ready (no charge)</li>
                <li>After free time expires, customer is charged "Charge Per Minute" for each additional minute</li>
                <li>Wait time charges are added to the final fare</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set reasonable free wait minutes (typically 3-5 minutes)</li>
                <li>Charge per minute should be fair but encourage promptness</li>
                <li>Consider different rules for different services (e.g., airport transfers may need more free time)</li>
                <li>Review wait time charges regularly to ensure they're appropriate</li>
            </ul>
        `
    },
    'hold-charge-settings': {
        title: 'Hold Charge Settings Guide',
        content: `
            <h6><i class="fa fa-car"></i> Overview</h6>
            <p>The Hold Charge Settings module allows you to configure charges for vehicle hold time (when ride is paused) and AC/Non-AC charges. This compensates drivers for keeping the vehicle available during hold periods.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>AC/Non-AC Charges:</strong> Different charges for AC and Non-AC vehicles</li>
                <li><strong>Free Hold Minutes:</strong> Configure free hold time before charges apply</li>
                <li><strong>Per-Minute Hold Charges:</strong> Charge per minute after free hold time</li>
                <li><strong>Service-Specific Settings:</strong> Different rules for different services</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type this setting applies to (leave blank for all services)</dd>
                
                <dt class="col-sm-4">AC Charge</dt>
                <dd class="col-sm-8">Base charge for AC vehicles (applied when AC is selected)</dd>
                
                <dt class="col-sm-4">Non-AC Charge</dt>
                <dd class="col-sm-8">Base charge for Non-AC vehicles (applied when Non-AC is selected)</dd>
                
                <dt class="col-sm-4">Free Hold Minutes</dt>
                <dd class="col-sm-8">Number of minutes of free hold time before charges apply</dd>
                
                <dt class="col-sm-4">Hold Charge Per Minute</dt>
                <dd class="col-sm-8">Amount charged per minute after free hold time expires</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active/Inactive - only active settings are applied</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>Customer selects AC or Non-AC option when booking</li>
                <li>AC/Non-AC charge is added to the base fare</li>
                <li>If ride is put on hold (e.g., customer needs to make a stop), hold time starts</li>
                <li>Customer has "Free Hold Minutes" before charges apply</li>
                <li>After free time, "Hold Charge Per Minute" is applied for each additional minute</li>
                <li>Total hold charges are added to the final fare</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set AC charge higher than Non-AC to reflect fuel/operating costs</li>
                <li>Provide reasonable free hold minutes (typically 5-10 minutes)</li>
                <li>Hold charges should compensate drivers for time and fuel during stops</li>
                <li>Consider service-specific rules (e.g., intercity rides may need different hold charges)</li>
            </ul>
        `
    },
    'cancellation-penalty': {
        title: 'Cancellation Penalty Rules Guide',
        content: `
            <h6><i class="fa fa-ban"></i> Overview</h6>
            <p>The Cancellation Penalty Rules module allows you to configure penalties for order cancellations. This helps reduce unnecessary cancellations and compensates drivers/customers for cancelled rides.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Time-Based Rules:</strong> Different penalties based on when cancellation occurs</li>
                <li><strong>Penalty Types:</strong> Fixed amount or percentage of order value</li>
                <li><strong>Cancellation Types:</strong> Different rules for customer, driver, or both</li>
                <li><strong>Service-Specific Rules:</strong> Different penalties for different services</li>
                <li><strong>Zone-Specific Rules:</strong> Different rules for different zones</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Rule Name</dt>
                <dd class="col-sm-8">Descriptive name for the penalty rule (e.g., "Late Cancellation")</dd>
                
                <dt class="col-sm-4">Service</dt>
                <dd class="col-sm-8">Service type this rule applies to (leave blank for all services)</dd>
                
                <dt class="col-sm-4">Zone</dt>
                <dd class="col-sm-8">Zone this rule applies to (leave blank for all zones)</dd>
                
                <dt class="col-sm-4">Cancellation Type</dt>
                <dd class="col-sm-8"><strong>Customer:</strong> Penalty applies when customer cancels<br>
                    <strong>Driver:</strong> Penalty applies when driver cancels<br>
                    <strong>Both:</strong> Penalty applies regardless of who cancels</dd>
                
                <dt class="col-sm-4">Time Threshold (minutes)</dt>
                <dd class="col-sm-8">Minutes after booking when this rule applies (e.g., 5 minutes = penalty applies if cancelled after 5 minutes)</dd>
                
                <dt class="col-sm-4">Penalty Type</dt>
                <dd class="col-sm-8"><strong>Fixed:</strong> Fixed amount penalty (e.g., $5.00)<br>
                    <strong>Percentage:</strong> Percentage of order value (e.g., 10% of fare)</dd>
                
                <dt class="col-sm-4">Penalty Value</dt>
                <dd class="col-sm-8">Amount (for fixed) or percentage (for percentage type)</dd>
                
                <dt class="col-sm-4">Status</dt>
                <dd class="col-sm-8">Active/Inactive - only active rules are applied</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>When an order is cancelled, system checks applicable penalty rules</li>
                <li>Rules are matched based on service, zone, cancellation type, and time threshold</li>
                <li>If rule matches, penalty is calculated (fixed amount or percentage of order value)</li>
                <li>Penalty is deducted from customer refund (if customer cancelled) or added to driver compensation (if driver cancelled)</li>
                <li>Penalty amount is recorded in the order record</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Set time thresholds appropriately (e.g., 5 minutes = penalty after 5 minutes)</li>
                <li>Use percentage for high-value orders, fixed amount for low-value orders</li>
                <li>Consider different rules for different cancellation types (customer vs driver)</li>
                <li>Review cancellation patterns to adjust penalty rules</li>
                <li>Ensure penalties are fair and clearly communicated to customers/drivers</li>
            </ul>
        `
    },
    'invoices': {
        title: 'Invoice Management Guide',
        content: `
            <h6><i class="fa fa-file-invoice"></i> Overview</h6>
            <p>The Invoice Management module allows you to generate GST-compliant invoices for orders, track invoice status, and download invoice PDFs.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>GST-Compliant Invoices:</strong> Automatic CGST/SGST (intra-state) or IGST (inter-state) calculation</li>
                <li><strong>Invoice Generation:</strong> Generate invoices for completed orders</li>
                <li><strong>Invoice Tracking:</strong> Track invoice status (draft, sent, paid, overdue)</li>
                <li><strong>PDF Download:</strong> Download invoice PDFs for records</li>
                <li><strong>Tax Breakdown:</strong> Detailed tax breakdown (CGST, SGST, IGST)</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> How to Generate Invoice</h6>
            <ol>
                <li>Click "Generate Invoice" button</li>
                <li>Enter the Order ID</li>
                <li>Set tax rate (default: 18% GST)</li>
                <li>Check "Inter-State Transaction" if applicable (IGST will apply)</li>
                <li>Set invoice date and due date (optional)</li>
                <li>Click "Generate"</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Tax Calculation</h6>
            <ul>
                <li><strong>Intra-State:</strong> CGST + SGST (split equally, e.g., 9% + 9% = 18%)</li>
                <li><strong>Inter-State:</strong> IGST (e.g., 18% IGST)</li>
                <li>Tax is calculated on: Subtotal - Discounts</li>
            </ul>
        `
    },
    'payment-reconciliation': {
        title: 'Payment Reconciliation Guide',
        content: `
            <h6><i class="fa fa-balance-scale"></i> Overview</h6>
            <p>Payment Reconciliation helps you identify and resolve discrepancies between orders, wallet transactions, and invoices to ensure accurate financial records.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Discrepancy Detection:</strong> Automatically identifies mismatches between orders, wallet, and invoices</li>
                <li><strong>Summary Dashboard:</strong> View totals for order payments, wallet transactions, and invoices</li>
                <li><strong>Auto-Reconciliation:</strong> Automatically fix common discrepancies</li>
                <li><strong>Date Range Filtering:</strong> Reconcile payments for specific date ranges</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How to Use</h6>
            <ol>
                <li>Select start and end dates for the reconciliation period</li>
                <li>Click "Load Data" to see reconciliation summary and discrepancies</li>
                <li>Review discrepancies in the table</li>
                <li>Click "Run Reconciliation" to automatically fix discrepancies</li>
                <li>Or manually reconcile individual items</li>
            </ol>
        `
    },
    'refunds': {
        title: 'Refund Management Guide',
        content: `
            <h6><i class="fa fa-undo"></i> Overview</h6>
            <p>The Refund Management module allows you to view and process refunds for orders. You can process full or partial refunds, track refund history, and manage refund status.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>Refund History:</strong> View all processed refunds with details</li>
                <li><strong>Process Refunds:</strong> Process full or partial refunds for orders</li>
                <li><strong>Refund Tracking:</strong> Track refund status and amounts</li>
                <li><strong>Filter & Search:</strong> Filter refunds by order ID, date range, and status</li>
                <li><strong>Wallet Integration:</strong> Automatic wallet credit for wallet payments</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Field Descriptions</h6>
            <dl class="row">
                <dt class="col-sm-4">Order ID</dt>
                <dd class="col-sm-8">The order ID for which refund is being processed</dd>
                
                <dt class="col-sm-4">Refund Amount</dt>
                <dd class="col-sm-8">Amount to be refunded. Leave empty for full refund</dd>
                
                <dt class="col-sm-4">Reason</dt>
                <dd class="col-sm-8">Reason for the refund (optional, max 500 characters)</dd>
                
                <dt class="col-sm-4">Notes</dt>
                <dd class="col-sm-8">Additional notes about the refund (optional, max 1000 characters)</dd>
                
                <dt class="col-sm-4">Refund Status</dt>
                <dd class="col-sm-8">Status of the refund: <strong>Processed</strong> (completed), <strong>Pending</strong> (in progress), or <strong>Failed</strong> (error occurred)</dd>
            </dl>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li><strong>View Refunds:</strong> Browse all refunds using filters (order ID, date range)</li>
                <li><strong>Process Refund:</strong> Click "Process Refund" button, enter order details and refund amount</li>
                <li><strong>Full Refund:</strong> Leave refund amount empty to process full refund</li>
                <li><strong>Partial Refund:</strong> Enter specific amount for partial refund</li>
                <li><strong>Wallet Payments:</strong> Refunds for wallet payments are automatically credited to customer wallet</li>
                <li><strong>Gateway Payments:</strong> Refunds for gateway payments are processed through payment gateway</li>
            </ol>
            
            <h6 class="mt-4"><i class="fa fa-exclamation-triangle"></i> Important Notes</h6>
            <ul>
                <li>Only paid orders can be refunded</li>
                <li>Refund processing may take time depending on payment gateway</li>
                <li>Wallet refunds are instant, gateway refunds may take 3-5 business days</li>
                <li>Always verify order details before processing refund</li>
                <li>Keep refund reasons and notes for audit purposes</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-lightbulb"></i> Best Practices</h6>
            <ul>
                <li>Verify customer request before processing refund</li>
                <li>Document refund reason for future reference</li>
                <li>Process refunds promptly to maintain customer satisfaction</li>
                <li>Monitor refund patterns to identify issues</li>
            </ul>
        `
    },
    'automated-payouts': {
        title: 'Automated Payout Configuration Guide',
        content: `
            <h6><i class="fa fa-money"></i> Overview</h6>
            <p>Automated Payouts allow you to automatically process driver payouts based on a schedule, reducing manual work and ensuring timely payments.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Configuration Options</h6>
            <ul>
                <li><strong>Frequency:</strong> Daily, Weekly, Bi-Weekly, or Monthly</li>
                <li><strong>Payout Time:</strong> Time of day to process payouts</li>
                <li><strong>Minimum Amount:</strong> Minimum earnings required for payout</li>
                <li><strong>Maximum Amount:</strong> Maximum payout per processing (optional)</li>
                <li><strong>Processing Delay:</strong> Hours to wait after order completion</li>
                <li><strong>Auto-Approve:</strong> Automatically approve payouts without manual review</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-cog"></i> How It Works</h6>
            <ol>
                <li>System checks completed orders eligible for payout</li>
                <li>Groups earnings by driver</li>
                <li>Checks if driver earnings meet minimum threshold</li>
                <li>Processes payout (updates order status, creates wallet transaction)</li>
                <li>Sends notification to driver (if enabled)</li>
            </ol>
        `
    },
    'customer-favorites': {
        title: 'Customer Favorite Locations Guide',
        content: `
            <h6><i class="fa fa-star"></i> Overview</h6>
            <p>The Favorite Locations page displays all saved favorite locations for a customer, including home, work, and other custom locations.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>View Locations:</strong> See all favorite locations saved by the customer</li>
                <li><strong>Location Types:</strong> Home, Work, and Other custom locations</li>
                <li><strong>Location Details:</strong> Name, address, coordinates, and type</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Location Types</h6>
            <dl class="row">
                <dt class="col-sm-4">Home</dt>
                <dd class="col-sm-8">Customer's home address (only one allowed)</dd>
                
                <dt class="col-sm-4">Work</dt>
                <dd class="col-sm-8">Customer's work address (only one allowed)</dd>
                
                <dt class="col-sm-4">Other</dt>
                <dd class="col-sm-8">Custom favorite locations (multiple allowed)</dd>
            </dl>
        `
    },
    'customer-scheduled': {
        title: 'Customer Scheduled Rides Guide',
        content: `
            <h6><i class="fa fa-calendar"></i> Overview</h6>
            <p>The Scheduled Rides page displays all rides that customers have scheduled for future dates.</p>
            
            <h6 class="mt-4"><i class="fa fa-list"></i> Key Features</h6>
            <ul>
                <li><strong>View Scheduled Rides:</strong> See all rides scheduled by the customer</li>
                <li><strong>Filter by Status:</strong> Filter by scheduled, confirmed, cancelled, or completed</li>
                <li><strong>Ride Details:</strong> Pickup, dropoff, scheduled time, and status</li>
                <li><strong>Order Link:</strong> View the actual order if ride has been converted</li>
            </ul>
            
            <h6 class="mt-4"><i class="fa fa-info-circle"></i> Status Types</h6>
            <dl class="row">
                <dt class="col-sm-4">Scheduled</dt>
                <dd class="col-sm-8">Ride is scheduled but not yet converted to order</dd>
                
                <dt class="col-sm-4">Confirmed</dt>
                <dd class="col-sm-8">Ride has been confirmed and order created</dd>
                
                <dt class="col-sm-4">Cancelled</dt>
                <dd class="col-sm-8">Customer cancelled the scheduled ride</dd>
                
                <dt class="col-sm-4">Completed</dt>
                <dd class="col-sm-8">Scheduled ride has been completed</dd>
            </dl>
        `
    }
};

// Function to load help guide
function loadHelpGuide(guideId) {
    const guide = helpGuides[guideId];
    
    if (guide) {
        const modal = document.getElementById('helpModal');
        if (modal) {
            document.getElementById('helpModalTitle').innerHTML = '<i class="fa fa-question-circle"></i> ' + guide.title;
            document.getElementById('helpModalContent').innerHTML = guide.content;
            $(modal).modal('show');
        }
    }
};
} // End of if (typeof helpGuides === 'undefined')

// Initialize tooltips when document is ready
$(document).ready(function() {
    $('[data-toggle="tooltip"]').tooltip();
});

