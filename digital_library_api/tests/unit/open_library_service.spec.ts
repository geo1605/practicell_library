import { test } from '@japa/runner'
import OpenLibraryService from '#services/open_library_service'

test.group('OpenLibraryService', (group) => {
  group.each.setup(() => OpenLibraryService.clearCache())

  test('maps Open Library results to books', async ({ assert }) => {
    const service = new OpenLibraryService(async () => new Response(JSON.stringify({
      docs: [{ key: '/works/OL1W', title: 'Dune', author_name: ['Frank Herbert'], first_publish_year: 1965, cover_i: 42 }],
    }), { status: 200 }), 500, 0)

    assert.deepEqual(await service.search('dune'), [{
      externalKey: '/works/OL1W', title: 'Dune', author: 'Frank Herbert',
      firstPublishYear: 1965, coverUrl: 'https://covers.openlibrary.org/b/id/42-M.jpg',
    }])
  })

  test('caches repeated searches', async ({ assert }) => {
    let calls = 0
    const service = new OpenLibraryService(async () => {
      calls++
      return new Response(JSON.stringify({ docs: [] }), { status: 200 })
    }, 500, 0)

    await service.search('cache me')
    await service.search(' CACHE ME ')
    assert.equal(calls, 1)
  })

  test('fails when Open Library returns an error', async ({ assert }) => {
    const service = new OpenLibraryService(async () => new Response('', { status: 503 }), 500, 0)
    await assert.rejects(() => service.search('unavailable'), 'Open Library returned HTTP 503')
  })

  test('passes a timeout signal to the request', async ({ assert }) => {
    let hasSignal = false
    const service = new OpenLibraryService(async (_input, init) => {
      hasSignal = init?.signal instanceof AbortSignal
      return new Response(JSON.stringify({ docs: [] }), { status: 200 })
    }, 100, 0)
    await service.search('timeout')
    assert.isTrue(hasSignal)
  })
})
