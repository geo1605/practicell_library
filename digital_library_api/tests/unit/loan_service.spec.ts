import { test } from '@japa/runner'
import db from '@adonisjs/lucid/services/db'
import LoanService, { LibraryError } from '#services/loan_service'

function createMockTrx(options: {
  book?: { id: number; copies: number } | null
  existingLoan?: { id: number; status: string } | null
  loan?: { id: number; book_id: number; status: string } | null
  activeLoans?: { id: number }[]
}) {
  return {
    from(table: string) {
      let queryCondition: Record<string, any> = {}
      let isInStatus = false
      let isSelectId = false

      const builder: any = {
        where(colOrObj: any, val?: any) {
          if (typeof colOrObj === 'string') {
            queryCondition[colOrObj] = val
          } else {
            queryCondition = { ...queryCondition, ...colOrObj }
          }
          return builder
        },
        whereIn() {
          isInStatus = true
          return builder
        },
        select() {
          isSelectId = true
          return builder
        },
        forUpdate() {
          if (table === 'loans' && isSelectId) {
            return Promise.resolve(options.activeLoans ?? [])
          }
          return builder
        },
        first() {
          if (table === 'books') return Promise.resolve(options.book ?? null)
          if (table === 'loans' && isInStatus) return Promise.resolve(options.existingLoan ?? null)
          if (table === 'loans') return Promise.resolve(options.loan ?? null)
          return Promise.resolve(null)
        },
        update() {
          return Promise.resolve(1)
        },
      }
      return builder
    },
    table() {
      return {
        insert: () => Promise.resolve([1]),
      }
    },
  }
}

test.group('LoanService', () => {
  test('rejects duplicate loan request with 409', async ({ assert }) => {
    const originalTransaction = db.transaction
    const fakeTrx = createMockTrx({
      book: { id: 1, copies: 2 },
      existingLoan: { id: 10, status: 'pending' },
    })

    ;(db as any).transaction = async (cb: any) => cb(fakeTrx)

    try {
      await new LoanService().request(5, 1)
      assert.fail('Expected LibraryError 409 to be thrown')
    } catch (error) {
      assert.instanceOf(error, LibraryError)
      assert.equal((error as LibraryError).status, 409)
      assert.equal((error as LibraryError).message, 'Active request already exists')
    } finally {
      ;(db as any).transaction = originalTransaction
    }
  })

  test('prevents overbooking when no copies are available (409)', async ({ assert }) => {
    const originalTransaction = db.transaction
    const fakeTrx = createMockTrx({
      book: { id: 1, copies: 1 },
      loan: { id: 20, book_id: 1, status: 'pending' },
      activeLoans: [{ id: 15 }],
    })

    ;(db as any).transaction = async (cb: any) => cb(fakeTrx)

    try {
      await new LoanService().transition(20, 'approved')
      assert.fail('Expected LibraryError 409 to be thrown')
    } catch (error) {
      assert.instanceOf(error, LibraryError)
      assert.equal((error as LibraryError).status, 409)
      assert.equal((error as LibraryError).message, 'No copies available')
    } finally {
      ;(db as any).transaction = originalTransaction
    }
  })
})
