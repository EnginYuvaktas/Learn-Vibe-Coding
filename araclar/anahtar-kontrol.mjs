// Repoda anahtar, gizli bilgi ya da gerçek ayar dosyası var mı diye bakar.
//
//   node araclar/anahtar-kontrol.mjs            Git'in izlediği bütün dosyalar
//   node araclar/anahtar-kontrol.mjs --commit   yalnızca commit'e eklenenler
//
// Bir şey bulursa dosyayı ve satırı yazar, değeri göstermez ve 1 koduyla çıkar.
// Ek paket istemez; Node.js yeterli.

import { execFileSync } from 'node:child_process'
import { basename } from 'node:path'

const yalnizcaCommit = process.argv.includes('--commit')

function git(...arglar) {
  return execFileSync('git', arglar, { maxBuffer: 256 * 1024 * 1024 })
}

// Adı bile yeten dosyalar: bunların gerçeği repoda durmaz.
const yasakAdlar = [
  [/^firebase-config\.json$/, 'web uygulamasının gerçek Firebase ayarı'],
  [/^firebase_options\.dart$/, 'mobil uygulamanın gerçek Firebase ayarı'],
  [/^google-services\.json$/, 'Android Firebase ayarı'],
  [/^GoogleService-Info\.plist$/, 'iOS Firebase ayarı'],
  [/^\.firebaserc$/, 'bağlı olduğun Firebase projesi'],
  [/^\.env(\..+)?$/, 'ortam dosyası'],
  [/^key\.properties$/, 'Android imza bilgisi'],
  [/\.(jks|keystore|p8|p12|pem|key|cer|mobileprovision)$/i, 'imza ya da sertifika dosyası'],
  [/(service-?account|adminsdk).*\.json$/i, 'hizmet hesabı anahtarı'],
  [/^client_secret.*\.json$/i, 'Google giriş gizli bilgisi'],
  [/^CLAUDE\.local\.md$/, 'kişisel Claude Code notu'],
]
const yasakYollar = [[/^mobil\/firebase\.json$/, 'flutterfire configure çıktısı, proje kimliğini içerir']]
const izinliAdlar = new Set(['.env.ornek'])

// Dosyaların içinde aranan kalıplar.
const kaliplar = [
  [/AIza[0-9A-Za-z_-]{35}/, 'Google ya da Firebase API anahtarı'],
  [/-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----/, 'özel anahtar'],
  [/"type"\s*:\s*"service_account"/, 'Google hizmet hesabı dosyası'],
  [/GOCSPX-[0-9A-Za-z_-]{20,}/, 'Google giriş gizli bilgisi'],
  [/ya29\.[0-9A-Za-z_-]{20,}/, 'Google erişim belirteci'],
  [/\b1\/\/0[0-9A-Za-z_-]{30,}/, 'Google ya da Firebase oturum belirteci'],
  [/\b\d+:\d{6,}:(?:web|android|ios):[0-9a-f]{16,}/, 'gerçek Firebase uygulama kimliği'],
  [/\bgh[pousr]_[0-9A-Za-z]{36,}|\bgithub_pat_[0-9A-Za-z_]{40,}/, 'GitHub belirteci'],
  [/\bsk-[0-9A-Za-z_-]{20,}/, 'yapay zekâ servisi API anahtarı'],
  [/\b(?:AKIA|ASIA)[0-9A-Z]{16}\b/, 'AWS anahtarı'],
  [/\bxox[abeprs]-[0-9A-Za-z-]{10,}/, 'Slack belirteci'],
  [/DEVELOPMENT_TEAM = "?[0-9A-Z]{10}"?;/, 'Apple ekip kimliği (Xcode, telefona kurarken ekler)'],
]

function dosyalar() {
  const cikti = yalnizcaCommit
    ? git('diff', '--cached', '--name-only', '--diff-filter=ACMRT', '-z')
    : git('ls-files', '-z')
  return cikti.toString('utf8').split('\0').filter(Boolean)
}

// Diskteki dosyaya değil, commit'e girecek içeriğe bakılır.
function icerik(yol) {
  try {
    return git('show', `:./${yol}`)
  } catch {
    return Buffer.alloc(0) // alt modül gibi içeriği olmayan girdiler
  }
}

process.chdir(git('rev-parse', '--show-toplevel').toString('utf8').trim())

const liste = dosyalar()
const bulgular = []

for (const yol of liste) {
  const ad = basename(yol)
  if (!izinliAdlar.has(ad)) {
    const yasak =
      yasakAdlar.find(([kalip]) => kalip.test(ad)) ?? yasakYollar.find(([kalip]) => kalip.test(yol))
    if (yasak) {
      bulgular.push(`${yol}: ${yasak[1]}`)
      continue
    }
  }

  const veri = icerik(yol)
  if (veri.subarray(0, 8000).includes(0)) continue // resim, PDF gibi ikili dosyalar
  veri
    .toString('utf8')
    .split('\n')
    .forEach((satir, i) => {
      for (const [kalip, aciklama] of kaliplar) {
        if (kalip.test(satir)) bulgular.push(`${yol}, satır ${i + 1}: ${aciklama}`)
      }
    })
}

if (bulgular.length > 0) {
  console.error('Repoya girmemesi gereken şeyler bulundu:\n')
  for (const bulgu of bulgular) console.error(`  - ${bulgu}`)
  console.error(
    yalnizcaCommit
      ? '\nDosyayı bu commit\'ten çıkarmak için: git restore --staged DOSYA'
      : '\nDosyayı repodan çıkarmak, diskte bırakmak için: git rm --cached DOSYA',
  )
  console.error('Anahtar kodun içindeyse oradan sil ve gerçek değeri ayar dosyasında tut.')
  console.error('Anahtar daha önce GitHub\'a gittiyse silmek yetmez, onu iptal edip yenisini oluştur.')
  process.exit(1)
}

console.log(`Anahtar kontrolü temiz: ${liste.length} dosyaya bakıldı.`)
