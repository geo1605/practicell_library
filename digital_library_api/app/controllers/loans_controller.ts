import { DateTime } from 'luxon'
import type { HttpContext } from '@adonisjs/core/http'
import Book from '#models/book'
import Loan from '#models/loan'
import { createLoanValidator } from '#validators/loan_validator'

export default class LoansController {
  async index({ auth, response }: HttpContext) {
    const user = auth.getUserOrFail()
    const query = Loan.query().preload('book').orderBy('id', 'desc')

    if (user.role === 'admin') {
      query.preload('user')
    } else {
      query.where('userId', user.id)
    }

    const loans = await query
    return response.ok({ data: loans })
  }

  async store({ auth, request, response }: HttpContext) {
    const user = auth.getUserOrFail()
    if (user.role !== 'student') {
      return response.forbidden({ error: 'Solo los estudiantes pueden solicitar préstamos' })
    }

    const { bookId } = await request.validateUsing(createLoanValidator)
    const book = await Book.find(bookId)
    if (!book) {
      return response.notFound({ error: 'Libro no encontrado' })
    }

    const existing = await Loan.query()
      .where('userId', user.id)
      .where('bookId', book.id)
      .whereIn('status', ['pending', 'approved'])
      .first()
    if (existing) {
      return response.conflict({
        error: 'Ya tienes una solicitud o préstamo activo para este libro',
      })
    }

    const approvedCountRow = await Loan.query()
      .where('bookId', book.id)
      .where('status', 'approved')
      .count('* as total')
      .first()
    const approvedCount = Number(approvedCountRow?.$extras.total ?? 0)
    if (book.copies - approvedCount <= 0) {
      return response.conflict({ error: 'No hay copias disponibles en este momento' })
    }

    const loan = await Loan.create({
      userId: user.id,
      bookId: book.id,
      status: 'pending',
    })

    return response.created({ data: loan })
  }

  async approve({ params, response }: HttpContext) {
    const loan = await Loan.find(params.id)
    if (!loan) {
      return response.notFound({ error: 'Préstamo no encontrado' })
    }

    if (loan.status !== 'pending') {
      return response.conflict({ error: 'Solo se pueden aprobar préstamos pendientes' })
    }

    const book = await Book.find(loan.bookId)
    const approvedCountRow = await Loan.query()
      .where('bookId', loan.bookId)
      .where('status', 'approved')
      .count('* as total')
      .first()
    const approvedCount = Number(approvedCountRow?.$extras.total ?? 0)
    if (!book || book.copies - approvedCount <= 0) {
      return response.conflict({ error: 'No hay copias disponibles para aprobar este préstamo' })
    }

    loan.status = 'approved'
    loan.dueAt = DateTime.now().plus({ days: 14 })
    await loan.save()

    return response.ok({ data: loan })
  }

  async reject({ params, response }: HttpContext) {
    const loan = await Loan.find(params.id)
    if (!loan) {
      return response.notFound({ error: 'Préstamo no encontrado' })
    }

    if (loan.status !== 'pending') {
      return response.conflict({ error: 'Solo se pueden rechazar préstamos pendientes' })
    }

    loan.status = 'rejected'
    await loan.save()

    return response.ok({ data: loan })
  }

  async returnLoan({ params, response }: HttpContext) {
    const loan = await Loan.find(params.id)
    if (!loan) {
      return response.notFound({ error: 'Préstamo no encontrado' })
    }

    if (loan.status !== 'approved') {
      return response.conflict({ error: 'Solo se pueden devolver préstamos aprobados' })
    }

    loan.status = 'returned'
    loan.returnedAt = DateTime.now()
    await loan.save()

    return response.ok({ data: loan })
  }
}
