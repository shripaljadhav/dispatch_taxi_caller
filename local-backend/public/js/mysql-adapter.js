/**
 * MySQL API Adapter for Admin Panel
 * Provides helper functions to call MySQL REST APIs with credentials
 */

const MySQLAPI = {
    baseURL: '/api',
    
    /**
     * Make API request with credentials
     */
    async request(endpoint, options = {}) {
        const defaultOptions = {
            credentials: 'same-origin',
            headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
            }
        };
        
        const mergedOptions = {
            ...defaultOptions,
            ...options,
            headers: {
                ...defaultOptions.headers,
                ...options.headers
            }
        };
        
        const response = await fetch(`${this.baseURL}${endpoint}`, mergedOptions);
        return await response.json();
    },
    
    /**
     * GET request
     */
    async get(endpoint) {
        return this.request(endpoint, { method: 'GET' });
    },
    
    /**
     * POST request
     */
    async post(endpoint, data) {
        return this.request(endpoint, {
            method: 'POST',
            body: JSON.stringify(data)
        });
    },
    
    /**
     * PUT request
     */
    async put(endpoint, data) {
        return this.request(endpoint, {
            method: 'PUT',
            body: JSON.stringify(data)
        });
    },
    
    /**
     * DELETE request
     */
    async delete(endpoint) {
        return this.request(endpoint, { method: 'DELETE' });
    },
    
    // Entity-specific methods
    customers: {
        getAll: () => MySQLAPI.get('/customers'),
        get: (id) => MySQLAPI.get(`/customers/${id}`),
        create: (data) => MySQLAPI.post('/customers', data),
        update: (id, data) => MySQLAPI.put(`/customers/${id}`, data),
        delete: (id) => MySQLAPI.delete(`/customers/${id}`)
    },
    
    drivers: {
        getAll: () => MySQLAPI.get('/drivers'),
        get: (id) => MySQLAPI.get(`/drivers/${id}`),
        create: (data) => MySQLAPI.post('/drivers', data),
        update: (id, data) => MySQLAPI.put(`/drivers/${id}`, data),
        delete: (id) => MySQLAPI.delete(`/drivers/${id}`)
    },
    
    services: {
        getAll: () => MySQLAPI.get('/services'),
        get: (id) => MySQLAPI.get(`/services/${id}`),
        create: (data) => MySQLAPI.post('/services', data),
        update: (id, data) => MySQLAPI.put(`/services/${id}`, data),
        delete: (id) => MySQLAPI.delete(`/services/${id}`)
    },
    
    zones: {
        getAll: () => MySQLAPI.get('/zones'),
        get: (id) => MySQLAPI.get(`/zones/${id}`),
        create: (data) => MySQLAPI.post('/zones', data),
        update: (id, data) => MySQLAPI.put(`/zones/${id}`, data),
        delete: (id) => MySQLAPI.delete(`/zones/${id}`)
    },
    
    vehicleTypes: {
        getAll: () => MySQLAPI.get('/vehicle-types'),
        get: (id) => MySQLAPI.get(`/vehicle-types/${id}`),
        create: (data) => MySQLAPI.post('/vehicle-types', data),
        update: (id, data) => MySQLAPI.put(`/vehicle-types/${id}`, data),
        delete: (id) => MySQLAPI.delete(`/vehicle-types/${id}`)
    }
};

console.log('✅ MySQL API Adapter loaded');













