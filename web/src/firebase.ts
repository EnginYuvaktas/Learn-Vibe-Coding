import { initializeApp } from 'firebase/app'
import { initializeAppCheck, ReCaptchaEnterpriseProvider } from 'firebase/app-check'
import { getFirestore } from 'firebase/firestore'
import config from '../../firebase-config.json'

export const app = initializeApp(config)

// App Check, yapay zekâ isteklerinin bu sayfadan geldiğini doğrular.
initializeAppCheck(app, {
  provider: new ReCaptchaEnterpriseProvider(config.recaptchaSiteKey),
  isTokenAutoRefreshEnabled: true,
})

export const db = getFirestore(app)
