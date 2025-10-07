import type { QueryRequest, QueryResponse, RuntimeConfig } from './types'
import { QueryResponseSchema } from './types'

/**
 * Mock response for development
 */
const MOCK_RESPONSE: QueryResponse = {
  answer_html: `
    <p>This is a <strong>mock response</strong> for development purposes.</p>
    <p>You can integrate our widget by following these steps:</p>
    <ol>
      <li>Sign up for an account</li>
      <li>Get your API key</li>
      <li>Add the widget script to your site</li>
      <li>Configure your knowledge base</li>
    </ol>
    <p>For more details, visit our <a href="https://example.com/docs">documentation</a>.</p>
  `,
  citations: [
    { n: 1, source: 'https://example.com/docs', title: 'Getting Started Guide' },
    { n: 2, source: 'https://example.com/api', title: 'API Reference' },
  ],
  confidence: 0.95,
}

/**
 * Make API request to chat endpoint (legacy function for backward compatibility)
 * @deprecated Use the new ApiService from services/api.ts instead
 */
export async function ask({
  tenantId,
  question,
  apiBase,
  pubKey,
  mock = false,
}: {
  tenantId: string
  question: string
  apiBase: string
  pubKey: string
  mock?: boolean
}): Promise<QueryResponse> {
  // Return mock response if in mock mode
  if (mock) {
    // Simulate network delay
    await new Promise(resolve => setTimeout(resolve, 1000 + Math.random() * 2000))
    return MOCK_RESPONSE
  }

  const requestBody: QueryRequest = {
    tenant_id: tenantId,
    question: question.trim(),
  }

  try {
    const response = await fetch(`${apiBase}/chat/query`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-NONFAQS-PUBKEY': pubKey,
      },
      body: JSON.stringify(requestBody),
    })

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}: ${response.statusText}`)
    }

    const data = await response.json()

    // Validate response with Zod
    const validatedData = QueryResponseSchema.parse(data)

    return validatedData
  } catch (error) {
    if (error instanceof Error) {
      throw new Error(`API request failed: ${error.message}`)
    }
    throw new Error('API request failed: Unknown error')
  }
}

/**
 * Test API connectivity (legacy function for backward compatibility)
 * @deprecated Use the new ApiService from services/api.ts instead
 */
export async function testConnection(config: RuntimeConfig): Promise<boolean> {
  try {
    await ask({
      tenantId: config.tenant,
      question: 'test',
      apiBase: config.apiBase,
      pubKey: config.pubKey,
      mock: config.mock,
    })
    return true
  } catch {
    return false
  }
}
