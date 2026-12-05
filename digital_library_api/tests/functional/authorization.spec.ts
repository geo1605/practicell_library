import { test } from '@japa/runner'
import { AccessToken } from '@adonisjs/auth/access_tokens'
import type { Secret } from '@adonisjs/core/helpers'
import AdminMiddleware from '#middleware/admin_middleware'
import User from '#models/user'

function makeUser(attrs: {
  id: number
  fullName: string
  email: string
  role: 'admin' | 'student'
}) {
  const user = new User()
  user.id = attrs.id
  user.fullName = attrs.fullName
  user.email = attrs.email
  user.password = 'hashed-secret-value'
  user.role = attrs.role
  return user
}

function makeAccessToken(id: number, tokenableId: number) {
  return new AccessToken({
    identifier: id,
    tokenableId,
    type: 'auth_token',
    name: 'test-token',
    hash: 'test-hash',
    abilities: ['*'],
    createdAt: new Date(),
    updatedAt: new Date(),
    lastUsedAt: null,
    expiresAt: null,
  })
}

test.group('API Authorization', (group) => {
  const originalVerify = User.accessTokens.verify
  const originalFind = User.find

  let dbRoles: Map<number, 'admin' | 'student'>
  let usersById: Map<number, User>
  let tokensByRawValue: Map<string, AccessToken>

  group.each.setup(() => {
    const adminUser = makeUser({
      id: 1,
      fullName: 'Demo Administrator',
      email: 'admin@library.test',
      role: 'admin',
    })
    const studentUser = makeUser({
      id: 2,
      fullName: 'Demo Student',
      email: 'student@library.test',
      role: 'student',
    })

    usersById = new Map<number, User>([
      [adminUser.id, adminUser],
      [studentUser.id, studentUser],
    ])
    dbRoles = new Map<number, 'admin' | 'student'>([
      [adminUser.id, 'admin'],
      [studentUser.id, 'student'],
    ])
    tokensByRawValue = new Map<string, AccessToken>([
      ['admin-valid-token', makeAccessToken(101, adminUser.id)],
      ['student-valid-token', makeAccessToken(102, studentUser.id)],
    ])

    User.accessTokens.verify = async (tokenValue: Secret<string>) => {
      return tokensByRawValue.get(tokenValue.release()) ?? null
    }
    User.find = (async (value: unknown) => {
      return usersById.get(Number(value)) ?? null
    }) as typeof User.find
    AdminMiddleware.setRoleLookup(async (userId: number) => dbRoles.get(userId) ?? null)
  })

  group.each.teardown(() => {
    User.accessTokens.verify = originalVerify
    User.find = originalFind
    AdminMiddleware.resetRoleLookup()
  })

  test('denies unauthenticated requests to private routes with 401', async ({ client }) => {
    const privateRequests = [
      client.post('/api/books').json({ title: 'Dune', author: 'Frank Herbert', copies: 3 }),
      client.get('/api/books'),
      client.get('/api/users/me'),
      client.get('/api/users'),
      client.post('/api/auth/logout'),
      client.post('/api/external-books/import').json({}),
      client.patch('/api/loans/1/approve'),
    ]

    for (const req of privateRequests) {
      const response = await req
      response.assertStatus(401)
    }
  })

  test('returns 403 when a student attempts POST /api/books', async ({ client }) => {
    const response = await client
      .post('/api/books')
      .header('Authorization', 'Bearer student-valid-token')
      .json({
        title: 'Clean Architecture',
        author: 'Robert C. Martin',
        copies: 3,
      })

    response.assertStatus(403)
    response.assertBodyContains({
      error: 'Se requieren permisos de administrador para realizar esta acción',
    })
  })

  test('returns 403 when a student attempts other admin-only endpoints', async ({ client }) => {
    const adminOnlyRequests = [
      client.put('/api/books/1').json({ copies: 5 }),
      client.patch('/api/books/1').json({ copies: 5 }),
      client.delete('/api/books/1'),
      client.get('/api/users'),
      client.post('/api/external-books/import').json({}),
      client.patch('/api/loans/1/approve'),
      client.patch('/api/loans/1/reject'),
      client.patch('/api/loans/1/return'),
    ]

    for (const req of adminOnlyRequests) {
      const response = await req.header('Authorization', 'Bearer student-valid-token')
      response.assertStatus(403)
    }
  })

  test('allows an authenticated student to view own profile at GET /api/users/me without password', async ({
    assert,
    client,
  }) => {
    const response = await client
      .get('/api/users/me')
      .header('Authorization', 'Bearer student-valid-token')

    response.assertStatus(200)
    response.assertBodyContains({
      data: {
        id: 2,
        fullName: 'Demo Student',
        email: 'student@library.test',
        role: 'student',
      },
    })
    assert.notProperty(response.body().data, 'password')
  })

  test('returns 403 on POST /api/books when an admin is demoted to student in MySQL', async ({
    client,
  }) => {
    dbRoles.set(1, 'student')

    const response = await client
      .post('/api/books')
      .header('Authorization', 'Bearer admin-valid-token')
      .json({
        title: 'Domain-Driven Design',
        author: 'Eric Evans',
        copies: 2,
      })

    response.assertStatus(403)
  })

  test('allows an active admin through authorization on POST /api/books', async ({
    assert,
    client,
  }) => {
    const response = await client
      .post('/api/books')
      .header('Authorization', 'Bearer admin-valid-token')
      .json({})

    // Passing auth + admin middleware reaches BooksController.store validation (422, not 401/403).
    assert.notEqual(response.status(), 401)
    assert.notEqual(response.status(), 403)
    response.assertStatus(422)
  })

  test('returns 403 when an admin attempts to request a loan at POST /api/loans', async ({
    client,
  }) => {
    const response = await client
      .post('/api/loans')
      .header('Authorization', 'Bearer admin-valid-token')
      .json({ bookId: 1 })

    response.assertStatus(403)
    response.assertBodyContains({
      error: 'Solo los estudiantes pueden solicitar préstamos',
    })
  })
})
