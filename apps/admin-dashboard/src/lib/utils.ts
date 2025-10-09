import { type ClassValue, clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatDate(date: string | Date): string {
  return new Intl.DateTimeFormat('en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  }).format(new Date(date))
}

export function formatRelativeTime(date: string | Date): string {
  const now = new Date()
  const target = new Date(date)
  const diffInSeconds = Math.floor((now.getTime() - target.getTime()) / 1000)

  if (diffInSeconds < 60) return 'Just now'
  if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}m ago`
  if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}h ago`
  if (diffInSeconds < 2592000) return `${Math.floor(diffInSeconds / 86400)}d ago`

  return formatDate(date)
}

export function copyToClipboard(text: string): Promise<void> {
  if (navigator.clipboard) {
    return navigator.clipboard.writeText(text)
  } else {
    // Fallback for older browsers
    const textArea = document.createElement('textarea')
    textArea.value = text
    document.body.appendChild(textArea)
    textArea.select()
    document.execCommand('copy')
    document.body.removeChild(textArea)
    return Promise.resolve()
  }
}

export function generateWidgetCode(tenantSlug: string, publicKey: string, mode: 'modal' | 'inline' = 'modal'): string {
  if (mode === 'modal') {
    return `<!-- Modal Widget -->
<script src="https://morethanfaqs.com/widget/v1/widget.js"></script>
<script>
  NotSoFAQWidget.init({
    tenantSlug: '${tenantSlug}',
    pubKey: '${publicKey}',
    mode: 'modal',
    buttonText: 'Ask AI',
    position: 'bottom-right'
  });
</script>`
  } else {
    return `<!-- Inline Widget -->
<div id="notsofaq-widget"></div>
<script src="https://morethanfaqs.com/widget/v1/widget.js"></script>
<script>
  NotSoFAQWidget.init({
    tenantSlug: '${tenantSlug}',
    pubKey: '${publicKey}',
    mode: 'inline',
    containerId: 'notsofaq-widget'
  });
</script>`
  }
}

export function validateSlug(slug: string): { valid: boolean; message?: string } {
  if (!slug) {
    return { valid: false, message: 'Slug is required' }
  }

  if (slug.length < 3) {
    return { valid: false, message: 'Slug must be at least 3 characters' }
  }

  if (slug.length > 30) {
    return { valid: false, message: 'Slug must be less than 30 characters' }
  }

  if (!/^[a-z0-9-]+$/.test(slug)) {
    return { valid: false, message: 'Slug can only contain lowercase letters, numbers, and hyphens' }
  }

  if (slug.startsWith('-') || slug.endsWith('-')) {
    return { valid: false, message: 'Slug cannot start or end with a hyphen' }
  }

  const reserved = ['www', 'api', 'app', 'platform', 'dashboard', 'admin', 'support', 'help', 'blog', 'docs']
  if (reserved.includes(slug)) {
    return { valid: false, message: 'This slug is reserved' }
  }

  return { valid: true }
}
