/*
|--------------------------------------------------------------------------
| Routes file
|--------------------------------------------------------------------------
|
| The routes file is used for defining the HTTP routes.
|
*/

import router from '@adonisjs/core/services/router'
import { middleware } from '#start/kernel'

const AuthController = () => import('#controllers/auth_controller')
const ExternalBooksController = () => import('#controllers/external_books_controller')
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

// Private routes protected by access token authentication
router
  .group(() => {
    router.post('/auth/logout', [AuthController, 'logout'])
    router.get('/users/me', [UsersController, 'me'])
    router.get('/external-books/search', [ExternalBooksController, 'search'])

    // Admin-only routes verified against MySQL on every request
    router
      .group(() => {
        router.get('/users', [UsersController, 'index'])
        router.get('/users/:id', [UsersController, 'show'])
        router.post('/external-books/import', [ExternalBooksController, 'import'])
      })
      .use(middleware.admin())
  })
  .prefix('/api')
  .use(middleware.auth())
