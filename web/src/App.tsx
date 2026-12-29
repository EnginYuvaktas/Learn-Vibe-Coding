import { useEffect, useState } from 'react'
import { cikisYap, girisYap, useKimlik } from './giris'
import IlanFormu from './IlanFormu'
import IlanKarti from './IlanKarti'
import { ilanlariDinle, KATEGORILER, type Ilan, type Kategori } from './ilanlar'

type Suzgec = Kategori | 'tumu'
const SUZGECLER = Object.entries({ tumu: 'Tümü', ...KATEGORILER }) as [Suzgec, string][]

export default function App() {
  const kimlik = useKimlik()
  const [girisHatasi, setGirisHatasi] = useState(false)
  const [ilanlar, setIlanlar] = useState<Ilan[] | null>(null)
  const [suzgec, setSuzgec] = useState<Suzgec>('tumu')
  const [hata, setHata] = useState(false)

  useEffect(() => ilanlariDinle(setIlanlar, () => setHata(true)), [])

  async function giris() {
    setGirisHatasi(false)
    try {
      await girisYap()
    } catch {
      setGirisHatasi(true)
    }
  }

  const gorunen = ilanlar?.filter((i) => suzgec === 'tumu' || i.kategori === suzgec)

  return (
    <main>
      <header>
        <h1>Kampüs Panosu</h1>
        {kimlik && (
          <button type="button" onClick={cikisYap}>
            Çıkış yap
          </button>
        )}
      </header>

      {kimlik && <IlanFormu kimlik={kimlik} />}
      {kimlik === null && (
        <section className="giris">
          <p>Panoyu herkes okur. Soru sormak, ilan yazmak ve oy vermek için giriş yap.</p>
          <button type="button" onClick={giris}>
            Google ile giriş yap
          </button>
          {girisHatasi && <p role="alert">Giriş tamamlanmadı. Tekrar dene.</p>}
        </section>
      )}

      <nav className="suzgec" aria-label="Kategoriler">
        {SUZGECLER.map(([deger, ad]) => (
          <button key={deger} type="button" aria-pressed={suzgec === deger} onClick={() => setSuzgec(deger)}>
            {ad}
          </button>
        ))}
      </nav>

      {hata ? (
        <p role="alert">İlanlar okunamadı. Sayfayı yenile.</p>
      ) : !gorunen ? (
        <p>İlanlar yükleniyor.</p>
      ) : gorunen.length === 0 ? (
        <p>Burada henüz ilan yok. İlkini sen yaz.</p>
      ) : (
        <ul className="kartlar">
          {gorunen.map((ilan) => (
            <IlanKarti key={ilan.id} ilan={ilan} kimlik={kimlik ?? null} />
          ))}
        </ul>
      )}
    </main>
  )
}
