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

router.get('/', async () => {
  return {
    hello: 'world',
  }
})

router.post('/api/auth/register', [AuthController, 'register'])
router.post('/api/auth/login', [AuthController, 'login'])
router.post('/api/auth/logout', [AuthController, 'logout']).use(middleware.auth())

router.get('/api/external-books/search', [ExternalBooksController, 'search'])
router.post('/api/external-books/import', [ExternalBooksController, 'import'])
