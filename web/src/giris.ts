import { useEffect, useState } from 'react'
import { getAuth, GoogleAuthProvider, onAuthStateChanged, signInWithPopup, signOut } from 'firebase/auth'
import { app } from './firebase'

const auth = getAuth(app)
auth.languageCode = 'tr'

// Ekranda ad, e-posta ya da resim göstermiyoruz; yalnızca kullanıcı kimliği gerekiyor.
// undefined: henüz bilinmiyor, null: giriş yok.
export function useKimlik() {
  const [kimlik, setKimlik] = useState<string | null | undefined>(undefined)
  useEffect(() => onAuthStateChanged(auth, (kisi) => setKimlik(kisi?.uid ?? null)), [])
  return kimlik
}

export const girisYap = () => signInWithPopup(auth, new GoogleAuthProvider())
export const cikisYap = () => signOut(auth)
