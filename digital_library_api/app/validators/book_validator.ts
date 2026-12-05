import vine from '@vinejs/vine'

export const bookSearchValidator = vine.compile(
  vine.object({
    q: vine.string().trim().maxLength(100).optional(),
  })
)

export const createBookValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(1).maxLength(255),
    author: vine.string().trim().minLength(1).maxLength(255),
    copies: vine.number().withoutDecimals().min(0),
    coverUrl: vine.string().trim().url().maxLength(500).optional().nullable(),
    externalKey: vine.string().trim().minLength(1).maxLength(255).optional().nullable(),
  })
)

export const updateBookValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(1).maxLength(255).optional(),
    author: vine.string().trim().minLength(1).maxLength(255).optional(),
    copies: vine.number().withoutDecimals().min(0).optional(),
    coverUrl: vine.string().trim().url().maxLength(500).optional().nullable(),
  })
)
