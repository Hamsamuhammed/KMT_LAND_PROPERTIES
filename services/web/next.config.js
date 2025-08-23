/** @type {import('next').NextConfig} */
const API = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000/api";
export default {
  async rewrites() {
    return [{ source: "/api/:path*", destination: `${API}/:path*` }];
  }
};
