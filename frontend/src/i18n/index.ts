import i18n from 'i18next'
import { initReactI18next } from 'react-i18next'
import { reloadForNewRelease } from '../lib/preload-recovery.ts'

export const LOCALE_STORAGE_KEY = 'darb-locale'
export const DEFAULT_LOCALE = 'en'
export const SUPPORTED_LOCALES = ['en', 'ar', 'de'] as const
export type Locale = (typeof SUPPORTED_LOCALES)[number]

export const RTL_LOCALES: ReadonlySet<Locale> = new Set(['ar'])

/** Maps API role enum names (e.g. STUDENT, MOSQUE_ADMIN) to auth:roles.* keys. */
const API_ROLE_TO_I18N_KEY: Record<string, string> = {
  STUDENT: 'student',
  TEACHER: 'teacher',
  PARENT: 'parent',
  MOSQUE_ADMIN: 'mosque_admin',
  SUPER_ADMIN: 'super_admin',
}

type Bundle = typeof import('./bundles/en.ts')

/** One chunk per language, so only the one in use is downloaded. */
const BUNDLES: Record<Locale, () => Promise<Bundle>> = {
  en: () => import('./bundles/en.ts'),
  ar: () => import('./bundles/ar.ts') as Promise<Bundle>,
  de: () => import('./bundles/de.ts') as Promise<Bundle>,
}

function readStoredLocale(): string | null {
  if (typeof window === 'undefined') {
    return null
  }
  return localStorage.getItem(LOCALE_STORAGE_KEY)
}

function normalizeLocale(value: string | null | undefined): Locale {
  if (value && SUPPORTED_LOCALES.includes(value as Locale)) {
    return value as Locale
  }
  return DEFAULT_LOCALE
}

export function isRtlLocale(locale?: string): boolean {
  return RTL_LOCALES.has(normalizeLocale(locale ?? i18n.language))
}

/** i18n key under auth namespace for a role returned by the API (uppercase enum name). */
export function roleI18nKey(apiRole: string): string {
  const normalized = apiRole.trim().toUpperCase()
  const slug = API_ROLE_TO_I18N_KEY[normalized] ?? apiRole.trim().toLowerCase()
  return `roles.${slug}`
}

export function translateRole(
  apiRole: string,
  options?: { lng?: string },
): string {
  return i18n.t(roleI18nKey(apiRole), { ns: 'auth', ...options })
}

function applyDocumentLocale(locale: Locale): void {
  document.documentElement.lang = locale
  document.documentElement.dir = isRtlLocale(locale) ? 'rtl' : 'ltr'
}

async function loadLocale(locale: Locale): Promise<void> {
  if (i18n.hasResourceBundle(locale, 'common')) return
  const { default: namespaces } = await BUNDLES[locale]()
  for (const [namespace, strings] of Object.entries(namespaces)) {
    i18n.addResourceBundle(locale, namespace, strings)
  }
}

let requestedLocale: Locale

/** Switches once the language has arrived, so no raw keys or half-turned page are shown. */
export function persistLocale(locale: Locale): void {
  requestedLocale = locale
  if (typeof window !== 'undefined') {
    localStorage.setItem(LOCALE_STORAGE_KEY, locale)
  }
  void loadLocale(locale).then(
    async () => {
      // A later choice wins, however the downloads finish.
      if (requestedLocale !== locale) return
      await i18n.changeLanguage(locale)
      applyDocumentLocale(locale)
    },
    // The download failed (offline, or a new release replaced the file): reload once, guarded (see lib/preload-recovery).
    () => {
      reloadForNewRelease();
    },
  )
}

/** The address names the language first ("/ar/login"); otherwise the last one chosen. */
function startingLocale(): Locale {
  const fromPath = window.location.pathname.split('/')[1]
  return normalizeLocale(
    SUPPORTED_LOCALES.includes(fromPath as Locale) ? fromPath : readStoredLocale(),
  )
}

const initialLocale = startingLocale()
requestedLocale = initialLocale

void i18n.use(initReactI18next).init({
  resources: {},
  partialBundledLanguages: true,
  lng: initialLocale,
  fallbackLng: DEFAULT_LOCALE,
  supportedLngs: [...SUPPORTED_LOCALES],
  ns: ['common', 'auth', 'app', 'journey', 'family', 'staff'],
  defaultNS: 'common',
  interpolation: { escapeValue: false },
})

applyDocumentLocale(initialLocale)

/** Resolves when the first language is loaded; render after it. */
export const i18nReady: Promise<void> = loadLocale(initialLocale)

export default i18n
