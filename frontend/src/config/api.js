// 后端服务地址：全局唯一出处，改端口/域名可以直接改 frontend/.env 里的 VITE_API_BASE_URL
const DEFAULT_API_V1 = 'http://localhost:8000/api/v1'
export const API_V1 = import.meta.env.VITE_API_BASE_URL || DEFAULT_API_V1
export const API_HOST = API_V1.replace(/\/api\/v1\/?$/, '')
