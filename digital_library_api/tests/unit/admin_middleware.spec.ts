import { test } from '@japa/runner'
import type { HttpContext } from '@adonisjs/core/http'
import AdminMiddleware from '#middleware/admin_middleware'

interface MockResponse {
  status: number | null
  body: unknown
  unauthorized: (payload: unknown) => MockResponse
  forbidden: (payload: unknown) => MockResponse
}

function createMockContext(user?: { id: number; role: 'admin' | 'student' }) {
  const response: MockResponse = {
    status: null,
    body: null,
    unauthorized(payload: unknown) {
      this.status = 401
      this.body = payload
      return this
    },
    forbidden(payload: unknown) {
      this.status = 403
      this.body = payload
      return this
    },
  }

  return {
    ctx: {
      auth: { user },
      response,
    } as unknown as HttpContext,
    response,
  }
}

test.group('AdminMiddleware', (group) => {
  group.each.teardown(() => {
    AdminMiddleware.resetRoleLookup()
  })

  test('returns 401 when request has no authenticated user', async ({ assert }) => {
    const middleware = new AdminMiddleware()
    const { ctx, response } = createMockContext(undefined)
    let calledNext = false

    await middleware.handle(ctx, async () => {
      calledNext = true
    })

    assert.isFalse(calledNext)
    assert.equal(response.status, 401)
  })

  test('returns 403 when database role is student', async ({ assert }) => {
    AdminMiddleware.setRoleLookup(async () => 'student')
    const middleware = new AdminMiddleware()
    const { ctx, response } = createMockContext({ id: 2, role: 'student' })
    let calledNext = false

    await middleware.handle(ctx, async () => {
      calledNext = true
    })

    assert.isFalse(calledNext)
    assert.equal(response.status, 403)
  })

  test('queries database role on every request and rejects demoted admins', async ({ assert }) => {
    let lookupCalls = 0
    AdminMiddleware.setRoleLookup(async () => {
      lookupCalls++
      return 'student'
    })

    const middleware = new AdminMiddleware()
    const user: { id: number; role: 'admin' | 'student' } = { id: 1, role: 'admin' }
    const { ctx, response } = createMockContext(user)
    let calledNext = false

    await middleware.handle(ctx, async () => {
      calledNext = true
    })

    assert.equal(lookupCalls, 1)
    assert.isFalse(calledNext)
    assert.equal(response.status, 403)
    assert.equal(user.role, 'student')
  })

  test('calls next when database role is admin', async ({ assert }) => {
    AdminMiddleware.setRoleLookup(async () => 'admin')
    const middleware = new AdminMiddleware()
    const { ctx, response } = createMockContext({ id: 1, role: 'admin' })
    let calledNext = false

    await middleware.handle(ctx, async () => {
      calledNext = true
    })

    assert.isTrue(calledNext)
    assert.isNull(response.status)
  })
})
