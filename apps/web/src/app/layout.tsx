import "./globals.css";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Aqario – Your Smart Property Hub",
  description: "Search, filter, and connect with real estate opportunities.",
  alternates: { canonical: "/" }
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ar" dir="rtl">
      <body className="min-h-dvh">
        <header className="border-b">
          <div className="container py-3 flex items-center justify-between">
            <a href="/" className="font-bold">Aqario</a>
            <nav className="flex gap-4 text-sm">
              <a href="/properties">العقارات</a>
            </nav>
          </div>
        </header>
        <main className="container py-6">{children}</main>
        <footer className="border-t">
          <div className="container py-6 text-sm">© {new Date().getFullYear()} Aqario</div>
        </footer>
      </body>
    </html>
  );
}