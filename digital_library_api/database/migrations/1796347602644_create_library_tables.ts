import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  async up() {
    this.schema.alterTable('users', (table) => {
      table.string('role', 20).notNullable().defaultTo('student')
    })

    this.schema.createTable('books', (table) => {
      table.increments('id')
      table.string('title', 255).notNullable()
      table.string('author', 255).notNullable()
      table.string('external_key', 255).nullable().unique()
      table.string('cover_url', 500).nullable()
      table.integer('copies').unsigned().notNullable()
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
    })

    this.schema.createTable('loans', (table) => {
      table.increments('id')
      table.integer('user_id').unsigned().notNullable().references('id').inTable('users')
      table.integer('book_id').unsigned().notNullable().references('id').inTable('books')
      table
        .enu('status', ['pending', 'approved', 'rejected', 'returned'])
        .notNullable()
        .defaultTo('pending')
      table.timestamp('due_at').nullable()
      table.timestamp('returned_at').nullable()
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').nullable()
      table.index(['book_id', 'status'])
      table.index(['user_id', 'book_id', 'status'])
    })
  }

  async down() {
    this.schema.dropTable('loans')
    this.schema.dropTable('books')
    this.schema.alterTable('users', (table) => {
      table.dropColumn('role')
    })
  }
}
