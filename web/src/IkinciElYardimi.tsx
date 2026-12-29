import { useState } from 'react'
import { fiyatTahminEt, ucFotografUret } from './yapayZeka'

const EN_COK_URETIM = 3
type Kare = { durum: 'bekliyor' | 'hazir' | 'olmadi'; veri?: string }

type Ozellikler = {
  kimlik: string
  tanim: string
  secilenler: string[]
  fotograflariSec: (fotograflar: string[]) => void
  fiyat: string
  fiyatiSec: (fiyat: string) => void
}

export default function IkinciElYardimi({ kimlik, tanim, secilenler, fotograflariSec, fiyat, fiyatiSec }: Ozellikler) {
  const anahtar = `fotograf-uretimi-${kimlik}`
  const [uretim, setUretim] = useState(() => Number(localStorage.getItem(anahtar)) || 0)
  const [kareler, setKareler] = useState<Kare[]>([])
  const [fiyatBekliyor, setFiyatBekliyor] = useState(false)
  const [tahmin, setTahmin] = useState('')
  const [not, setNot] = useState('')

  const uretiliyor = kareler.some((k) => k.durum === 'bekliyor')
  const kalan = EN_COK_URETIM - uretim

  async function fotografIste() {
    fotograflariSec([])
    setKareler([{ durum: 'bekliyor' }, { durum: 'bekliyor' }, { durum: 'bekliyor' }])
    const gelenler = await ucFotografUret(tanim).catch(() => [])
    setKareler((eski) => eski.map((_, i) => (gelenler[i] ? { durum: 'hazir', veri: gelenler[i] } : { durum: 'olmadi' })))
    // Hiç fotoğraf gelmediyse üretim hakkı eksilmez.
    if (gelenler.length === 0) return
    localStorage.setItem(anahtar, String(uretim + 1))
    setUretim(uretim + 1)
  }

  async function fiyatIste() {
    setNot('')
    setTahmin('')
    fiyatiSec('')
    setFiyatBekliyor(true)
    try {
      const sonuc = await fiyatTahminEt(tanim)
      if (sonuc) setTahmin(sonuc)
      else setNot('Ürün hakkında biraz daha bilgi ver.')
    } catch {
      setNot('Fiyat tahmini alınamadı. Tekrar dene.')
    } finally {
      setFiyatBekliyor(false)
    }
  }

  const degistir = (veri: string) =>
    fotograflariSec(secilenler.includes(veri) ? secilenler.filter((f) => f !== veri) : [...secilenler, veri])

  return (
    <div className="yardim">
      <div className="yan">
        <button type="button" disabled={!tanim || uretiliyor || kalan <= 0} onClick={fotografIste}>
          {uretiliyor ? 'Fotoğraflar üretiliyor' : 'Üç fotoğraf üret'}
        </button>
        <span className="kucuk">{kalan > 0 ? `${kalan} üretim hakkın var` : 'Üretim hakkın bitti'}</span>
      </div>

      {kareler.length > 0 && (
        <>
          <div className="kareler" aria-busy={uretiliyor}>
            {kareler.map((kare, i) =>
              kare.veri ? (
                <button key={i} type="button" className="kare" aria-pressed={secilenler.includes(kare.veri)} onClick={() => degistir(kare.veri!)}>
                  <img src={kare.veri} alt={`Üretilen fotoğraf ${i + 1}`} />
                  <span>{secilenler.includes(kare.veri) ? 'Seçildi' : 'Seç'}</span>
                </button>
              ) : (
                <div key={i} className={`kare bos ${kare.durum}`}>
                  {kare.durum === 'bekliyor' ? 'Üretiliyor' : 'Bu fotoğraf gelmedi'}
                </div>
              ),
            )}
          </div>
          <p className="kucuk" role="status">
            {uretiliyor
              ? 'Üç fotoğraf hazırlanıyor, yarım dakika kadar sürer.'
              : kareler.some((k) => k.veri)
                ? 'Yapay zekâyla üretildi. İlana eklemek istediklerini seç.'
                : 'Servis şu an yoğun. Biraz sonra tekrar dene, üretim hakkın eksilmedi.'}
          </p>
        </>
      )}

      <div className="yan">
        <button type="button" disabled={!tanim || fiyatBekliyor} onClick={fiyatIste}>
          {fiyatBekliyor ? 'Fiyat hesaplanıyor' : 'Fiyat tahmini al'}
        </button>
        {tahmin && (
          <label className="fiyat-sec">
            <input type="checkbox" checked={fiyat === tahmin} onChange={(e) => fiyatiSec(e.target.checked ? tahmin : '')} />
            {tahmin}, ilana ekle
          </label>
        )}
      </div>
      {not && <p role="status">{not}</p>}
    </div>
  )
}
