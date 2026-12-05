import type { HttpContext } from '@adonisjs/core/http'
import db from '@adonisjs/lucid/services/db'
import LoanService, { LibraryError } from '#services/loan_service'
import LibraryQueries from '../queries/library_queries.js'
import { loanValidator } from '#validators/loan_validator'

const loanService = new LoanService()
const queries = new LibraryQueries()

async function isAdmin(ctx: HttpContext) {
  const user = await db.from('users').where('id', ctx.auth.user!.id).first()
  return user?.role === 'admin'
}

export default class LoansController {
  async requestLoan(ctx: HttpContext) {
    if (await isAdmin(ctx)) {
      return ctx.response.forbidden({ message: 'Student required' })
    }

    const { bookId } = await ctx.request.validateUsing(loanValidator)

    try {
      const result = await loanService.request(ctx.auth.user!.id, bookId)
      return ctx.response.created(result)
    } catch (error) {
      if (error instanceof LibraryError) {
        return ctx.response.status(error.status).send({ message: error.message })
      }
      throw error
    }
  }

  async history({ auth }: HttpContext) {
    return queries.loans(auth.user!.id)
  }

  async loans(ctx: HttpContext) {
    if (!(await isAdmin(ctx))) {
      return ctx.response.forbidden({ message: 'Administrator required' })
    }
    return queries.loans()
  }

  private async changeStatus(ctx: HttpContext, target: 'approved' | 'rejected' | 'returned') {
    if (!(await isAdmin(ctx))) {
      return ctx.response.forbidden({ message: 'Administrator required' })
    }

    try {
      return await loanService.transition(Number(ctx.params.id), target)
    } catch (error) {
      if (error instanceof LibraryError) {
        return ctx.response.status(error.status).send({ message: error.message })
      }
      throw error
    }
  }

  async approve(ctx: HttpContext) {
    return this.changeStatus(ctx, 'approved')
  }

  async reject(ctx: HttpContext) {
    return this.changeStatus(ctx, 'rejected')
  }

  async returnBook(ctx: HttpContext) {
    return this.changeStatus(ctx, 'returned')
  }
  async dashboard(ctx: HttpContext) {
    if (!(await isAdmin(ctx))) {
      return ctx.response.forbidden({ message: 'Administrator required' })
    }

    const [books, users, statuses] = await Promise.all([
      db.from('books').count('* as total').first(),
      db.from('users').count('* as total').first(),
      db.from('loans').select('status').count('* as total').groupBy('status'),
    ])

    return {
      books: Number(books?.total),
      users: Number(users?.total),
      loans: statuses,
    }
  }
}
