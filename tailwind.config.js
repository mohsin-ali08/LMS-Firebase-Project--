/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/**/*.{js,ts,jsx,tsx,mdx}",
    "./public/index.html",
  ],
  theme: {
    extend: {
      colors: {
        primary: "#0D9488",
        "primary-foreground": "#FFFFFF",
        secondary: "#2DD4BF",
        accent: "#D97706",
        background: "#F0FDFA",
        foreground: "#134E4A",
        card: "#FFFFFF",
        muted: "#E8F1F4",
        "muted-foreground": "#475569",
      },
      fontFamily: {
        heading: ["Poppins", "sans-serif"],
        body: ["Open Sans", "sans-serif"],
      },
      boxShadow: {
        soft: "0 18px 40px -18px rgba(13,148,136,0.35)",
        card: "0 8px 28px rgba(15,23,42,0.06)",
      },
      backgroundImage: {
        "gradient-primary": "linear-gradient(135deg, #0D9488 0%, #134E4A 100%)",
        "gradient-hero": "linear-gradient(135deg, #0D9488 0%, #2DD4BF 100%)",
      },
    },
  },
  plugins: [require("@tailwindcss/line-clamp")],
};
