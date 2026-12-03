const backendUrl = (import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000').replace(/\/$/, '')
const privatePath = '/api/v1/private'

export const privateApiUrl = backendUrl.endsWith(privatePath) ? backendUrl : `${backendUrl}${privatePath}`
