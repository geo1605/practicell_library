/*
|--------------------------------------------------------------------------
| Routes file
|--------------------------------------------------------------------------
|
| The routes file is used for defining the HTTP routes.
|
*/

import router from '@adonisjs/core/services/router'
const ExternalBooksController = () => import('#controllers/external_books_controller')

router.get('/', async () => {
  return {
    hello: 'world',
  }
})

router.get('/api/external-books/search', [ExternalBooksController, 'search'])
router.post('/api/external-books/import', [ExternalBooksController, 'import'])
