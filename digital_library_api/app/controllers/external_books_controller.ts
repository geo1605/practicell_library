import { HttpContext } from '@adonisjs/core/http'
import Book from '#models/book'
import OpenLibraryService from '#services/open_library_service'
import {
  externalBookImportValidator,
  externalBookSearchValidator,
} from '#validators/external_book_validator'

const openLibrary = new OpenLibraryService()

export default class ExternalBooksController {
  async search({ request, response }: HttpContext) {
    const { q } = await request.validateUsing(externalBookSearchValidator)
    try {
      return response.ok({ data: await openLibrary.search(q) })
    } catch {
      return response.badGateway({ error: 'No se pudo consultar Open Library' })
    }
  }

  async import({ request, response }: HttpContext) {
    const payload = await request.validateUsing(externalBookImportValidator)
    const existing = await Book.findBy('externalKey', payload.externalKey)
    if (existing) {
      return response.conflict({ error: 'El libro ya fue importado', book: existing })
    }

    try {
      const book = await Book.create({
        externalKey: payload.externalKey,
        title: payload.title,
        author: payload.author,
        copies: payload.copies,
        coverUrl: payload.coverUrl ?? null,
      })
      return response.created({ data: book })
    } catch (error) {
      // The unique index also protects concurrent import requests.
      if (error && typeof error === 'object' && 'code' in error && error.code === 'ER_DUP_ENTRY') {
        return response.conflict({ error: 'El libro ya fue importado' })
      }
      throw error
    }
  }
}
