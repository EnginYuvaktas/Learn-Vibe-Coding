import { useState, type FormEvent } from 'react'
import IkinciElYardimi from './IkinciElYardimi'
import { ilanEkle, KATEGORILER, type Kategori } from './ilanlar'

const ILAN_TURLERI = ['etkinlik', 'kayip', 'ikinciel'] as const

export default function IlanFormu({ kimlik }: { kimlik: string }) {
  const [soruMu, setSoruMu] = useState(true)
  const [tur, setTur] = useState<Kategori>('etkinlik')
  const [metin, setMetin] = useState('')
  const [fotograflar, setFotograflar] = useState<string[]>([])
  const [fiyat, setFiyat] = useState('')
  const [gonderilen, setGonderilen] = useState(0)
  const [bekliyor, setBekliyor] = useState(false)
  const [hata, setHata] = useState('')

  const kategori = soruMu ? 'soru' : tur

  // Tür değişince önceki türün fotoğrafı ve fiyatı ilanda kalmasın.
  function ekleriTemizle() {
    setFotograflar([])
    setFiyat('')
  }

  async function gonder(e: FormEvent) {
    e.preventDefault()
    const temiz = metin.trim()
    if (!temiz || bekliyor) return
    setHata('')
    setBekliyor(true)
    try {
      await ilanEkle({ kategori, metin: temiz, ...(fotograflar.length && { fotograflar }), ...(fiyat && { fiyat }) }, kimlik)
      setMetin('')
      ekleriTemizle()
      setGonderilen((n) => n + 1)
    } catch {
      setHata('Paylaşılamadı. Bağlantını denetleyip tekrar dene.')
    } finally {
      setBekliyor(false)
    }
  }

  return (
    <form className="form" onSubmit={gonder}>
      <div className="soru-ilan" role="radiogroup" aria-label="Ne paylaşıyorsun?">
        <label>
          <input type="radio" name="soru-ilan" checked={soruMu} onChange={() => { setSoruMu(true); ekleriTemizle() }} />
          Soru sor
        </label>
        <label>
          <input type="radio" name="soru-ilan" checked={!soruMu} onChange={() => setSoruMu(false)} />
          İlan ver
        </label>
      </div>

      {!soruMu && (
        <fieldset>
          <legend>İlanın türü</legend>
          <div className="turler">
            {ILAN_TURLERI.map((t) => (
              <label key={t} className={t}>
                <input type="radio" name="tur" checked={tur === t} onChange={() => { setTur(t); ekleriTemizle() }} />
                {KATEGORILER[t]}
              </label>
            ))}
          </div>
        </fieldset>
      )}

      <label>
        {soruMu ? 'Sorun' : 'İlanın'}
        <textarea rows={2} maxLength={200} value={metin} onChange={(e) => setMetin(e.target.value)} />
      </label>
      {kategori === 'ikinciel' && (
        <IkinciElYardimi
          key={gonderilen}
          kimlik={kimlik}
          tanim={metin.trim()}
          secilenler={fotograflar}
          fotograflariSec={setFotograflar}
          fiyat={fiyat}
          fiyatiSec={setFiyat}
        />
      )}
      {hata && <p role="alert">{hata}</p>}
      <button type="submit" className="ana" disabled={!metin.trim() || bekliyor}>
        {bekliyor ? 'Paylaşılıyor' : 'Paylaş'}
      </button>
    </form>
  )
}
