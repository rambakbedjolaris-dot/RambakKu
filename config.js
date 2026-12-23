// Opsional: override koneksi Supabase untuk deploy (Vercel env → file ini saat build).
// Prioritas app: localStorage user → nilai di sini / RAMBAKKU_CONFIG → meta tag → default di index.html
window.RAMBAKKU_CONFIG = window.RAMBAKKU_CONFIG || {};