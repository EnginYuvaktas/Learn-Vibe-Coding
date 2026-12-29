import {
  addDoc,
  arrayUnion,
  collection,
  deleteDoc,
  doc,
  onSnapshot,
  serverTimestamp,
  updateDoc,
  type Timestamp,
} from 'firebase/firestore'
import { db } from './firebase'

export const KATEGORILER = {
  soru: 'Soru',
  etkinlik: 'Etkinlik',
  kayip: 'Kayıp eşya',
  ikinciel: 'İkinci el',
}
export type Kategori = keyof typeof KATEGORILER

export type Ilan = {
  id: string
  kategori: Kategori
  metin: string
  sahip: string | null
  oyVerenler: string[]
  tamamlandi: boolean
  olusturuldu: Timestamp | null
  fotograflar?: string[]
  fiyat?: string
  cevap?: string
}
export type YeniIlan = Pick<Ilan, 'kategori' | 'metin' | 'fotograflar' | 'fiyat'>

const ilanlar = collection(db, 'ilanlar')

// Sunucu zamanı henüz gelmediyse ilan en yeni sayılır.
const zaman = (ilan: Ilan) => ilan.olusturuldu?.toMillis() ?? Number.MAX_SAFE_INTEGER

// Panoda bir şey değişince Firestore yeni listeyi kendisi gönderir.
export function ilanlariDinle(gelince: (liste: Ilan[]) => void, hata: () => void) {
  return onSnapshot(
    ilanlar,
    (sonuc) => {
      // İlk denemelerden kalan ilanlarda sahip ve oyVerenler olmayabilir.
      const liste = sonuc.docs.map((d) => ({ sahip: null, oyVerenler: [], ...d.data(), id: d.id }) as unknown as Ilan)
      // Önce çok oy alan, oylar eşitse yeni olan.
      gelince(liste.sort((a, b) => b.oyVerenler.length - a.oyVerenler.length || zaman(b) - zaman(a)))
    },
    hata,
  )
}

export function ilanEkle(ilan: YeniIlan, kimlik: string) {
  return addDoc(ilanlar, {
    ...ilan,
    sahip: kimlik,
    oyVerenler: [],
    tamamlandi: false,
    olusturuldu: serverTimestamp(),
  })
}

export const oyVer = (id: string, kimlik: string) => updateDoc(doc(ilanlar, id), { oyVerenler: arrayUnion(kimlik) })
export const tamamla = (id: string, tamamlandi: boolean) => updateDoc(doc(ilanlar, id), { tamamlandi })
export const cevapla = (id: string, cevap: string) => updateDoc(doc(ilanlar, id), { cevap })
export const ilanSil = (id: string) => deleteDoc(doc(ilanlar, id))
