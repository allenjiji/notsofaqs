import type { ThemeConfig } from './types'

const THEME_STORAGE_KEY = 'nfq.theme'

/**
 * Default theme configuration
 */
const DEFAULT_THEME: ThemeConfig = {
  primary: '#4f46e5',
  secondary: '#06b6d4',
  bg: '#ffffff',
  text: '#1f2937',
}

/**
 * Apply theme configuration to CSS variables
 */
export function applyTheme(theme: ThemeConfig = {}): void {
  const mergedTheme = { ...DEFAULT_THEME, ...theme }

  const root = document.documentElement

  root.style.setProperty('--nfq-primary', mergedTheme.primary)
  root.style.setProperty('--nfq-secondary', mergedTheme.secondary)
  root.style.setProperty('--nfq-bg', mergedTheme.bg)
  root.style.setProperty('--nfq-text', mergedTheme.text)

  // Persist to localStorage
  localStorage.setItem(THEME_STORAGE_KEY, JSON.stringify(mergedTheme))
}

/**
 * Load theme from localStorage
 */
export function loadTheme(): ThemeConfig {
  try {
    const stored = localStorage.getItem(THEME_STORAGE_KEY)
    if (stored) {
      return JSON.parse(stored)
    }
  } catch (error) {
    console.warn('Failed to load theme from localStorage:', error)
  }

  return DEFAULT_THEME
}

/**
 * Initialize theme on app startup
 */
export function initializeTheme(): void {
  const theme = loadTheme()
  applyTheme(theme)
}

/**
 * Get available theme presets
 */
export function getThemePresets(): Record<string, ThemeConfig> {
  return {
    default: {
      primary: '#4f46e5',
      secondary: '#06b6d4',
      bg: '#ffffff',
      text: '#1f2937',
    },
    dark: {
      primary: '#6366f1',
      secondary: '#06b6d4',
      bg: '#111827',
      text: '#f9fafb',
    },
    green: {
      primary: '#059669',
      secondary: '#10b981',
      bg: '#f0fdf4',
      text: '#064e3b',
    },
    purple: {
      primary: '#7c3aed',
      secondary: '#a855f7',
      bg: '#faf5ff',
      text: '#581c87',
    },
  }
}
