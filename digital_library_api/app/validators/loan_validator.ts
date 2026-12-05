import vine from '@vinejs/vine'

export const loanValidator = vine.compile(
  vine.object({
    bookId: vine.number().withoutDecimals().min(1),
  })
)
