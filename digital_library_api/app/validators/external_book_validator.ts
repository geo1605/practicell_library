import vine from '@vinejs/vine'

export const externalBookSearchValidator = vine.compile(
  vine.object({ q: vine.string().trim().minLength(2).maxLength(100) })
)

export const externalBookImportValidator = vine.compile(
  vine.object({
    externalKey: vine.string().trim().minLength(1).maxLength(255),
    title: vine.string().trim().minLength(1).maxLength(255),
    author: vine.string().trim().minLength(1).maxLength(255),
    copies: vine.number().withoutDecimals().min(0),
    coverUrl: vine.string().trim().url().maxLength(500).optional().nullable(),
  })
)
