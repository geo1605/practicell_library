import vine from '@vinejs/vine'

export const createLoanValidator = vine.compile(
  vine.object({
    bookId: vine.number().withoutDecimals().positive(),
  })
)
