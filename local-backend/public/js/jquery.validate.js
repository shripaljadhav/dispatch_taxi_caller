async function getFirebaseConfig() {
    // Helper function to safely decrypt cookie
    function safeDecrypt(cookieName) {
        try {
            const cookieValue = $.cookie(cookieName);
            if (!cookieValue) return null;
            return $.decrypt(cookieValue);
        } catch (e) {
            console.warn(`Failed to decrypt cookie ${cookieName}:`, e);
            return null;
        }
    }
    
    // Try to get config from cookies first
    const cookieConfig = {
        apiKey: safeDecrypt('XSRF-TOKEN-AK'),
        authDomain: safeDecrypt('XSRF-TOKEN-AD'),
        databaseURL: safeDecrypt('XSRF-TOKEN-DU'),
        projectId: safeDecrypt('XSRF-TOKEN-PI'),
        storageBucket: safeDecrypt('XSRF-TOKEN-SB'),
        messagingSenderId: safeDecrypt('XSRF-TOKEN-MS'),
        appId: safeDecrypt('XSRF-TOKEN-AI'),
        measurementId: safeDecrypt('XSRF-TOKEN-MI')
    };
    
    // If cookies have valid config, use them
    if (cookieConfig.apiKey && cookieConfig.authDomain) {
        console.log("Using Firebase config from cookies");
        return cookieConfig;
    }
    
    // Fall back to server config
    if (typeof window !== 'undefined' && window.firebaseConfigFromServer) {
        console.log("Using Firebase config from server (window object)");
        return window.firebaseConfigFromServer;
    }
    
    // Last resort: return empty config (will be handled by initializeFirebase)
    console.warn("No Firebase config found in cookies or window object");
    return cookieConfig;
}

// Firebase initialization DISABLED - Application migrated to MySQL
async function initializeFirebase() {
    try {
        console.warn('⚠️ [MYSQL] Firebase initialization disabled - application uses MySQL API');
        // Check if firebase exists without throwing error - use typeof check to avoid ReferenceError
        if (typeof window !== 'undefined' && typeof window.firebase !== 'undefined' && window.firebase) {
            console.warn('⚠️ [MYSQL] Firebase object detected but not used - application uses MySQL API');
        }
        // Ensure firebase is not accessed - set a dummy object if needed to prevent errors
        if (typeof window !== 'undefined' && typeof window.firebase === 'undefined') {
            // Create a dummy firebase object to prevent ReferenceError if code tries to access it
            window.firebase = null;
        }
        return false; // Always return false to prevent Firebase initialization
    } catch (error) {
        // Silently catch any errors related to firebase not being defined
        console.warn('⚠️ [MYSQL] Firebase initialization skipped - application uses MySQL API', error);
        // Ensure firebase is set to null to prevent future errors
        if (typeof window !== 'undefined') {
            try {
                window.firebase = null;
            } catch (e) {
                // Ignore
            }
        }
        return false;
    }
}

// Firebase authentication DISABLED - Application migrated to MySQL
async function authenticateFirebase() {
    console.warn('⚠️ [MYSQL] Firebase authentication disabled - application uses MySQL API');
    return false; // Always return false to prevent Firebase authentication
}

// Firebase storeJsonFile DISABLED - Application migrated to MySQL
async function storeJsonFile() {
    console.warn('⚠️ [MYSQL] storeJsonFile disabled - use MySQL API instead');
    return Promise.resolve(); // Return resolved promise to prevent errors
}

// Firebase initialization DISABLED - Application migrated to MySQL
// No Firebase initialization on page load
$(document).ready(function() {
    console.log('✅ [MYSQL] Firebase initialization disabled - using MySQL API');
    window.firebaseAuthReady = false; // Set to false to prevent any Firebase-dependent code from running
});
