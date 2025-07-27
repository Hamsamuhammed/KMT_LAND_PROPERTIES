/** @type {import('next').NextConfig} */
const nextConfig = {
    reactStrictMode: true,
    env: {
        API_URL: process.env.API_URL || 'http://localhost:8000',
        ANALYTICS_ID: process.env.ANALYTICS_ID
    },
    async rewrites() {
        return [
            {
                source: '/api/:path*',
                destination: 'http://localhost:8000/:path*'
            }
        ]
    }
}

module.exports = nextConfig
