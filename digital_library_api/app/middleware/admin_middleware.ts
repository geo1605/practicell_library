import type { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'
import db from '@adonisjs/lucid/services/db'

export type RoleLookup = (userId: number) => Promise<string | null>

export async function lookupUserRoleFromDatabase(userId: number): Promise<string | null> {
  const row = await db.from('users').select('role').where('id', userId).first()
  return typeof row?.role === 'string' ? row.role : null
}

/**
 * Verifies on every admin request that the authenticated user's current role
 * stored in MySQL is still `admin` (never trusting cached or client claims).
 */
export default class AdminMiddleware {
  private static roleLookup: RoleLookup = lookupUserRoleFromDatabase

  static setRoleLookup(lookup: RoleLookup) {
    AdminMiddleware.roleLookup = lookup
  }

  static resetRoleLookup() {
    AdminMiddleware.roleLookup = lookupUserRoleFromDatabase
  }

  async handle(ctx: HttpContext, next: NextFn) {
    const user = ctx.auth.user
    if (!user) {
      return ctx.response.unauthorized({
        error: 'Debes iniciar sesión para acceder a este recurso',
      })
    }

    const dbRole = await AdminMiddleware.roleLookup(user.id)
    if (!dbRole) {
      return ctx.response.unauthorized({
        error: 'Usuario no encontrado o sesión inválida',
      })
    }

    user.role = dbRole === 'admin' ? 'admin' : 'student'

    if (dbRole !== 'admin') {
      return ctx.response.forbidden({
        error: 'Se requieren permisos de administrador para realizar esta acción',
      })
    }

    return next()
  }
}
