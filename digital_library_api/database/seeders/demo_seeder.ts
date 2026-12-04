import { BaseSeeder } from '@adonisjs/lucid/seeders'
import User from '#models/user'

export default class extends BaseSeeder {
  static environment = ['development', 'test']

  async run() {
    await User.fetchOrCreateMany('email', [
      {
        fullName: 'Demo Administrator',
        email: 'admin@library.test',
        password: 'DemoAdmin123!',
        role: 'admin',
      },
      {
        fullName: 'Demo Student',
        email: 'student@library.test',
        password: 'DemoStudent123!',
        role: 'student',
      },
    ])
  }
}
