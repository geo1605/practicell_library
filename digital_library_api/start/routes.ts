/*
|--------------------------------------------------------------------------
| Routes file
|--------------------------------------------------------------------------
|
| REST API route table organized by access level and role matrix:
| - Public: health check, register, login
| - Authenticated (student & admin): logout, /users/me, catalog read,
|   Open Library search, own/all loans read, student loan request
| - Admin-only (verified against MySQL per request): users listing/detail,
|   books CRUD, Open Library import, loan approval/rejection/return
|
*/

import router from '@adonisjs/core/services/router'
import { middleware } from '#start/kernel'

const AuthController = () => import('#controllers/auth_controller')
const BooksController = () => import('#controllers/books_controller')
const ExternalBooksController = () => import('#controllers/external_books_controller')
const LoansController = () => import('#controllers/loans_controller')
const UsersController = () => import('#controllers/users_controller')

// Public routes
router.get('/', async () => {
  return {
    hello: 'world',
  }
})

router
  .group(() => {
    router.post('/auth/register', [AuthController, 'register'])
    router.post('/auth/login', [AuthController, 'login'])
  })
  .prefix('/api')

// Private routes protected by access token authentication (student & admin)
router
  .group(() => {
    // Session & profile
    router.post('/auth/logout', [AuthController, 'logout'])
    router.get('/users/me', [UsersController, 'me'])

    // Catalog read & Open Library search
    router.get('/books', [BooksController, 'index'])
    router.get('/books/:id', [BooksController, 'show'])
    router.get('/external-books/search', [ExternalBooksController, 'search'])

    // Loans (student own history & request)
    router.get('/loans/me', [LoansController, 'history'])
    router.post('/loans', [LoansController, 'requestLoan'])

    // Admin-only routes verified against MySQL on every request
    router
      .group(() => {
        router.get('/users', [UsersController, 'index'])
        router.get('/users/:id', [UsersController, 'show'])

        router.post('/books', [BooksController, 'store'])
        router.put('/books/:id', [BooksController, 'update'])
        router.patch('/books/:id', [BooksController, 'update'])
        router.delete('/books/:id', [BooksController, 'destroy'])

        router.post('/external-books/import', [ExternalBooksController, 'import'])

        router.get('/loans', [LoansController, 'loans'])
        router.patch('/loans/:id/approve', [LoansController, 'approve'])
        router.patch('/loans/:id/reject', [LoansController, 'reject'])
        router.patch('/loans/:id/return', [LoansController, 'returnBook'])

        router.get('/dashboard', [LoansController, 'dashboard'])
      })
      .use(middleware.admin())
  })
  .prefix('/api')
  .use(middleware.auth())
