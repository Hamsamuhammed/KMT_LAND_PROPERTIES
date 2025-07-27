/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx}",
    "./src/components/**/*.{js,ts,jsx,tsx}"
  ],
  theme: {
    extend: {
      fontFamily: {
        tajawal: ['Tajawal', 'Arial', 'sans-serif'],
      },
      colors: {
        primary: '#2155CD',
        secondary: '#22A39F',
      },
    },
  },
  plugins: [],
}
