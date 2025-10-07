import DOMPurify from 'dompurify'

/**
 * Sanitize HTML content for safe rendering
 */
export function sanitizeHtml(html: string): string {
  return DOMPurify.sanitize(html, {
    ALLOWED_TAGS: [
      'p',
      'br',
      'strong',
      'em',
      'b',
      'i',
      'u',
      'h1',
      'h2',
      'h3',
      'h4',
      'h5',
      'h6',
      'ul',
      'ol',
      'li',
      'blockquote',
      'code',
      'pre',
      'a',
      'span',
      'div',
    ],
    ALLOWED_ATTR: ['href', 'target', 'rel', 'class', 'id'],
    ALLOW_DATA_ATTR: false,
    FORBID_TAGS: ['script', 'style', 'iframe', 'object', 'embed', 'form', 'input', 'button'],
    FORBID_ATTR: ['onclick', 'onload', 'onerror', 'onmouseover', 'onfocus', 'onblur'],
  })
}

/**
 * Sanitize and add target="_blank" to external links
 */
export function sanitizeHtmlWithLinks(html: string): string {
  const sanitized = sanitizeHtml(html)

  // Add target="_blank" and rel="noopener noreferrer" to external links
  return sanitized.replace(
    /<a\s+([^>]*?)href="([^"]*?)"([^>]*?)>/gi,
    (match, before, href, after) => {
      // Check if it's an external link
      if (href.startsWith('http') && !href.includes(window.location.hostname)) {
        return `<a ${before}href="${href}"${after} target="_blank" rel="noopener noreferrer">`
      }
      return match
    }
  )
}
