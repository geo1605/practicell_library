import type { HttpContext } from '@adonisjs/core/http'
import Book from '#models/book'
import Loan from '#models/loan'
import {
  bookSearchValidator,
  createBookValidator,
  updateBookValidator,
} from '#validators/book_validator'

export default class BooksController {
  async index({ request, response }: HttpContext) {
    const { q } = await request.validateUsing(bookSearchValidator, { data: request.qs() })
    const query = Book.query().orderBy('id', 'desc')

    if (q) {
      query.where((builder) => {
        builder.whereLike('title', `%${q}%`).orWhereLike('author', `%${q}%`)
      })
    }

    const books = await query
    return response.ok({ data: books })
  }

  async show({ params, response }: HttpContext) {
    const book = await Book.find(params.id)
    if (!book) {
      return response.notFound({ error: 'Libro no encontrado' })
    }

    return response.ok({ data: book })
  }

  async store({ request, response }: HttpContext) {
    const payload = await request.validateUsing(createBookValidator)

    try {
      const book = await Book.create({
        title: payload.title,
        author: payload.author,
        copies: payload.copies,
        coverUrl: payload.coverUrl ?? null,
        externalKey: payload.externalKey ?? null,
      })

      return response.created({ data: book })
    } catch (error) {
      if (error && typeof error === 'object' && 'code' in error && error.code === 'ER_DUP_ENTRY') {
        return response.conflict({ error: 'Ya existe un libro con esa clave externa' })
      }
      throw error
    }
  }

  async update({ params, request, response }: HttpContext) {
    const payload = await request.validateUsing(updateBookValidator)
    const book = await Book.find(params.id)
    if (!book) {
      return response.notFound({ error: 'Libro no encontrado' })
    }

    if (payload.copies !== undefined) {
      const activeCount = await Loan.query()
        .where('bookId', book.id)
        .where('status', 'approved')
        .count('* as total')
        .first()
      const activeLoans = Number(activeCount?.$extras.total ?? 0)
      if (payload.copies < activeLoans) {
        return response.conflict({
          error: 'No puedes reducir las copias por debajo de los préstamos activos',
        })
      }
    }

    book.merge({
      ...(payload.title !== undefined ? { title: payload.title } : {}),
      ...(payload.author !== undefined ? { author: payload.author } : {}),
      ...(payload.copies !== undefined ? { copies: payload.copies } : {}),
      ...(payload.coverUrl !== undefined ? { coverUrl: payload.coverUrl } : {}),
    })
    await book.save()

    return response.ok({ data: book })
  }

  async destroy({ params, response }: HttpContext) {
    const book = await Book.find(params.id)
    if (!book) {
      return response.notFound({ error: 'Libro no encontrado' })
    }

    const activeLoan = await Loan.query()
      .where('bookId', book.id)
      .whereIn('status', ['pending', 'approved'])
      .first()
    if (activeLoan) {
      return response.conflict({
        error: 'No se puede eliminar un libro con préstamos pendientes o activos',
      })
    }

    await book.delete()
    return response.ok({ message: 'Libro eliminado correctamente' })
  }
}
