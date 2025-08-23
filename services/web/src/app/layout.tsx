export const metadata = { title: "Aqario", description: "AI-powered real estate hub" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en"><body style={{background:"#0f172a",color:"#e2e8f0",fontFamily:"Inter, system-ui, sans-serif"}}>{children}</body></html>
  );
}
