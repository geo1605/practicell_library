import type { HttpContext } from '@adonisjs/core/http'
import User from '#models/user'
import { loginValidator, registerValidator } from '#validators/auth_validator'

export default class AuthController {
  async register({ request, response }: HttpContext) {
    const payload = await request.validateUsing(registerValidator)
    const existing = await User.findBy('email', payload.email)
    if (existing) {
      return response.conflict({ error: 'Ya existe una cuenta registrada con ese correo' })
    }

    try {
      const user = await User.create({
        fullName: payload.fullName,
        email: payload.email,
        password: payload.password,
        role: 'student',
      })
      const token = await User.accessTokens.create(user)

      return response.created({
        data: {
          user,
          token: {
            type: 'bearer',
            value: token.value!.release(),
          },
        },
      })
    } catch (error) {
      // Protect concurrent registrations against unique email collisions.
      if (error && typeof error === 'object' && 'code' in error && error.code === 'ER_DUP_ENTRY') {
        return response.conflict({ error: 'Ya existe una cuenta registrada con ese correo' })
      }
      throw error
    }
  }

  async login({ request, response }: HttpContext) {
    const payload = await request.validateUsing(loginValidator)

    try {
      const user = await User.verifyCredentials(payload.email, payload.password)
      const token = await User.accessTokens.create(user)

      return response.ok({
        data: {
          user,
          token: {
            type: 'bearer',
            value: token.value!.release(),
          },
        },
      })
    } catch {
      return response.unauthorized({ error: 'Correo o contraseña incorrectos' })
    }
  }

  async logout({ auth, response }: HttpContext) {
    const user = auth.getUserOrFail()
    if (user.currentAccessToken) {
      await User.accessTokens.delete(user, user.currentAccessToken.identifier)
    }

    return response.ok({ message: 'Sesión cerrada correctamente' })
  }
}
