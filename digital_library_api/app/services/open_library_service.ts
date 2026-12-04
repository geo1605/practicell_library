export interface OpenLibraryBook {
  externalKey: string
  title: string
  author: string
  firstPublishYear: number | null
  coverUrl: string | null
}

interface SearchResponse {
  docs?: Array<{
    key?: string
    title?: string
    author_name?: string[]
    first_publish_year?: number
    cover_i?: number
  }>
}

type Fetcher = typeof fetch

export default class OpenLibraryService {
  private static readonly cache = new Map<string, { expiresAt: number; books: OpenLibraryBook[] }>()
  private static nextRequestAt = 0

  constructor(
    private readonly fetcher: Fetcher = fetch,
    private readonly timeoutMs = 5000,
    private readonly spacingMs = 1000,
    private readonly cacheTtlMs = 60_000
  ) {}

  async search(query: string): Promise<OpenLibraryBook[]> {
    const normalized = query.trim()
    const cacheKey = normalized.toLowerCase()
    const now = Date.now()
    for (const [key, value] of OpenLibraryService.cache) {
      if (value.expiresAt <= now) OpenLibraryService.cache.delete(key)
    }
    const cached = OpenLibraryService.cache.get(cacheKey)
    if (cached && cached.expiresAt > Date.now()) return cached.books

    const requestAt = Math.max(Date.now(), OpenLibraryService.nextRequestAt)
    OpenLibraryService.nextRequestAt = requestAt + this.spacingMs
    const waitMs = requestAt - Date.now()
    if (waitMs > 0) await new Promise((resolve) => setTimeout(resolve, waitMs))

    const url = new URL('https://openlibrary.org/search.json')
    url.searchParams.set('q', normalized)
    url.searchParams.set('limit', '20')
    const signal = AbortSignal.timeout(this.timeoutMs)
    const response = await this.fetcher(url, { signal, headers: { Accept: 'application/json' } })
    if (!response.ok) throw new Error(`Open Library returned HTTP ${response.status}`)

    const payload = (await response.json()) as SearchResponse
    const books = (payload.docs ?? []).flatMap((doc): OpenLibraryBook[] => {
      if (!doc.key || !doc.title) return []
      return [{
        externalKey: doc.key,
        title: doc.title,
        author: doc.author_name?.[0] ?? 'Autor desconocido',
        firstPublishYear: doc.first_publish_year ?? null,
        coverUrl: doc.cover_i !== undefined ? `https://covers.openlibrary.org/b/id/${doc.cover_i}-M.jpg` : null,
      }]
    })
    OpenLibraryService.cache.set(cacheKey, {
      books,
      expiresAt: Date.now() + this.cacheTtlMs,
    })
    return books
  }

  static clearCache() {
    this.cache.clear()
    this.nextRequestAt = 0
  }
}
