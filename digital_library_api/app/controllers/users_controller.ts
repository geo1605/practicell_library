import type { HttpContext } from '@adonisjs/core/http'
import User from '#models/user'

export default class UsersController {
  async me({ auth, response }: HttpContext) {
    const authenticatedUser = auth.getUserOrFail()
    const user = await User.find(authenticatedUser.id)
    if (!user) {
      return response.unauthorized({ error: 'Usuario no encontrado o sesión inválida' })
    }

    return response.ok({ data: user })
  }

  async index({ response }: HttpContext) {
    const users = await User.query().orderBy('id', 'asc')
    return response.ok({ data: users })
  }

  async show({ params, response }: HttpContext) {
    const user = await User.find(params.id)
    if (!user) {
      return response.notFound({ error: 'Usuario no encontrado' })
    }

    return response.ok({ data: user })
  }
}
