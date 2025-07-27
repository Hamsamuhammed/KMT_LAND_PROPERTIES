/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  images: {
    domains: ['localhost', 'kmt-land.com'], // أضف الدومين حسب API/صورك
  },
};
module.exports = nextConfig;
