// API URL helper
// Use environment variable or fallback to production backend
const PRODUCTION_API_URL = 'https://omzetai-backend.mrzkyfh.workers.dev';
const API_BASE_URL = (typeof window !== 'undefined' && window.location.hostname !== 'localhost' && !window.location.hostname.includes('127.0.0.1'))
  ? PRODUCTION_API_URL
  : (process.env.NEXT_PUBLIC_API_URL || PRODUCTION_API_URL);

// Debug: Log the API URL being used (remove in production)
if (typeof window !== 'undefined') {
  console.log('🔧 API Base URL:', API_BASE_URL);
}

export const getApiUrl = (endpoint) => {
  return `${API_BASE_URL}${endpoint}`;
};

// Fetch wrapper with error handling
export const apiFetch = async (endpoint, options = {}) => {
  const url = getApiUrl(endpoint);
  
  try {
    const response = await fetch(url, {
      ...options,
      headers: {
        'Content-Type': 'application/json',
        ...options.headers,
      },
    });
    
    const data = await response.json();
    
    if (!response.ok) {
      throw new Error(data.error || 'API request failed');
    }
    
    return { data, error: null };
  } catch (error) {
    console.error(`API Error (${endpoint}):`, error);
    return { data: null, error: error.message };
  }
};
