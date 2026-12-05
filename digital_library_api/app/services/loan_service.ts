import db from '@adonisjs/lucid/services/db'

export class LibraryError extends Error {
  constructor(
    public status: number,
    message: string
  ) {
    super(message)
  }
}

export default class LoanService {
  async request(userId: number, bookId: number) {
    return db.transaction(async (trx) => {
      const book = await trx.from('books').where('id', bookId).forUpdate().first()
      if (!book) {
        throw new LibraryError(404, 'Book not found')
      }

      const [id] = await trx
        .table('loans')
        .insert({ user_id: userId, book_id: bookId, status: 'pending' })

      return { id, status: 'pending' }
    })
  }
}
