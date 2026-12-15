import type { Config } from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        nexora: {
          bg: "#080A0D",
          surface: "#11151B",
          card: "#171D25",
          lime: "#B6FF3B",
          purple: "#9146FF",
          border: "#292F39",
          muted: "#A0A8B4",
        },
      },
      fontFamily: {
        display: ["var(--font-space-grotesk)", "sans-serif"],
        sans: ["var(--font-inter)", "sans-serif"],
        promo: ["var(--font-sora)", "sans-serif"],
      },
    },
  },
  plugins: [],
};

export default config;
