/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{vue,js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // Material You Color System (Purple/Violet seed: #6750A4)
        'md-background': '#FFFBFE',
        'md-on-background': '#1C1B1F',
        'md-primary': '#6750A4',
        'md-on-primary': '#FFFFFF',
        'md-secondary-container': '#E8DEF8',
        'md-on-secondary-container': '#1D192B',
        'md-tertiary': '#7D5260',
        'md-on-tertiary': '#FFFFFF',
        'md-surface': '#FFFBFE',
        'md-surface-container': '#F3EDF7',
        'md-surface-container-low': '#E7E0EC',
        'md-on-surface': '#1C1B1F',
        'md-on-surface-variant': '#49454F',
        'md-outline': '#79747E',
        'md-border': '#79747E',
      },
      fontFamily: {
        sans: ['Roboto', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        display: ['Space Grotesk', 'Roboto', 'ui-sans-serif', 'system-ui', 'sans-serif'],
      },
      fontSize: {
        'display-large': ['3.5rem', { lineHeight: '1.2', letterSpacing: '-0.01em' }],
        'headline-large': ['3rem', { lineHeight: '1.2', letterSpacing: '-0.01em' }],
        'headline-medium': ['2rem', { lineHeight: '1.3', letterSpacing: '0' }],
        'title-large': ['1.5rem', { lineHeight: '1.4', letterSpacing: '0' }],
        'body-large': ['1.25rem', { lineHeight: '1.5', letterSpacing: '0' }],
        'body-medium': ['1rem', { lineHeight: '1.5', letterSpacing: '0' }],
        'label-medium': ['0.875rem', { lineHeight: '1.4', letterSpacing: '0.01em' }],
        'label-small': ['0.75rem', { lineHeight: '1.4', letterSpacing: '0.01em' }],
      },
      borderRadius: {
        'md-xs': '8px',
        'md-sm': '12px',
        'md-md': '16px',
        'md-lg': '24px',
        'md-xl': '28px',
        'md-2xl': '32px',
        'md-3xl': '48px',
      },
      transitionDuration: {
        'md-fast': '200ms',
        'md-standard': '300ms',
        'md-slow': '400ms',
      },
      transitionTimingFunction: {
        'md-standard': 'cubic-bezier(0.2, 0, 0, 1)',
      },
      boxShadow: {
        'md-elevation-1': '0px 1px 2px 0px rgba(0, 0, 0, 0.3), 0px 1px 3px 1px rgba(0, 0, 0, 0.15)',
        'md-elevation-2': '0px 1px 2px 0px rgba(0, 0, 0, 0.3), 0px 2px 6px 2px rgba(0, 0, 0, 0.15)',
        'md-elevation-3': '0px 1px 3px 0px rgba(0, 0, 0, 0.3), 0px 4px 8px 3px rgba(0, 0, 0, 0.15)',
      },
    },
  },
  plugins: [],
}