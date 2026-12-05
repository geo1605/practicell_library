import { readFileSync } from 'node:fs'
import env from '#start/env'
import { defineConfig } from '@adonisjs/lucid'
import type { ConnectionOptions } from 'mysql2'

const serverPublicKeyPath = env.get('DB_SERVER_PUBLIC_KEY_PATH')
const connection = {
  host: env.get('DB_HOST'),
  port: env.get('DB_PORT'),
  user: env.get('DB_USER'),
  password: env.get('DB_PASSWORD'),
  database: env.get('DB_DATABASE'),
  serverPublicKey: serverPublicKeyPath ? readFileSync(serverPublicKeyPath, 'utf8') : undefined,
  ...(serverPublicKeyPath ? {} : { allowPublicKeyRetrieval: true }),
} satisfies ConnectionOptions

const dbConfig = defineConfig({
  connection: 'mysql',
  connections: {
    mysql: {
      client: 'mysql2',
      connection,
      migrations: {
        naturalSort: true,
        paths: ['database/migrations'],
      },
    },
  },
})

export default dbConfig
