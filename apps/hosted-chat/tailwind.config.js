/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{vue,js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: 'var(--nfq-primary)',
        secondary: 'var(--nfq-secondary)',
        bg: 'var(--nfq-bg)',
        text: 'var(--nfq-text)',
      },
    },
  },
  plugins: [
    require('@tailwindcss/typography'),
  ],
}
