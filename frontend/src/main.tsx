// First import on purpose: the new-release reload listener must exist before the language file loads.
import './lib/preload-recovery.ts'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { i18nReady } from './i18n/index.ts'
// Self-hosted Latin faces (OFL, @fontsource, no external requests). Only the latin and latin-ext subsets,
// and only the weights the app uses. Cormorant italic is left out: nothing in the app is italic.
// Imported here, not with @import in index.css: Vite bundles these into the one stylesheet, so they add
// no chain of extra render-blocking requests.
import '@fontsource/cormorant/latin-400.css'
import '@fontsource/cormorant/latin-500.css'
import '@fontsource/cormorant/latin-600.css'
import '@fontsource/cormorant/latin-700.css'
import '@fontsource/cormorant/latin-ext-400.css'
import '@fontsource/cormorant/latin-ext-500.css'
import '@fontsource/cormorant/latin-ext-600.css'
import '@fontsource/cormorant/latin-ext-700.css'
import '@fontsource/source-sans-3/latin-400.css'
import '@fontsource/source-sans-3/latin-500.css'
import '@fontsource/source-sans-3/latin-600.css'
import '@fontsource/source-sans-3/latin-700.css'
import '@fontsource/source-sans-3/latin-ext-400.css'
import '@fontsource/source-sans-3/latin-ext-500.css'
import '@fontsource/source-sans-3/latin-ext-600.css'
import '@fontsource/source-sans-3/latin-ext-700.css'
import './index.css'
import App from './App.tsx'

function render() {
  createRoot(document.getElementById('root')!).render(
    <StrictMode>
      <App />
    </StrictMode>,
  )
}

// Render even if the language file failed to load: a page with keys beats a blank one.
void i18nReady.then(render, render)
