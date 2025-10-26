import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { QueryResponse, RuntimeConfig } from '@/lib/types'
import { createApiService } from '@/services/api'

export interface ChatMessage {
  id: number
  role: 'user' | 'assistant'
  content: string
  created_at: string
  citations?: any
}

export interface Conversation {
  conversation_id: number
  session_id: string
  messages: ChatMessage[]
  created_at: string
  updated_at: string
}

export const useChatStore = defineStore('chat', () => {
  // State
  const question = ref('')
  const messages = ref<ChatMessage[]>([])
  const conversationId = ref<number | null>(null)
  const sessionId = ref<string>('')
  const loading = ref(false)
  const error = ref<string | null>(null)

  // Getters
  const hasMessages = computed(() => messages.value.length > 0)
  const lastMessage = computed(() => messages.value[messages.value.length - 1] || null)

  // Actions
  function initializeSession() {
    if (!sessionId.value) {
      sessionId.value = `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
    }
  }

  async function loadConversation(runtime: RuntimeConfig) {
    if (!sessionId.value) return

    try {
      const apiService = createApiService(runtime)
      const conversation = await apiService.chat.getConversation(sessionId.value)

      if (conversation) {
        conversationId.value = conversation.conversation_id
        messages.value = conversation.messages
      }
    } catch (err) {
    }
  }

  async function askQuestion(runtime: RuntimeConfig, questionText?: string) {
    const questionToAsk = questionText || question.value
    
    if (!questionToAsk.trim()) {
      error.value = 'Please enter a question'
      return
    }

    loading.value = true
    error.value = null

    try {
      const apiService = createApiService(runtime)
      const response = await apiService.chat.query(questionToAsk, runtime.tenant, sessionId.value)

      // Update conversation ID if this is a new conversation
      if (response.conversation_id) {
        conversationId.value = response.conversation_id
      }

      // Add user message
      messages.value.push({
        id: response.user_message_id,
        role: 'user',
        content: questionToAsk,
        created_at: new Date().toISOString()
      })

      // Add assistant response
      messages.value.push({
        id: response.message_id,
        role: 'assistant',
        content: response.answer || 'No response generated',
        created_at: new Date().toISOString(),
        citations: response.sources
      })

      // Clear the question after successful submission
      question.value = ''
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'An error occurred'
      console.error('Chat error:', err)
    } finally {
      loading.value = false
    }
  }

  function setQuestion(newQuestion: string) {
    question.value = newQuestion
  }

  function clearError() {
    error.value = null
  }

  function clearMessages() {
    messages.value = []
    conversationId.value = null
  }

  function prefillFromURL(initialQuestion: string) {
    if (initialQuestion.trim()) {
      question.value = initialQuestion
    }
  }

  return {
    // State
    question,
    messages,
    conversationId,
    sessionId,
    loading,
    error,

    // Getters
    hasMessages,
    lastMessage,

    // Actions
    initializeSession,
    loadConversation,
    askQuestion,
    setQuestion,
    clearError,
    clearMessages,
    prefillFromURL,
  }
})
