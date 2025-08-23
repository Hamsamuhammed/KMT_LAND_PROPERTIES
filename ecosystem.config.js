module.exports = {
  apps: [
    // FastAPI backend
    {
      name: "aqario-fastapi",
      cwd: "./",
      script: "uvicorn",
      args: "app.main:app --host 0.0.0.0 --port 4000 --reload",
      interpreter: "python3",
      watch: false,
      env: {
        PORT: 4000,
        ENV: "production",
      },
    },
    // Express backend
    {
      name: "aqario-express",
      cwd: "./",
      script: "server.js",
      interpreter: "node",
      watch: false,
      env: {
        PORT: 5000,
        ENV: "production",
      },
    },
    // Next.js frontend
    {
      name: "aqario-web",
      cwd: "./services/web",
      script: "npm",
      args: "run dev",
      interpreter: "none",
      watch: false,
      env: {
        PORT: 3000,
        ENV: "production",
      },
    },
  ],
};
