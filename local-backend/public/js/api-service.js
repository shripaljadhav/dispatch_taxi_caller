/**
 * API Service Helper
 * 
 * Provides a unified interface for making API calls to replace Firestore queries.
 * Handles authentication, error handling, and WebSocket connections.
 */

class ApiService {
    constructor() {
        this.baseUrl = '/api';
        this.token = this.getStoredToken();
        this.pusher = null;
        this.channels = {};
        this.initPusher();
    }

    /**
     * Get stored JWT token
     */
    getStoredToken() {
        // First, try to get from meta tag (for web-authenticated admin users)
        const metaToken = document.querySelector('meta[name="api-token"]');
        if (metaToken && metaToken.content) {
            this.setToken(metaToken.content); // Store it for future use
            return metaToken.content;
        }
        
        // Try to get from localStorage
        let token = localStorage.getItem('api_token');
        if (token) return token;
        
        // Try to get from cookie
        const cookies = document.cookie.split(';');
        for (let cookie of cookies) {
            const [name, value] = cookie.trim().split('=');
            if (name === 'api_token') {
                return decodeURIComponent(value);
            }
        }
        
        return null;
    }

    /**
     * Set JWT token
     */
    setToken(token) {
        this.token = token;
        localStorage.setItem('api_token', token);
        // Also set as cookie
        document.cookie = `api_token=${token}; path=/; max-age=86400`; // 24 hours
    }

    /**
     * Initialize Pusher for WebSocket connections
     */
    initPusher() {
        if (typeof Pusher === 'undefined') {
            console.warn('Pusher not loaded. WebSocket features will not work.');
            return;
        }

        const pusherKey = window.pusherAppKey || 'local';
        const pusherCluster = window.pusherAppCluster || 'mt1';
        const pusherHost = window.pusherHost || '127.0.0.1';
        const pusherPort = window.pusherPort || 6001;
        const pusherScheme = window.pusherScheme || 'http';

        // Remove base64: prefix if present (Laravel encryption)
        let cleanKey = pusherKey;
        if (pusherKey && pusherKey.startsWith('base64:')) {
            console.warn('[API Service] Pusher key has base64: prefix, removing it');
            cleanKey = pusherKey.replace(/^base64:/, '');
        }

        // Don't initialize if key is invalid
        if (!cleanKey || cleanKey === 'local' || cleanKey.length < 10) {
            console.warn('[API Service] Invalid Pusher key, skipping initialization');
            return;
        }

        try {
            // ALWAYS use Pusher Cloud if cluster is ap2, ap1, ap3, ap4, eu, us2, us3, etc.
            // According to Pusher docs: https://pusher.com/docs/channels/getting_started/javascript/
            // For Pusher Cloud, ONLY set 'cluster' - do NOT set wsHost or wsPort
            const isPusherCloud = pusherCluster && 
                                  pusherCluster !== 'mt1' && 
                                  pusherCluster !== '127.0.0.1' &&
                                  (pusherCluster.startsWith('ap') || 
                                   pusherCluster.startsWith('eu') || 
                                   pusherCluster.startsWith('us'));

            console.log('[API Service] Pusher detection:', {
                cluster: pusherCluster,
                keyLength: cleanKey.length,
                key: cleanKey.substring(0, 10) + '...',
                host: pusherHost,
                isPusherCloud: isPusherCloud
            });

            if (isPusherCloud) {
                // For Pusher Cloud, use cluster-based connection (NO wsHost/wsPort)
                // This will connect to: wss://ws-{cluster}.pusher.com/app/{key}
                console.log('[API Service] ✅ Using Pusher Cloud connection (cluster:', pusherCluster + ')');
                console.log('[API Service] Will connect to: wss://ws-' + pusherCluster + '.pusher.com');
                this.pusher = new Pusher(cleanKey, {
                    cluster: pusherCluster,
                    encrypted: true,
                    enabledTransports: ['ws', 'wss'],
                    // CRITICAL: Do NOT set wsHost or wsPort for Pusher Cloud
                    // Setting these will make it try to connect to custom domain
                });
            } else {
                // For self-hosted Laravel WebSockets
                console.log('[API Service] ⚠️ Using self-hosted WebSocket connection');
                this.pusher = new Pusher(cleanKey, {
                    cluster: pusherCluster || 'mt1',
                    encrypted: pusherScheme === 'https',
                    wsHost: pusherHost || '127.0.0.1',
                    wsPort: pusherPort || 6001,
                    enabledTransports: ['ws', 'wss'],
                });
            }

            // Monitor connection state
            this.pusher.connection.bind('state_change', (states) => {
                console.log('[API Service] Pusher connection state:', states.current);
                if (states.current === 'connected') {
                    console.log('[API Service] ✅ Pusher connected successfully to', isPusherCloud ? 'Pusher Cloud' : 'self-hosted server');
                } else if (states.current === 'disconnected' || states.current === 'failed') {
                    console.warn('[API Service] ⚠️ Pusher disconnected or failed');
                }
            });

            this.pusher.connection.bind('error', (err) => {
                console.error('[API Service] Pusher connection error:', err);
            });

            console.log('[API Service] Pusher initialized with key:', cleanKey.substring(0, 10) + '...', 'cluster:', pusherCluster, 'type:', isPusherCloud ? 'Cloud' : 'Self-hosted');
        } catch (error) {
            console.error('[API Service] Failed to initialize Pusher:', error);
        }
    }

    /**
     * Make API request
     */
    async request(method, endpoint, data = null, options = {}) {
        const url = `${this.baseUrl}${endpoint}`;
        const config = {
            method: method,
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
            },
            ...options,
        };

        // Add authentication token
        if (this.token) {
            config.headers['Authorization'] = `Bearer ${this.token}`;
        }

        // Add data for POST/PUT requests
        if (data && (method === 'POST' || method === 'PUT' || method === 'PATCH')) {
            // Handle FormData (for file uploads) - don't stringify or set Content-Type
            if (data instanceof FormData) {
                config.body = data;
                // Don't set Content-Type header - browser will set it with boundary
                delete config.headers['Content-Type'];
            } else {
                config.body = JSON.stringify(data);
            }
        }

        // Add query parameters for GET requests
        if (data && method === 'GET') {
            const params = new URLSearchParams(data);
            const fullUrl = `${url}?${params.toString()}`;
            return this.fetchWithRetry(fullUrl, config);
        }

        return this.fetchWithRetry(url, config);
    }

    /**
     * Fetch with retry logic
     */
    async fetchWithRetry(url, config, retries = 3) {
        for (let i = 0; i < retries; i++) {
            try {
                const response = await fetch(url, config);
                
                // Handle 401 - token expired or missing
                if (response.status === 401) {
                    // Try to get token from meta tag or generate from session
                    const metaToken = document.querySelector('meta[name="api-token"]');
                    if (metaToken && metaToken.content) {
                        this.setToken(metaToken.content);
                        // Retry the request once
                        if (i === 0) {
                            config.headers['Authorization'] = `Bearer ${metaToken.content}`;
                            continue;
                        }
                    }
                    console.warn('[API Service] Token expired or missing. Please login again.');
                    // Don't throw error for public pages - just return empty response
                    if (url.includes('/settings/') || url.includes('/currencies/active') || url.includes('/languages')) {
                        return { success: false, data: null, message: 'Not authenticated' };
                    }
                    throw new Error('Authentication failed');
                }

                let result;
                try {
                    result = await response.json();
                } catch (e) {
                    // If response is not JSON, return error
                    throw new Error(`Invalid JSON response: ${response.status} ${response.statusText}`);
                }
                
                if (!response.ok) {
                    // For 401 errors on public endpoints, return empty data instead of throwing
                    if (response.status === 401 && (url.includes('/settings/') || url.includes('/currencies/active') || url.includes('/languages'))) {
                        console.warn(`[API Service] Unauthenticated request to ${url}, returning empty data`);
                        return { success: false, data: null, message: 'Not authenticated' };
                    }
                    // Handle 500 errors gracefully
                    if (response.status === 500) {
                        console.error(`[API Service] Server error for ${url}:`, result);
                        const error = new Error(result.message || result.error || `Server error: ${response.status}`);
                        error.response = { data: result, status: response.status };
                        throw error;
                    }
                    // Handle 422 validation errors - preserve full error details
                    if (response.status === 422) {
                        const error = new Error(result.message || 'Validation failed');
                        error.errors = result.errors || {};
                        error.response = { data: result, status: response.status };
                        throw error;
                    }
                    // Handle 429 rate limiting
                    if (response.status === 429) {
                        throw new Error('Too Many Attempts.');
                    }
                    const errorMsg = (result && typeof result === 'object' && 'message' in result) ? result.message : `HTTP ${response.status}`;
                    const error = new Error(errorMsg);
                    error.response = { data: result, status: response.status };
                    throw error;
                }

                return result;
            } catch (error) {
                if (i === retries - 1) throw error;
                await new Promise(resolve => setTimeout(resolve, 1000 * (i + 1)));
            }
        }
    }

    /**
     * GET request
     */
    async get(endpoint, params = {}) {
        return this.request('GET', endpoint, params);
    }

    /**
     * POST request
     */
    async post(endpoint, data = {}) {
        return this.request('POST', endpoint, data);
    }

    /**
     * PUT request
     */
    async put(endpoint, data = {}) {
        return this.request('PUT', endpoint, data);
    }

    /**
     * DELETE request
     */
    async delete(endpoint) {
        return this.request('DELETE', endpoint);
    }

    /**
     * Subscribe to WebSocket channel
     */
    subscribe(channelName, eventName, callback) {
        if (!this.pusher) {
            console.warn('[API Service] Pusher not initialized. Cannot subscribe to channel.');
            return null;
        }

        try {
            const channel = this.pusher.subscribe(channelName);
            
            channel.bind(eventName, callback);
            
            // Store channel reference
            if (!this.channels[channelName]) {
                this.channels[channelName] = {};
            }
            this.channels[channelName][eventName] = callback;

            console.log(`[API Service] Subscribed to ${channelName}.${eventName}`);
            
            return channel;
        } catch (error) {
            console.error(`[API Service] Failed to subscribe to ${channelName}:`, error);
            return null;
        }
    }

    /**
     * Unsubscribe from WebSocket channel
     */
    unsubscribe(channelName) {
        if (!this.pusher) return;

        try {
            this.pusher.unsubscribe(channelName);
            delete this.channels[channelName];
            console.log(`[API Service] Unsubscribed from ${channelName}`);
        } catch (error) {
            console.error(`[API Service] Failed to unsubscribe from ${channelName}:`, error);
        }
    }

    /**
     * Convenience methods for common operations
     */
    
    // Customers
    async getCustomers(params = {}) {
        return this.get('/customers', params);
    }

    async getCustomer(id) {
        return this.get(`/customers/${id}`);
    }

    async createCustomer(data) {
        return this.post('/customers', data);
    }

    async updateCustomer(id, data) {
        return this.put(`/customers/${id}`, data);
    }

    async deleteCustomer(id) {
        return this.delete(`/customers/${id}`);
    }

    // Drivers
    async getDrivers(params = {}) {
        return this.get('/drivers', params);
    }

    async getDriver(id) {
        return this.get(`/drivers/${id}`);
    }

    async createDriver(data) {
        return this.post('/drivers', data);
    }

    async updateDriver(id, data) {
        return this.put(`/drivers/${id}`, data);
    }

    async updateDriverLocation(id, latitude, longitude) {
        return this.put(`/drivers/${id}/location`, { latitude, longitude });
    }

    async deleteDriver(id) {
        return this.delete(`/drivers/${id}`);
    }

    // Driver Documents
    async getDriverDocuments(id) {
        return this.get(`/drivers/${id}/documents`);
    }

    async addDriverDocument(id, data) {
        return this.post(`/drivers/${id}/documents`, data);
    }

    async updateDriverDocument(id, docId, data) {
        return this.put(`/drivers/${id}/documents/${docId}`, data);
    }

    async verifyDriverDocument(id, docId, verified, status) {
        return this.patch(`/drivers/${id}/documents/${docId}/verify`, { verified, status });
    }

    // Orders
    async getOrders(params = {}) {
        return this.get('/orders', params);
    }

    async getOrder(id) {
        return this.get(`/orders/${id}`);
    }

    async createOrder(data) {
        return this.post('/orders', data);
    }

    async updateOrder(id, data) {
        return this.put(`/orders/${id}`, data);
    }

    async updateOrderStatus(id, status) {
        return this.put(`/orders/${id}/status`, { status });
    }

    async assignDriverToOrder(orderId, driverId) {
        return this.put(`/orders/${orderId}/assign-driver`, { driver_id: driverId });
    }

    async deleteOrder(id) {
        return this.delete(`/orders/${id}`);
    }

    // Zones
    async getZones(params = {}) {
        return this.get('/zones', params);
    }

    async getZone(id) {
        return this.get(`/zones/${id}`);
    }

    async createZone(data) {
        return this.post('/zones', data);
    }

    async updateZone(id, data) {
        return this.put(`/zones/${id}`, data);
    }

    async deleteZone(id) {
        return this.delete(`/zones/${id}`);
    }

    // Services
    async getServices(params = {}) {
        return this.get('/services', params);
    }

    async getService(id) {
        return this.get(`/services/${id}`);
    }

    async createService(data) {
        return this.post('/services', data);
    }

    async updateService(id, data) {
        return this.put(`/services/${id}`, data);
    }

    async deleteService(id) {
        return this.delete(`/services/${id}`);
    }

    // Settings
    async getSettings(params = {}) {
        return this.get('/settings', params);
    }

    async getSetting(key) {
        return this.get(`/settings/${key}`);
    }

    async getGlobalSettings() {
        return this.get('/settings/global');
    }

    async updateSetting(key, data) {
        return this.put(`/settings/${key}`, data);
    }

    async updateGlobalSettings(data) {
        return this.put('/settings/global', data);
    }

    // Reports
    async getUserReport(params = {}) {
        return this.get('/reports/users', params);
    }

    async getDriverReport(params = {}) {
        return this.get('/reports/drivers', params);
    }

    async getRideReport(params = {}) {
        return this.get('/reports/rides', params);
    }

    async getTransactionReport(params = {}) {
        return this.get('/reports/transactions', params);
    }

    // Documents (templates)
    async getDocuments(params = {}) {
        return this.get('/documents', params);
    }

    async getDocument(id) {
        return this.get(`/documents/${id}`);
    }

    async createDocument(data) {
        return this.post('/documents', data);
    }

    async updateDocument(id, data) {
        return this.put(`/documents/${id}`, data);
    }

    async deleteDocument(id) {
        return this.delete(`/documents/${id}`);
    }

    // Languages
    async getLanguages(params = {}) {
        return this.get('/languages', params);
    }

    async getLanguage(id) {
        return this.get(`/languages/${id}`);
    }

    // Currencies
    async getCurrencies(params = {}) {
        return this.get('/currencies', params);
    }

    async getCurrency(params = {}) {
        // Get active currency by default
        return this.get('/currencies/active', params);
    }

    async getCurrencyById(id) {
        return this.get(`/currencies/${id}`);
    }

    // Subscription Plans
    async getSubscriptionPlans(params = {}) {
        return this.get('/subscription-plans', params);
    }

    async getSubscriptionPlan(id) {
        return this.get(`/subscription-plans/${id}`);
    }

    async createSubscriptionPlan(data) {
        return this.post('/subscription-plans', data);
    }

    async updateSubscriptionPlan(id, data) {
        return this.put(`/subscription-plans/${id}`, data);
    }

    async deleteSubscriptionPlan(id) {
        return this.delete(`/subscription-plans/${id}`);
    }

    async getSubscriptionPlanSubscribers(id) {
        return this.get(`/subscription-plans/${id}/subscribers`);
    }

    async getSubscriptionPlanEarnings(id, params = {}) {
        return this.get(`/subscription-plans/${id}/earnings`, params);
    }

    // Subscription History
    async getSubscriptionHistory(params = {}) {
        return this.get('/subscription-history', params);
    }

    // Intercity Services
    async getIntercityServices(params = {}) {
        return this.get('/intercity-services', params);
    }

    async getIntercityService(id) {
        return this.get(`/intercity-services/${id}`);
    }

    async createIntercityService(data) {
        return this.post('/intercity-services', data);
    }

    async updateIntercityService(id, data) {
        return this.put(`/intercity-services/${id}`, data);
    }

    async deleteIntercityService(id) {
        return this.delete(`/intercity-services/${id}`);
    }

    // Intercity Orders
    async getIntercityOrders(params = {}) {
        return this.get('/intercity-orders', params);
    }

    async getIntercityOrder(id) {
        return this.get(`/intercity-orders/${id}`);
    }

    async deleteIntercityOrder(id) {
        return this.delete(`/intercity-orders/${id}`);
    }

    // CMS Pages
    async getCmsPages(params = {}) {
        return this.get('/cms-pages', params);
    }

    async getCmsPage(id) {
        return this.get(`/cms-pages/${id}`);
    }

    async createCmsPage(data) {
        return this.post('/cms-pages', data);
    }

    async updateCmsPage(id, data) {
        return this.put(`/cms-pages/${id}`, data);
    }

    async deleteCmsPage(id) {
        return this.delete(`/cms-pages/${id}`);
    }

    // Banners
    async getBanners(params = {}) {
        return this.get('/banners', params);
    }

    async getBanner(id) {
        return this.get(`/banners/${id}`);
    }

    async createBanner(data) {
        return this.post('/banners', data);
    }

    async updateBanner(id, data) {
        return this.put(`/banners/${id}`, data);
    }

    async deleteBanner(id) {
        return this.delete(`/banners/${id}`);
    }

    // FAQs
    async getFaqs(params = {}) {
        return this.get('/faqs', params);
    }

    async getFaq(id) {
        return this.get(`/faqs/${id}`);
    }

    async createFaq(data) {
        return this.post('/faqs', data);
    }

    async updateFaq(id, data) {
        return this.put(`/faqs/${id}`, data);
    }

    async deleteFaq(id) {
        return this.delete(`/faqs/${id}`);
    }

    // On-Boarding
    async getOnBoarding(params = {}) {
        return this.get('/on-boarding', params);
    }

    async getOnBoardingPage(id) {
        return this.get(`/on-boarding/${id}`);
    }

    async createOnBoarding(data) {
        return this.post('/on-boarding', data);
    }

    async updateOnBoarding(id, data) {
        return this.put(`/on-boarding/${id}`, data);
    }

    async deleteOnBoarding(id) {
        return this.delete(`/on-boarding/${id}`);
    }

    // File Uploads
    async uploadImage(file, folder = 'images', oldUrl = null) {
        const formData = new FormData();
        formData.append('file', file);
        formData.append('folder', folder);
        if (oldUrl) {
            formData.append('old_url', oldUrl);
        }
        
        // Use post method which will handle FormData correctly
        return this.post('/upload/image', formData);
    }

    async uploadImageBase64(imageData, folder = 'images', filename = null, oldUrl = null) {
        const data = {
            image: imageData,
            folder: folder,
        };
        
        if (filename) {
            data.filename = filename;
        }
        if (oldUrl) {
            data.old_url = oldUrl;
        }
        
        return this.post('/upload/image-base64', data);
    }

    async deleteImage(url) {
        return this.delete('/upload/image', { url: url });
    }
}

// Create global instance (with error handling)
try {
    window.apiService = new ApiService();
    console.log('✅ API Service auto-initialized from api-service.js');
} catch (e) {
    console.error('❌ Error auto-initializing API Service:', e);
    // Don't set window.apiService if initialization fails
}

// Export for module systems
if (typeof module !== 'undefined' && module.exports) {
    module.exports = ApiService;
}

