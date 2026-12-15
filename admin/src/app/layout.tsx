import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "NEXORA GAMING | Admin Operations Console",
  description: "Catalogue, inventory, order fulfillment, promotions, and moderation dashboard.",
};

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="min-h-screen bg-nexora-bg text-white antialiased">{children}</body>
    </html>
  );
}
