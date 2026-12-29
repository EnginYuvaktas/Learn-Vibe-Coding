import { useState, type FormEvent } from 'react'
import { cevapla, ilanSil, KATEGORILER, oyVer, tamamla, type Ilan } from './ilanlar'

export default function IlanKarti({ ilan, kimlik }: { ilan: Ilan; kimlik: string | null }) {
  const [cevap, setCevap] = useState('')
  const [cevapAcik, setCevapAcik] = useState(false)
  const [silinsinMi, setSilinsinMi] = useState(false)
  const [hata, setHata] = useState('')

  // Yalnızca ilanın içinde duran JPEG'leri göster, dış adres açma.
  const fotograflar = (ilan.fotograflar ?? []).filter((f) => f.startsWith('data:image/jpeg;base64,'))
  const benim = kimlik !== null && ilan.sahip === kimlik
  const oyVerdim = kimlik !== null && ilan.oyVerenler.includes(kimlik)

  async function dene(is: Promise<unknown>) {
    setHata('')
    try {
      await is
    } catch {
      setHata('Bu işlem yapılamadı. Tekrar dene.')
    }
  }

  function cevapGonder(e: FormEvent) {
    e.preventDefault()
    if (!cevap.trim()) return
    setCevapAcik(false)
    dene(cevapla(ilan.id, cevap.trim()))
  }

  return (
    <li className={`kart ${ilan.kategori} ${ilan.tamamlandi ? 'tamam' : ''}`}>
      <div className="icerik">
        <p className="kategori">{KATEGORILER[ilan.kategori]}</p>
        <p className="metin">{ilan.metin}</p>
        {ilan.fiyat && <p className="fiyat">{ilan.fiyat}</p>}
        {fotograflar.length > 0 && (
          <figure>
            <div className="fotograflar">
              {fotograflar.map((f, i) => (
                <img key={i} src={f} alt={`${ilan.metin}, fotoğraf ${i + 1}`} />
              ))}
            </div>
            <figcaption>Temsili fotoğraf, yapay zekâyla üretildi.</figcaption>
          </figure>
        )}
        {ilan.cevap && <p className="cevap">Cevap: {ilan.cevap}</p>}
      </div>

      <div className="islemler">
        <button type="button" disabled={!kimlik || oyVerdim} onClick={() => kimlik && dene(oyVer(ilan.id, kimlik))}>
          {oyVerdim ? 'Oy verdin' : 'Oy ver'} · {ilan.oyVerenler.length}
        </button>
        {kimlik && ilan.kategori === 'soru' && !ilan.cevap && !cevapAcik && (
          <button type="button" className="yazi" onClick={() => setCevapAcik(true)}>
            Cevapla
          </button>
        )}
        {benim && !silinsinMi && (
          <>
            <button type="button" className="yazi" onClick={() => dene(tamamla(ilan.id, !ilan.tamamlandi))}>
              {ilan.tamamlandi ? 'Tamamlanmadı' : 'Tamamlandı'}
            </button>
            <button type="button" className="yazi" onClick={() => setSilinsinMi(true)}>
              Sil
            </button>
          </>
        )}
        {benim && silinsinMi && (
          <>
            <span>Silinsin mi?</span>
            <button type="button" className="yazi" onClick={() => dene(ilanSil(ilan.id))}>
              Evet, sil
            </button>
            <button type="button" className="yazi" onClick={() => setSilinsinMi(false)}>
              Vazgeç
            </button>
          </>
        )}
      </div>

      {cevapAcik && !ilan.cevap && (
        <form className="cevapla" onSubmit={cevapGonder}>
          <input aria-label="Cevabın" maxLength={300} value={cevap} onChange={(e) => setCevap(e.target.value)} />
          <button type="submit" disabled={!cevap.trim()}>
            Cevabı paylaş
          </button>
        </form>
      )}
      {hata && <p role="alert">{hata}</p>}
    </li>
  )
}
