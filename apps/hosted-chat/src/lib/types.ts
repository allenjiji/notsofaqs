import { z } from 'zod'

export interface QueryRequest {
  tenant_id: string
  question: string
}

export interface Citation {
  n: number
  source: string
  title?: string
  snippet?: string
  /** Raw similarity score from the vector store, not a calibrated probability. */
  score?: number
  /** True when the answer referenced this source with an [n] marker. */
  cited?: boolean
}

export interface QueryResponse {
  answer_html: string
  citations: Citation[]
  confidence: number
  /** False when the pipeline could not ground an answer in the documents. */
  grounded?: boolean
}

// Zod schema for runtime validation
export const QueryResponseSchema = z.object({
  answer_html: z.string(),
  citations: z.array(
    z.object({
      n: z.number(),
      source: z.string(),
      title: z.string().optional(),
      snippet: z.string().optional(),
    })
  ),
  confidence: z.number(),
})

export type QueryResponseValidated = z.infer<typeof QueryResponseSchema>

export interface RuntimeConfig {
  apiBase: string
  tenant: string
  pubKey: string
  mock: boolean
}

export interface ThemeConfig {
  primary?: string
  secondary?: string
  bg?: string
  text?: string
}

export interface WidgetConfig {
  bubble_text: string
  position: string
  primary_color?: string
  secondary_color?: string
  logo_url?: string
  theme?: ThemeConfig
}

// Zod schema for widget configuration validation
export const WidgetConfigSchema = z.object({
  bubble_text: z.string(),
  position: z.string(),
  primary_color: z.string().optional(),
  secondary_color: z.string().nullable().optional(),
  logo_url: z.string().nullable().optional(),
  theme: z
    .object({
      primary: z.string().optional(),
      secondary: z.string().optional(),
      bg: z.string().optional(),
      text: z.string().optional(),
    })
    .optional(),
})
