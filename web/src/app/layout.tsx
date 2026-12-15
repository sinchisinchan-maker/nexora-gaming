import type { Metadata } from "next";
import { Inter, Sora, Space_Grotesk } from "next/font/google";
import "./globals.css";
import { NexoraProvider } from "@/lib/nexora-context";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";

const spaceGrotesk = Space_Grotesk({ subsets: ["latin"], variable: "--font-space-grotesk" });
const inter = Inter({ subsets: ["latin"], variable: "--font-inter" });
const sora = Sora({ subsets: ["latin"], variable: "--font-sora" });

export const metadata: Metadata = {
  title: "NEXORA GAMING | Gear Up. Game On. Dominate.",
  description: "International pro-grade gaming hardware marketplace — laptops, RTX rigs, OLED monitors, peripherals & AI setup builder.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${spaceGrotesk.variable} ${inter.variable} ${sora.variable}`}>
      <body className="min-h-screen bg-nexora-bg font-sans text-white antialiased">
        <NexoraProvider>
          <Navbar />
          <main className="min-h-[70vh]">{children}</main>
          <Footer />
        </NexoraProvider>
      </body>
    </html>
  );
}
