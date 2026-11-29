import { defineConfig } from 'prisma/config'

// Node wczytuje zmienne z pliku .env do process.env
process.loadEnvFile()

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
    seed: 'node prisma/seed.ts',
  },
  datasource: {
    url: process.env['DATABASE_URL'],
  },
})
