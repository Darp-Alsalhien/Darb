/**
 * Work the user has not saved yet. A reload throws it away, so a reload after a new release waits
 * while any of it is on the page. Two sources:
 * - pages that keep unsaved marks in their own state report the count with setUnsavedCount;
 * - typed form fields are tracked by trackUnsavedInput until they leave the page.
 */

const unsavedCounts = new Map<string, number>()
const typedFields = new Set<HTMLElement>()

const FORM_FIELD = 'input:not([type=hidden]):not([type=button]):not([type=submit]):not([type=reset]), textarea, select'

export function setUnsavedCount(source: string, count: number): void {
  if (count > 0) unsavedCounts.set(source, count)
  else unsavedCounts.delete(source)
}

export function hasUnsavedChanges(): boolean {
  if (unsavedCounts.size > 0) return true
  for (const field of typedFields) {
    if (field.isConnected) return true
  }
  return false
}

function remember(target: EventTarget | null): void {
  if (target instanceof HTMLElement && target.matches(FORM_FIELD)) typedFields.add(target)
}

/**
 * A field counts as unsaved until it is removed from the page. A submitted form is not cleared:
 * a submit can still fail validation, and keeping the flag is the safe side.
 */
export function trackUnsavedInput(): void {
  document.addEventListener('input', (event) => remember(event.target), true)
  document.addEventListener('change', (event) => remember(event.target), true)
}
