/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        ink: '#122A1C',
        'ink-soft': '#46603F',
        concrete: '#E8F1E4',
        'concrete-2': '#D6E5D0',
        panel: '#FCFDF9',
        line: '#B3C8AC',
        signal: '#7BC043',
        'signal-deep': '#4F8B2C',
        brick: '#C0492E',
        organic: '#2E7D4F',
        plastic: '#C98A00',
        paperblue: '#2F6FB0',
        metal: '#5E6A66',
        glass: '#1F7F7D',
      },
      fontFamily: {
        sans: ['Archivo', 'ui-sans-serif', 'system-ui', 'sans-serif'],
        display: ['Archivo', 'ui-sans-serif', 'system-ui', 'sans-serif'],
      },
      fontSize: {
        display: ['clamp(2.6rem, 6.2vw, 4.75rem)', { lineHeight: '0.92', letterSpacing: '-0.035em' }],
        h2: ['clamp(1.7rem, 3.2vw, 2.4rem)', { lineHeight: '1.02', letterSpacing: '-0.025em' }],
        h3: ['1.25rem', { lineHeight: '1.2', letterSpacing: '-0.01em' }],
        small: ['0.8125rem', { lineHeight: '1.5' }],
        micro: ['0.6875rem', { lineHeight: '1.4', letterSpacing: '0.01em' }],
      },
      keyframes: {
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        resultIn: {
          '0%': { opacity: '0', transform: 'translateY(10px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        scanSweep: {
          '0%': { top: '0%' },
          '100%': { top: '100%' },
        },
        pulseDot: {
          '0%, 100%': { opacity: '1' },
          '50%': { opacity: '0.25' },
        },
      },
      animation: {
        fadeIn: 'fadeIn 180ms ease-out both',
        resultIn: 'resultIn 320ms cubic-bezier(0.22, 1, 0.36, 1) both',
        scanSweep: 'scanSweep 1.9s cubic-bezier(0.45, 0, 0.55, 1) infinite alternate',
        pulseDot: 'pulseDot 1.4s ease-in-out infinite',
      },
    },
  },
  plugins: [],
}
